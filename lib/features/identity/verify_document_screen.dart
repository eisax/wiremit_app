import 'dart:io';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../core/providers.dart';
import '../../core/validators.dart';
import '../../core/wm_page_route.dart';
import '../../domain/models.dart';
import 'cover_camera_preview.dart';
import 'liveness_check_screen.dart';

class VerifyDocumentScreen extends ConsumerStatefulWidget {
  const VerifyDocumentScreen({super.key});

  @override
  ConsumerState<VerifyDocumentScreen> createState() =>
      _VerifyDocumentScreenState();
}

class _VerifyDocumentScreenState extends ConsumerState<VerifyDocumentScreen> {
  DocumentType _docType = DocumentType.passport;
  CameraController? _cameraController;
  bool _cameraUnavailable = false;
  bool _permissionDenied = false;
  bool _permissionPermanentlyDenied = false;
  bool _isBusy = false;

  String? _capturedLabel;
  String? _encryptedDocPath;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _initCameraWithRationale();
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  Future<void> _initCameraWithRationale() async {
    try {
      var status = await Permission.camera.status;
      if (status.isDenied && mounted) {
        final shouldAsk = await _showPermissionRationale();
        if (!shouldAsk) {
          if (mounted) setState(() => _permissionDenied = true);
          return;
        }
        status = await Permission.camera.request();
      }

      if (status.isPermanentlyDenied) {
        if (mounted) {
          setState(() {
            _permissionDenied = true;
            _permissionPermanentlyDenied = true;
          });
        }
        return;
      }

      if (!status.isGranted) {
        if (mounted) setState(() => _permissionDenied = true);
        return;
      }

      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) setState(() => _cameraUnavailable = true);
        return;
      }

