import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';

import '../../domain/models.dart';
import '../dtos/dashboard_dto.dart';

abstract interface class DashboardRepository {
  Future<DashboardData> fetchDashboard({bool simulateFailure = false});
}

class MockDashboardRepository implements DashboardRepository {
  MockDashboardRepository({
    this.simulatedDelay = const Duration(milliseconds: 650),
    AssetBundle? bundle,
  }) : _bundle = bundle ?? rootBundle;

  final Duration simulatedDelay;
  final AssetBundle _bundle;

  static const _names = [
    'Tariro M.',
    'Chido N.',
    'Tinashe K.',
    'Kudzai C.',
    'Farai Z.',
    'Nyasha G.',
    'Tatenda B.',
    'Rutendo S.',
    'Simba D.',
    'Vimbai P.',
  ];

  static const _statuses = [
    ActivityStatus.paid,
    ActivityStatus.paid,
    ActivityStatus.paid,
    ActivityStatus.pending,
    ActivityStatus.failed,
    ActivityStatus.cancelled,
  ];

  @override
  Future<DashboardData> fetchDashboard({bool simulateFailure = false}) async {
    await Future<void>.delayed(simulatedDelay);

    if (simulateFailure) {
      throw StateError(
        'Could not reach Wiremit services. Check your connection and try again.',
      );
    }

    final rawJson = await _bundle.loadString('assets/data/dashboard.json');
    final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
    final dto = DashboardDto.fromJson(decoded);

    final featured = dto.featuredActivity.map((e) => e.toDomain()).toList();
    final seeded = _generateSeededActivities(
      count: 1000 - featured.length,
      startIndex: featured.length,
    );

    return DashboardData(
      customer: dto.customer.toDomain(),
      balance: dto.balance.toDomain(),
      card: dto.card.toDomain(),
      activities: [...featured, ...seeded],
    );
  }

  List<ActivityItem> _generateSeededActivities({
    required int count,
    required int startIndex,
  }) {
    final rng = Random(4417);
    return List<ActivityItem>.generate(count, (offset) {
      final index = startIndex + offset;
      final name = _names[rng.nextInt(_names.length)];
      final parts = name.split(' ');
      final initials = '${parts[0][0]}${parts[1][0]}';
      final daysAgo = (index ~/ 4) + 1;
      final hour = (8 + rng.nextInt(12)).toString().padLeft(2, '0');
      final minute = (rng.nextInt(60)).toString().padLeft(2, '0');
      final dateLabel = daysAgo == 1
          ? 'Yesterday, $hour:$minute'
          : '${daysAgo}d ago, $hour:$minute';
      final amount = (15 + rng.nextInt(480)) + (rng.nextInt(100) / 100);
      final status = _statuses[rng.nextInt(_statuses.length)];
      final kind = index % 4 == 0 ? ActivityKind.wallet : ActivityKind.transfer;

      return ActivityItem(
        id: 'act_${index.toString().padLeft(4, '0')}',
        recipientName: name,
        initials: initials,
        timestampLabel: dateLabel,
        currency: 'USD',
        amount: double.parse(amount.toStringAsFixed(2)),
        status: status,
        kind: kind,
      );
    }, growable: false);
  }
}
