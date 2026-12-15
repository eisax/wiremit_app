import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_app/core/providers.dart';
import 'package:wiremit_app/data/repositories/dashboard_repository.dart';
import 'package:wiremit_app/domain/models.dart';
import 'package:wiremit_app/features/wallet/add_to_wallet_confirm_screen.dart';
import 'package:wm_ui/wm_ui.dart';

void main() {
  const card = WiremitCard(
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
  );

  const customer = Customer(
    id: 'cust_1',
    fullName: 'Rudo Moyo',
    firstName: 'Rudo',
    initials: 'RM',
    maskedPhone: '+263 77 *** 4567',
    identityStatus: IdentityStatus.notStarted,
  );

  testWidgets(
    'Wallet confirm rejects 000000 and succeeds with valid 6-digit OTP',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            dashboardRepositoryProvider.overrideWithValue(
              MockDashboardRepository(simulatedDelay: Duration.zero),
            ),
          ],
          child: MaterialApp(
            theme: WmTheme.light(),
            home: const AddToWalletConfirmScreen(
              card: card,
              customer: customer,
              platform: WmWalletPlatform.apple,
            ),
          ),
        ),
      );

      await tester.enterText(
        find.byKey(const Key('wm_code_input_field')),
        '000000',
      );
      await tester.tap(find.byType(Checkbox));
      await tester.pump();

      await tester.tap(find.text('Verify and add card'));
      await tester.pump();
      expect(
        find.text('That code is not valid. Check the SMS and try again.'),
        findsOneWidget,
      );

      await tester.enterText(
        find.byKey(const Key('wm_code_input_field')),
        '481920',
      );
      await tester.pump();
      await tester.tap(find.text('Verify and add card'));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      expect(find.text('Added to Apple Wallet'), findsOneWidget);
    },
  );
}