      final back = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        back,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _cameraController = controller;
        _permissionDenied = false;
        _permissionPermanentlyDenied = false;
      });
    } catch (_) {
      // Simulator / desktop fallback when camera plugin is unavailable.
      if (mounted) {
        setState(() => _cameraUnavailable = true);
      }
    }
  }

  Future<bool> _showPermissionRationale() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Camera access'),
        content: const Text(
          'Wiremit uses your camera to capture your identity document and a quick selfie. Photos are encrypted on your phone and deleted once submitted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Not now'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _captureDocument() async {
    setState(() {
      _isBusy = true;
      _errorText = null;
    });

    try {
      Uint8List bytes;
      if (_cameraController != null && _cameraController!.value.isInitialized) {
        final xFile = await _cameraController!.takePicture();
        bytes = await xFile.readAsBytes();
      } else {
        // Simulator fallback payload so the full encrypted flow can be completed.
        bytes = Uint8List.fromList(
          'SIMULATED_DOCUMENT_${_docType.name}'.codeUnits,
        );
      }

      final path = await ref
          .read(cryptoStorageProvider)
          .writeEncryptedBytes(
            fileName: 'doc_${_docType.name}',
            plainBytes: bytes,
          );
      if (!mounted) return;
      setState(() {
        _encryptedDocPath = path;
        _capturedLabel = '${_docLabel(_docType)} captured';
      });
    } catch (e) {
      if (mounted) {
        setState(() => _errorText = 'Could not capture photo: $e');
      }
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _pickFile() async {
    setState(() {
      _isBusy = true;
      _errorText = null;
    });

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['jpg', 'jpeg', 'png', 'pdf'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) {
        if (mounted) setState(() => _isBusy = false);
        return;
      }

      final file = result.files.first;
      final validationError = WmValidators.validateDocumentFile(
        fileName: file.name,
        sizeInBytes: file.size,
      );
      if (validationError != null) {
        if (mounted) setState(() => _errorText = validationError);
        return;
      }

      final bytes =
          file.bytes ??
          (file.path != null ? await File(file.path!).readAsBytes() : null);
      if (bytes == null) {
        if (mounted) {
          setState(() => _errorText = 'Could not read the selected file.');
        }
        return;
      }

      final path = await ref
          .read(cryptoStorageProvider)
          .writeEncryptedBytes(
            fileName: 'doc_${_docType.name}',
            plainBytes: bytes,
          );
      if (!mounted) return;
      setState(() {
        _encryptedDocPath = path;
        _capturedLabel = file.name;
      });
    } catch (_) {
      if (mounted) {
        setState(() => _errorText = 'File picker failed. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _retake() async {
    await ref
        .read(cryptoStorageProvider)
        .deleteEncryptedFile(_encryptedDocPath);
    if (!mounted) return;
    setState(() {
      _encryptedDocPath = null;
      _capturedLabel = null;
      _errorText = null;
    });
  }

  void _continueToLiveness() {
    if (_encryptedDocPath == null) return;
    Navigator.of(context).push(
      WmPageRoute<void>(
        builder: (_) => LivenessCheckScreen(
          documentType: _docType,
          documentSummary: _capturedLabel ?? _docLabel(_docType),
          encryptedDocPath: _encryptedDocPath!,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.wmColors;
    final hasCapture = _encryptedDocPath != null;

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          ref.read(cryptoStorageProvider).purgeAll();
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Verify identity')),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(WmSpacing.screenPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const WmStepIndicator(
                  currentStep: 1,
                  totalSteps: 3,
                  stepLabel: 'Identity document',
                ),
                const SizedBox(height: WmSpacing.lg),
                WmSegmentedControl<DocumentType>(
                  options: DocumentType.values,
                  selected: _docType,
                  labelBuilder: _docLabel,
                  onChanged: (val) => setState(() => _docType = val),
                ),
                const SizedBox(height: WmSpacing.lg),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        WmDocumentCameraFrame(
                          isCaptured: hasCapture,
                          preview: _buildPreview(colors, hasCapture),
                        ),
                        const SizedBox(height: WmSpacing.md),
                        Text(
                          'Fit the photo page inside the frame',
                          style: WmTypography.body.copyWith(
                            color: colors.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: WmSpacing.sm),
                        const Wrap(
                          spacing: WmSpacing.sm,
                          runSpacing: WmSpacing.sm,
                          alignment: WrapAlignment.center,
                          children: [
                            WmTipChip(label: 'No glare'),
                            WmTipChip(label: 'All corners visible'),
                            WmTipChip(label: 'In focus'),
                          ],
                        ),
                        if (_errorText != null) ...[
                          const SizedBox(height: WmSpacing.md),
                          Text(
                            _errorText!,
                            style: WmTypography.caption.copyWith(
                              color: colors.error,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: WmSpacing.md),
                if (hasCapture)
                  Row(
                    children: [
                      Expanded(
                        child: WmButton(
                          label: 'Retake',
                          variant: WmButtonVariant.secondary,
                          onPressed: _isBusy ? null : _retake,
                        ),
                      ),
                      const SizedBox(width: WmSpacing.md),
                      Expanded(
                        child: WmButton(
                          label: 'Continue',
                          onPressed: _isBusy ? null : _continueToLiveness,
                        ),
                      ),
                    ],
                  )
                else
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton(
                        onPressed: _isBusy ? null : _pickFile,
                        style: TextButton.styleFrom(
                          minimumSize: const Size(48, 48),
                        ),
                        child: Text(
                          'Upload a file',
                          style: WmTypography.caption.copyWith(
                            color: colors.textPrimary,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                      Semantics(
                        button: true,
                        label: 'Capture document photo',
                        child: GestureDetector(
                          onTap: _isBusy ? null : _captureDocument,
                          child: Container(
                            width: 68,
                            height: 68,
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: colors.textPrimary,
                                width: 3,
                              ),
                            ),
                            child: Container(
                              decoration: BoxDecoration(
                                color: colors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 88),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPreview(WmColors colors, bool hasCapture) {
    if (hasCapture) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle_outline, size: 40, color: colors.success),
            const SizedBox(height: WmSpacing.sm),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: WmSpacing.lg),
              child: Text(
                _capturedLabel ?? 'Document ready',
                style: WmTypography.caption.copyWith(color: colors.textPrimary),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      );
    }

    if (_permissionDenied) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(WmSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.videocam_off_outlined,
                size: 32,
                color: colors.textSecondary,
              ),
              const SizedBox(height: WmSpacing.sm),
              Text(
                _permissionPermanentlyDenied
                    ? 'Camera permission is permanently denied.'
                    : 'Camera permission is needed to scan your document.',
                style: WmTypography.caption.copyWith(
                  color: colors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: WmSpacing.sm),
              TextButton(
                onPressed: _permissionPermanentlyDenied
                    ? openAppSettings
                    : _initCameraWithRationale,
                child: Text(
                  _permissionPermanentlyDenied
                      ? 'Open Settings'
                      : 'Allow camera',
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_cameraController != null && _cameraController!.value.isInitialized) {
      return CoverCameraPreview(controller: _cameraController!);
    }

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.badge_outlined, size: 36, color: colors.textSecondary),
          const SizedBox(height: WmSpacing.xs),
          Text(
            _cameraUnavailable
                ? 'Simulator preview — tap shutter or upload'
                : 'Starting camera...',
            style: WmTypography.caption.copyWith(color: colors.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  String _docLabel(DocumentType type) => switch (type) {
    DocumentType.passport => 'Passport',
    DocumentType.nationalId => 'National ID',
    DocumentType.licence => 'Licence',
  };
}
