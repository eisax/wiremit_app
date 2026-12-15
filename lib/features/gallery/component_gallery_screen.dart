import 'package:flutter/material.dart';
import 'package:wm_ui/wm_ui.dart';

/// In-app Component Gallery displaying every wm_ui component in all states,
/// with an inline Light/Dark theme toggle.
class ComponentGalleryScreen extends StatefulWidget {
  const ComponentGalleryScreen({super.key});

  @override
  State<ComponentGalleryScreen> createState() => _ComponentGalleryScreenState();
}

class _ComponentGalleryScreenState extends State<ComponentGalleryScreen> {
  bool _darkPreview = false;
  int _segment = 0;

  @override
  Widget build(BuildContext context) {
    final theme = _darkPreview ? WmTheme.dark() : WmTheme.light();

    return Theme(
      data: theme,
      child: Builder(
        builder: (context) {
          final colors = context.wmColors;
          return Scaffold(
            appBar: AppBar(
              title: const Text('wm_ui Component Gallery'),
              actions: [
                IconButton(
                  tooltip: _darkPreview ? 'Switch to light' : 'Switch to dark',
                  onPressed: () => setState(() => _darkPreview = !_darkPreview),
                  icon: Icon(
                    _darkPreview
                        ? Icons.light_mode_outlined
                        : Icons.dark_mode_outlined,
                  ),
                ),
              ],
            ),
            body: ListView(
              padding: const EdgeInsets.all(WmSpacing.screenPadding),
              children: [
                _Section('Buttons', [
                  WmButton(label: 'Primary button', onPressed: () {}),
                  const SizedBox(height: WmSpacing.sm),
                  const WmButton(
                    label: 'Primary loading',
                    onPressed: null,
                    isLoading: true,
                  ),
                  const SizedBox(height: WmSpacing.sm),
                  const WmButton(label: 'Primary disabled', onPressed: null),
                  const SizedBox(height: WmSpacing.sm),
                  WmButton(
                    label: 'Secondary button',
                    variant: WmButtonVariant.secondary,
                    onPressed: () {},
                  ),
                  const SizedBox(height: WmSpacing.sm),
                  WmButton(
                    label: 'Text button',
                    variant: WmButtonVariant.text,
                    onPressed: () {},
                  ),
                ]),
                _Section('Wallet Buttons', [
                  WmWalletButton(
                    platform: WmWalletPlatform.apple,
                    onPressed: () {},
                  ),
                  const SizedBox(height: WmSpacing.sm),
                  WmWalletButton(
                    platform: WmWalletPlatform.google,
                    onPressed: () {},
                  ),
                ]),
                _Section('Amount Display', [
                  const WmAmountDisplay(formattedAmount: 'USD 1,240.50'),
                  const SizedBox(height: WmSpacing.xs),
                  const WmAmountDisplay(
                    formattedAmount: 'USD 1,240.50',
                    isHidden: true,
                  ),
                ]),
                _Section('Status Chips', [
                  Wrap(
                    spacing: WmSpacing.sm,
                    runSpacing: WmSpacing.sm,
                    children: const [
                      WmStatusChip(
                        label: 'Pending',
                        kind: WmStatusKind.pending,
                      ),
                      WmStatusChip(label: 'Paid', kind: WmStatusKind.paid),
                      WmStatusChip(label: 'Active', kind: WmStatusKind.active),
                      WmStatusChip(label: 'Failed', kind: WmStatusKind.failed),
                      WmStatusChip(
                        label: 'Cancelled',
                        kind: WmStatusKind.cancelled,
                      ),
                    ],
                  ),
                ]),
                _Section('Card Tile (Default, Revealed, Frozen)', [
                  const WmCardTile(
                    cardholderName: 'Rudo Moyo',
                    last4: '4417',
                    expiry: '08/29',
                  ),
                  const SizedBox(height: WmSpacing.md),
                  const WmCardTile(
                    cardholderName: 'Rudo Moyo',
                    last4: '4417',
                    expiry: '08/29',
                    fullNumber: '4532  8910  3341  4417',
                    cvv: '842',
                    isRevealed: true,
                    walletBadge: 'In Apple Wallet',
                  ),
                  const SizedBox(height: WmSpacing.md),
                  const WmCardTile(
                    cardholderName: 'Rudo Moyo',
                    last4: '4417',
                    expiry: '08/29',
                    isFrozen: true,
                  ),
                ]),
                _Section('List Row', [
                  const WmListRow(
                    leadingText: 'TM',
                    title: 'Tariro M.',
                    subtitle: 'Today, 08:12',
                    trailingAmount: 'USD 100.00',
                    statusLabel: 'Pending',
                    statusKind: WmStatusKind.pending,
                  ),
                ]),
                _Section('Segmented Control', [
                  WmSegmentedControl<int>(
                    options: const [0, 1, 2],
                    selected: _segment,
                    labelBuilder: (i) =>
                        const ['Passport', 'National ID', 'Licence'][i],
                    onChanged: (i) => setState(() => _segment = i),
                  ),
                ]),
                _Section('Code Input (Default & Error)', [
                  WmCodeInput(
                    label: '6-digit verification code',
                    initialValue: '481',
                    onChanged: (_) {},
                  ),
                  const SizedBox(height: WmSpacing.md),
                  WmCodeInput(
                    label: 'With error state',
                    initialValue: '000000',
                    errorText: 'That code is not valid.',
                    onChanged: (_) {},
                  ),
                ]),
                _Section('Step Indicator', [
                  const WmStepIndicator(
                    currentStep: 2,
                    totalSteps: 3,
                    stepLabel: 'Liveness',
                  ),
                ]),
                _Section('Camera Frames', [
                  WmDocumentCameraFrame(
                    preview: Center(
                      child: Text(
                        'Camera preview',
                        style: WmTypography.caption.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: WmSpacing.md),
                  Center(
                    child: WmLivenessOvalFrame(
                      progress: 0.65,
                      preview: Center(
                        child: Text(
                          'Front camera',
                          style: WmTypography.caption.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ]),
                _Section('Skeleton', [const WmSkeleton(height: 56)]),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.children);

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.wmColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: WmSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: WmTypography.heading.copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: WmSpacing.sm),
          ...children,
        ],
      ),
    );
  }
}
