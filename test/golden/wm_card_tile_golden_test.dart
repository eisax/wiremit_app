import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wm_ui/wm_ui.dart';

void main() {
  testWidgets(
    'WmCardTile matches golden in light and dark themes',
    skip: !Platform.isMacOS,
    (tester) async {
      Widget buildHarness(ThemeData theme) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: theme,
          home: const Scaffold(
            body: Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: WmCardTile(
                  cardholderName: 'Rudo Moyo',
                  last4: '4417',
                  expiry: '08/29',
                  walletBadge: 'In Apple Wallet',
                ),
              ),
            ),
          ),
        );
      }

      tester.view.physicalSize = const Size(420, 320);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(buildHarness(WmTheme.light()));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(WmCardTile),
        matchesGoldenFile('goldens/wm_card_tile_light.png'),
      );

      await tester.pumpWidget(buildHarness(WmTheme.dark()));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(WmCardTile),
        matchesGoldenFile('goldens/wm_card_tile_dark.png'),
      );
    },
  );
}
