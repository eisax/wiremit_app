import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_app/core/providers.dart';
import 'package:wiremit_app/data/repositories/dashboard_repository.dart';
import 'package:wiremit_app/domain/models.dart';
import 'package:wiremit_app/features/dashboard/home_screen.dart';
import 'package:wm_ui/wm_ui.dart';

class _FakeDashboardRepository implements DashboardRepository {
  _FakeDashboardRepository({this.shouldFail = false});

  bool shouldFail;

  @override
  Future<DashboardData> fetchDashboard({bool simulateFailure = false}) async {
    await Future<void>.delayed(const Duration(milliseconds: 20));
    if (shouldFail || simulateFailure) {
      throw StateError('Simulated network error');
    }
    return const DashboardData(
      customer: Customer(
        id: 'cust_1',
        fullName: 'Rudo Moyo',
        firstName: 'Rudo',
        initials: 'RM',
        maskedPhone: '+263 77 *** 4567',
        identityStatus: IdentityStatus.notStarted,
      ),
      balance: Balance(
        currency: 'USD',
        amount: 1240.50,
        updatedLabel: 'Updated just now',
      ),
      card: WiremitCard(
        id: 'card_1',
        brand: 'Wiremit Visa',
        last4: '4417',
        expiry: '08/29',
        cardholderName: 'RUDO MOYO',
        isFrozen: false,
        contactlessEnabled: true,
        onlinePaymentsEnabled: true,
        walletStatus: WalletStatus.notAdded,
        isEligibleForWallet: true,
      ),
      activities: [
        ActivityItem(
          id: 'act_1',
          recipientName: 'Tariro M.',
          initials: 'TM',
          timestampLabel: 'Today, 08:12',
          currency: 'USD',
          amount: 100.0,
          status: ActivityStatus.pending,
        ),
      ],
    );
  }
}

void main() {
  testWidgets('Dashboard shows error state and recovers on retry',
      (tester) async {
    final repo = _FakeDashboardRepository(shouldFail: true);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dashboardRepositoryProvider.overrideWithValue(repo),
        ],
        child: MaterialApp(
          theme: WmTheme.light(),
          home: HomeScreen(
            onOpenCard: () {},
            onStartIdentity: () {},
            onSeeAllActivity: () {},
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('Unable to load dashboard'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);

    repo.shouldFail = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('Rudo'), findsOneWidget);
    expect(find.text('USD 1,240.50'), findsOneWidget);
    expect(find.text('Tariro M.'), findsOneWidget);
  });

  testWidgets('Dashboard renders cleanly at 200% text scale on 360px width',
      (tester) async {
    final repo = _FakeDashboardRepository();
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dashboardRepositoryProvider.overrideWithValue(repo),
        ],
        child: MaterialApp(
          theme: WmTheme.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(2.0),
            ),
            child: child!,
          ),
          home: HomeScreen(
            onOpenCard: () {},
            onStartIdentity: () {},
            onSeeAllActivity: () {},
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('Rudo'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
