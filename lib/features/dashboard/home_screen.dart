import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:wm_ui/wm_ui.dart';
import '../../core/formatters.dart';
import '../../core/providers.dart';
import '../../domain/models.dart';

/// Screen 1: Dashboard (Flows A & B entry point).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({
    super.key,
    required this.onOpenCard,
    required this.onStartIdentity,
    required this.onSeeAllActivity,
  });

  final VoidCallback onOpenCard;
  final VoidCallback onStartIdentity;
  final VoidCallback onSeeAllActivity;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.wmColors;
    final dashboardAsync = ref.watch(dashboardProvider);
    final hideBalance = ref.watch(hideBalanceProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: colors.primary,
          onRefresh: () => ref.read(dashboardProvider.notifier).refresh(),
          child: dashboardAsync.when(
            loading: () => const _DashboardSkeleton(),
            error: (err, _) => _DashboardError(
              message: err.toString(),
              onRetry: () => ref.read(dashboardProvider.notifier).refresh(),
            ),
            data: (data) => ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(WmSpacing.screenPadding),
              children: [
                _HeaderRow(customer: data.customer),
                const SizedBox(height: WmSpacing.lg),
                _BalanceCard(
                  balance: data.balance,
                  isHidden: hideBalance,
                  onToggleHide: () =>
                      ref.read(hideBalanceProvider.notifier).toggle(),
                ),
                const SizedBox(height: WmSpacing.lg),
                _IdentityBanner(
                  status: data.customer.identityStatus,
                  onStart: onStartIdentity,
                ),
                const SizedBox(height: WmSpacing.xl),
                _SectionHeader(
                  title: 'Your card',
                  actionLabel: 'Manage',
                  onAction: onOpenCard,
                ),
                const SizedBox(height: WmSpacing.sm),
                _DashboardCardRow(
                  card: data.card,
                  onTap: onOpenCard,
                ),
                const SizedBox(height: WmSpacing.xl),
                _SectionHeader(
                  title: 'Recent activity',
                  actionLabel: 'See all',
                  onAction: onSeeAllActivity,
                ),
                const SizedBox(height: WmSpacing.sm),
                ...data.activities.take(3).map(
                      (item) => WmListRow(
                        leadingWidget: SvgPicture.asset(
                          item.kind == ActivityKind.wallet
                              ? 'assets/icons/wallet-outline.svg'
                              : 'assets/icons/transfer-outline.svg',
                          width: 20,
                          height: 20,
                          colorFilter: ColorFilter.mode(
                            colors.textPrimary,
                            BlendMode.srcIn,
                          ),
                        ),
                        title: item.recipientName,
                        subtitle: item.timestampLabel,
                        trailingAmount:
                            WmFormatters.currency(item.currency, item.amount),
                        statusLabel: _statusLabel(item.status),
                        statusKind: _statusKind(item.status),
                      ),
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeaderRow extends StatelessWidget {
  const _HeaderRow({required this.customer});

  final Customer customer;

  @override
  Widget build(BuildContext context) {
    final colors = context.wmColors;
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors.surfaceVariant,
            shape: BoxShape.circle,
          ),
          child: Text(
            customer.initials,
            style: WmTypography.caption.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: WmSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Good morning',
                style: WmTypography.caption.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              Text(
                customer.firstName,
                style: WmTypography.title.copyWith(
                  color: colors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('No new notifications.')),
            );
          },
          icon: SvgPicture.asset(
            'assets/icons/notification.svg',
            width: WmSpacing.iconSize,
            height: WmSpacing.iconSize,
            colorFilter: ColorFilter.mode(colors.textPrimary, BlendMode.srcIn),
          ),
          tooltip: 'Notifications',
        ),
      ],
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({
    required this.balance,
    required this.isHidden,
    required this.onToggleHide,
  });

  final Balance balance;
  final bool isHidden;
  final VoidCallback onToggleHide;

  @override
  Widget build(BuildContext context) {
    final colors = context.wmColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gradientColors = isDark
        ? const [Color(0xFF022731), Color(0xFF0A4F3C)]
        : [colors.primary, colors.primaryPressed];
    final fgColor = isDark ? colors.textPrimary : colors.onPrimary;
    final shapeFilter = ColorFilter.mode(
      isDark
          ? fgColor.withValues(alpha: 0.14)
          : Colors.white.withValues(alpha: 0.22),
      BlendMode.srcIn,
    );

    return ClipRRect(
      borderRadius: WmRadius.cardBorder,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradientColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            stops: const [0.0, 1.0],
            transform: const GradientRotation(99 * math.pi / 180),
          ),
          borderRadius: WmRadius.cardBorder,
        ),
        child: Stack(
          children: [
            Positioned(
              top: 0,
              right: 0,
              child: SvgPicture.asset(
                'assets/icons/balance_card_bg_shape1.svg',
                fit: BoxFit.contain,
                colorFilter: shapeFilter,
              ),
            ),
            Positioned(
              bottom: 10,
              right: 0,
              child: SvgPicture.asset(
                'assets/icons/balance_card_bg_shape2.svg',
                fit: BoxFit.contain,
                colorFilter: shapeFilter,
              ),
            ),
            Positioned(
              top: 0,
              left: 15,
              child: SvgPicture.asset(
                'assets/icons/balance_card_bg_shape3.svg',
                height: 20,
                fit: BoxFit.contain,
                colorFilter: shapeFilter,
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              child: SvgPicture.asset(
                'assets/icons/balance_card_bg_shape4.svg',
                fit: BoxFit.contain,
                colorFilter: shapeFilter,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(WmSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Available balance',
                          style: WmTypography.heading.copyWith(
                            color: fgColor,
                          ),
                        ),
                      ),
                      Material(
                        type: MaterialType.transparency,
                        child: Ink(
                          decoration: ShapeDecoration(
                            color: fgColor.withValues(alpha: 0.14),
                            shape: const CircleBorder(),
                          ),
                          child: IconButton(
                            onPressed: onToggleHide,
                            icon: SvgPicture.asset(
                              isHidden
                                  ? 'assets/icons/eye-outline.svg'
                                  : 'assets/icons/eye-hide.svg',
                              width: WmSpacing.iconSize,
                              height: WmSpacing.iconSize,
                              colorFilter: ColorFilter.mode(
                                fgColor,
                                BlendMode.srcIn,
                              ),
                            ),
                            tooltip:
                                isHidden ? 'Show balance' : 'Hide balance',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: WmSpacing.xl),
                  Text(
                    balance.updatedLabel,
                    style: WmTypography.caption.copyWith(
                      color: fgColor.withValues(alpha: 0.85),
                    ),
                  ),
                  const SizedBox(height: WmSpacing.xs),
                  AnimatedSwitcher(
                    duration: WmMotion.durationOf(context),
                    child: WmAmountDisplay(
                      key: ValueKey(isHidden),
                      formattedAmount: WmFormatters.currency(
                        balance.currency,
                        balance.amount,
                      ),
                      isHidden: isHidden,
                      color: fgColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IdentityBanner extends StatelessWidget {
  const _IdentityBanner({
    required this.status,
    required this.onStart,
  });

  final IdentityStatus status;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final colors = context.wmColors;

    final (icon, text, chipLabel, chipKind, showStart) = switch (status) {
      IdentityStatus.notStarted => (
          Icons.verified_user_outlined,
          'Verify your identity to unlock your card',
          null,
          null,
          true,
        ),
      IdentityStatus.inReview => (
          Icons.hourglass_top_outlined,
          'Identity verification',
          'In review',
          WmStatusKind.pending,
          false,
        ),
      IdentityStatus.verified => (
          Icons.check_circle_outline,
          'Identity verification',
          'Verified',
          WmStatusKind.active,
          false,
        ),
    };

    return CustomPaint(
      foregroundPainter: _DottedBorderPainter(
        color: colors.border,
        radius: WmRadius.card,
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: WmSpacing.lg,
          vertical: WmSpacing.md,
        ),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: WmRadius.cardBorder,
        ),
        child: Row(
          children: [
            if (status == IdentityStatus.inReview)
              Icon(icon, color: colors.textPrimary)
            else
              SvgPicture.asset(
                'assets/icons/verified-outline.svg',
                width: WmSpacing.iconSize,
                height: WmSpacing.iconSize,
                colorFilter: ColorFilter.mode(
                  colors.textPrimary,
                  BlendMode.srcIn,
                ),
              ),
            const SizedBox(width: WmSpacing.md),
            Expanded(
              child: Text(
                text,
                style: WmTypography.body.copyWith(
                  color: colors.textPrimary,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(width: WmSpacing.sm),
            if (showStart)
              TextButton(
                onPressed: onStart,
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  foregroundColor: colors.primary,
                ),
                child: Text(
                  'Start',
                  style: WmTypography.button.copyWith(
                    color: colors.primary,
                    decoration: TextDecoration.underline,
                  ),
                ),
              )
            else if (chipLabel != null && chipKind != null)
              WmStatusChip(label: chipLabel, kind: chipKind),
          ],
        ),
      ),
    );
  }
}

class _DottedBorderPainter extends CustomPainter {
  _DottedBorderPainter({
    required this.color,
    required this.radius,
  });

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0.7, 0.7, size.width - 1.4, size.height - 1.4),
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);

    const dashLength = 4.0;
    const gapLength = 4.0;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = (distance + dashLength).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += dashLength + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DottedBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.wmColors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: WmTypography.heading.copyWith(color: colors.textPrimary),
          ),
        ),
        const SizedBox(width: WmSpacing.sm),
        TextButton(
          onPressed: onAction,
          style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
          child: Text(
            actionLabel,
            style: WmTypography.caption.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.w600,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }
}

class _DashboardCardRow extends StatelessWidget {
  const _DashboardCardRow({
    required this.card,
    required this.onTap,
  });

  final WiremitCard card;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.wmColors;
    final (walletLabel, walletKind) = switch (card.walletStatus) {
      WalletStatus.notAdded => ('Not in wallet', WmStatusKind.neutral),
      WalletStatus.inAppleWallet => ('In Apple Wallet', WmStatusKind.active),
      WalletStatus.inGoogleWallet => ('In Google Wallet', WmStatusKind.active),
    };

    return InkWell(
      onTap: onTap,
      borderRadius: WmRadius.cardBorder,
      child: Container(
        padding: const EdgeInsets.all(WmSpacing.lg),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: WmRadius.cardBorder,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: Theme.of(context).brightness == Brightness.dark
                    ? 0.25
                    : 0.06,
              ),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 32,
              decoration: BoxDecoration(
                color: const Color(0xFF022731),
                borderRadius: BorderRadius.circular(6),
              ),
              alignment: Alignment.bottomRight,
              padding: const EdgeInsets.all(4),
              child: SizedBox(
                width: 30,
                height: 12,
                child: OverflowBox(
                  maxWidth: 44,
                  maxHeight: 44,
                  child: SvgPicture.asset(
                    'assets/icons/visa-outline-com.svg',
                    width: 38,
                    height: 38,
                    colorFilter: const ColorFilter.mode(
                      Colors.white,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: WmSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    card.brand,
                    style: WmTypography.body.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    WmFormatters.maskedCardShort(card.last4),
                    style: WmTypography.caption.copyWith(
                      color: colors.textSecondary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: WmSpacing.sm),
            Flexible(
              child: WmStatusChip(label: walletLabel, kind: walletKind),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardSkeleton extends StatelessWidget {
  const _DashboardSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(WmSpacing.screenPadding),
      children: const [
        Row(
          children: [
            WmSkeleton(width: 44, height: 44, borderRadius: BorderRadius.all(Radius.circular(22))),
            SizedBox(width: WmSpacing.md),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                WmSkeleton(width: 90, height: 14),
                SizedBox(height: WmSpacing.xs),
                WmSkeleton(width: 130, height: 22),
              ],
            ),
          ],
        ),
        SizedBox(height: WmSpacing.lg),
        WmSkeleton(height: 132, borderRadius: BorderRadius.all(Radius.circular(12))),
        SizedBox(height: WmSpacing.lg),
        WmSkeleton(height: 60, borderRadius: BorderRadius.all(Radius.circular(12))),
        SizedBox(height: WmSpacing.xl),
        WmSkeleton(width: 120, height: 20),
        SizedBox(height: WmSpacing.sm),
        WmSkeleton(height: 76, borderRadius: BorderRadius.all(Radius.circular(12))),
        SizedBox(height: WmSpacing.xl),
        WmSkeleton(width: 140, height: 20),
        SizedBox(height: WmSpacing.sm),
        WmSkeleton(height: 64),
        SizedBox(height: WmSpacing.sm),
        WmSkeleton(height: 64),
      ],
    );
  }
}

class _DashboardError extends StatelessWidget {
  const _DashboardError({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.wmColors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(WmSpacing.screenPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_outlined, size: 48, color: colors.error),
            const SizedBox(height: WmSpacing.lg),
            Text(
              'Unable to load dashboard',
              style: WmTypography.title.copyWith(color: colors.textPrimary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: WmSpacing.sm),
            Text(
              message,
              style: WmTypography.body.copyWith(color: colors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: WmSpacing.xl),
            WmButton(
              label: 'Try again',
              onPressed: onRetry,
              fullWidth: false,
            ),
          ],
        ),
      ),
    );
  }
}

String _statusLabel(ActivityStatus status) => switch (status) {
      ActivityStatus.pending => 'Pending',
      ActivityStatus.paid => 'Paid',
      ActivityStatus.failed => 'Failed',
      ActivityStatus.cancelled => 'Cancelled',
    };

WmStatusKind _statusKind(ActivityStatus status) => switch (status) {
      ActivityStatus.pending => WmStatusKind.pending,
      ActivityStatus.paid => WmStatusKind.paid,
      ActivityStatus.failed => WmStatusKind.failed,
      ActivityStatus.cancelled => WmStatusKind.cancelled,
    };
