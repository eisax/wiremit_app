import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../core/formatters.dart';
import '../../core/providers.dart';
import '../../domain/models.dart';

class ActivityScreen extends ConsumerStatefulWidget {
  const ActivityScreen({super.key});

  @override
  ConsumerState<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends ConsumerState<ActivityScreen> {
  ActivityStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final colors = context.wmColors;
    final dashboardAsync = ref.watch(dashboardProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Activity')),
      body: dashboardAsync.when(
        loading: () => ListView.separated(
          padding: const EdgeInsets.all(WmSpacing.screenPadding),
          itemCount: 8,
          separatorBuilder: (_, _) => const SizedBox(height: WmSpacing.md),
          itemBuilder: (_, _) => const WmSkeleton(height: 64),
        ),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(WmSpacing.screenPadding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Could not load activity',
                  style: WmTypography.heading.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: WmSpacing.md),
                WmButton(
                  label: 'Retry',
                  onPressed: () =>
                      ref.read(dashboardProvider.notifier).refresh(),
                  fullWidth: false,
                ),
              ],
            ),
          ),
        ),
        data: (data) {
          final filtered = _filter == null
              ? data.activities
              : data.activities
                    .where((item) => item.status == _filter)
                    .toList(growable: false);

          return Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: WmSpacing.screenPadding,
                  vertical: WmSpacing.sm,
                ),
                child: Row(
                  children: [
                    _FilterChip(
                      label: 'All (${data.activities.length})',
                      selected: _filter == null,
                      onTap: () => setState(() => _filter = null),
                    ),
                    const SizedBox(width: WmSpacing.sm),
                    _FilterChip(
                      label: 'Pending',
                      selected: _filter == ActivityStatus.pending,
                      onTap: () =>
                          setState(() => _filter = ActivityStatus.pending),
                    ),
                    const SizedBox(width: WmSpacing.sm),
                    _FilterChip(
                      label: 'Paid',
                      selected: _filter == ActivityStatus.paid,
                      onTap: () =>
                          setState(() => _filter = ActivityStatus.paid),
                    ),
                    const SizedBox(width: WmSpacing.sm),
                    _FilterChip(
                      label: 'Failed',
                      selected: _filter == ActivityStatus.failed,
                      onTap: () =>
                          setState(() => _filter = ActivityStatus.failed),
                    ),
                    const SizedBox(width: WmSpacing.sm),
                    _FilterChip(
                      label: 'Cancelled',
                      selected: _filter == ActivityStatus.cancelled,
                      onTap: () =>
                          setState(() => _filter = ActivityStatus.cancelled),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Text(
                          'No matching activity items.',
                          style: WmTypography.body.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: WmSpacing.screenPadding,
                          vertical: WmSpacing.sm,
                        ),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final item = filtered[index];
                          return WmListRow(
                            key: ValueKey(item.id),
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
                            trailingAmount: WmFormatters.currency(
                              item.currency,
                              item.amount,
                            ),
                            statusLabel: switch (item.status) {
                              ActivityStatus.pending => 'Pending',
                              ActivityStatus.paid => 'Paid',
                              ActivityStatus.failed => 'Failed',
                              ActivityStatus.cancelled => 'Cancelled',
                            },
                            statusKind: switch (item.status) {
                              ActivityStatus.pending => WmStatusKind.pending,
                              ActivityStatus.paid => WmStatusKind.paid,
                              ActivityStatus.failed => WmStatusKind.failed,
                              ActivityStatus.cancelled =>
                                WmStatusKind.cancelled,
                            },
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.wmColors;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: WmRadius.pillBorder,
        child: Container(
          constraints: const BoxConstraints(minHeight: 32),
          padding: const EdgeInsets.symmetric(
            horizontal: WmSpacing.md,
            vertical: WmSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: selected ? colors.textPrimary : colors.surface,
            borderRadius: WmRadius.pillBorder,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(
                  alpha: Theme.of(context).brightness == Brightness.dark
                      ? 0.25
                      : 0.06,
                ),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: WmTypography.caption.copyWith(
              fontSize: 12,
              color: selected ? colors.surface : colors.textSecondary,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}
