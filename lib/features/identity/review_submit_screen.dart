import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../core/providers.dart';
import '../../core/wm_page_route.dart';
import '../../domain/models.dart';
import 'liveness_check_screen.dart';
import 'verify_document_screen.dart';

class ReviewSubmitScreen extends ConsumerStatefulWidget {
  const ReviewSubmitScreen({
    super.key,
    required this.documentType,
    required this.documentSummary,
    required this.encryptedDocPath,
    required this.encryptedSelfiePath,
  });

  final DocumentType documentType;
  final String documentSummary;
  final String encryptedDocPath;
  final String encryptedSelfiePath;

  @override
  ConsumerState<ReviewSubmitScreen> createState() => _ReviewSubmitScreenState();
}

class _ReviewSubmitScreenState extends ConsumerState<ReviewSubmitScreen> {
  bool _confirmed = false;
  bool _isSubmitting = false;
  Uint8List? _docPreviewBytes;
  Uint8List? _selfiePreviewBytes;

  @override
  void initState() {
    super.initState();
    _loadDecryptedThumbnails();
  }

  @override
  void dispose() {
    _docPreviewBytes = null;
    _selfiePreviewBytes = null;
    super.dispose();
  }

  Future<void> _loadDecryptedThumbnails() async {
    final storage = ref.read(cryptoStorageProvider);
    try {
      final doc = await storage.readDecryptedBytes(widget.encryptedDocPath);
      final selfie = await storage.readDecryptedBytes(
        widget.encryptedSelfiePath,
      );
      if (!mounted) return;
      setState(() {
        _docPreviewBytes = doc;
        _selfiePreviewBytes = selfie;
      });
    } catch (_) {
      // Fall back to icon thumbnails if decryption is unavailable.
    }
  }

  Future<void> _submit() async {
    setState(() => _isSubmitting = true);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    await ref.read(cryptoStorageProvider).purgeAll();
    if (!mounted) return;

    ref
        .read(dashboardProvider.notifier)
        .setIdentityStatus(IdentityStatus.inReview);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Identity submitted for review. Encrypted photos deleted from this device.',
        ),
      ),
    );
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.wmColors;
    final docTitle = switch (widget.documentType) {
      DocumentType.passport => 'Passport photo page',
      DocumentType.nationalId => 'National ID document',
      DocumentType.licence => 'Driver licence',
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Check your photos')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(WmSpacing.screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const WmStepIndicator(
                currentStep: 3,
                totalSteps: 3,
                stepLabel: 'Review',
              ),
              const SizedBox(height: WmSpacing.lg),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _ReviewCard(
                        icon: Icons.badge_outlined,
                        previewBytes: _docPreviewBytes,
                        title: docTitle,
                        subtitle:
                            '${widget.documentSummary} · Clear and readable',
                        onRetake: () async {
                          await ref.read(cryptoStorageProvider).purgeAll();
                          if (context.mounted) {
                            Navigator.of(context).pushReplacement(
                              WmPageRoute<void>(
                                builder: (_) => const VerifyDocumentScreen(),
                              ),
                            );
                          }
                        },
                      ),
                      const SizedBox(height: WmSpacing.md),
                      _ReviewCard(
                        icon: Icons.face_outlined,
                        previewBytes: _selfiePreviewBytes,
                        title: 'Selfie check',
                        subtitle: 'Liveness passed',
                        isCircularIcon: true,
                        onRetake: () {
                          Navigator.of(context).pushReplacement(
                            WmPageRoute<void>(
                              builder: (_) => LivenessCheckScreen(
                                documentType: widget.documentType,
                                documentSummary: widget.documentSummary,
                                encryptedDocPath: widget.encryptedDocPath,
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: WmSpacing.xl),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        value: _confirmed,
                        onChanged: (val) =>
                            setState(() => _confirmed = val ?? false),
                        title: Text(
                          'I confirm these photos are of me and agree to Wiremit checking them to verify my identity.',
                          style: WmTypography.body.copyWith(
                            color: colors.textPrimary,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const SizedBox(height: WmSpacing.md),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.lock_outline,
                            size: 18,
                            color: colors.textSecondary,
                          ),
                          const SizedBox(width: WmSpacing.sm),
                          Expanded(
                            child: Text(
                              'Your photos are encrypted on this phone and deleted once submitted.',
                              style: WmTypography.caption.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: WmSpacing.md),
              WmButton(
                label: 'Submit',
                isLoading: _isSubmitting,
                onPressed: _confirmed && !_isSubmitting ? _submit : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onRetake,
    this.previewBytes,
    this.isCircularIcon = false,
  });

  final IconData icon;
  final Uint8List? previewBytes;
  final String title;
  final String subtitle;
  final VoidCallback onRetake;
  final bool isCircularIcon;

  @override
  Widget build(BuildContext context) {
    final colors = context.wmColors;
    return Container(
      padding: const EdgeInsets.all(WmSpacing.lg),
      decoration: BoxDecoration(
        color: colors.surfaceVariant,
        borderRadius: WmRadius.cardBorder,
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 44,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: colors.border.withValues(alpha: 0.45),
              shape: isCircularIcon ? BoxShape.circle : BoxShape.rectangle,
              borderRadius: isCircularIcon ? null : WmRadius.inputBorder,
            ),
            child: previewBytes != null
                ? Image.memory(
                    previewBytes!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) =>
                        Icon(icon, color: colors.textPrimary),
                  )
                : Icon(icon, color: colors.textPrimary),
          ),
          const SizedBox(width: WmSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: WmTypography.body.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  subtitle,
                  style: WmTypography.caption.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onRetake,
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            child: Text(
              'Retake',
              style: WmTypography.caption.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
