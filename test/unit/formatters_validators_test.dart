import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_app/core/formatters.dart';
import 'package:wiremit_app/core/validators.dart';

void main() {
  group('WmFormatters', () {
    test('formats USD amounts with thousands separators and 2 decimals', () {
      expect(WmFormatters.currency('USD', 1240.5), 'USD 1,240.50');
      expect(WmFormatters.currency('USD', 100), 'USD 100.00');
      expect(WmFormatters.currency('USD', 0), 'USD 0.00');
      expect(WmFormatters.currency('USD', 1234567.89), 'USD 1,234,567.89');
    });

    test('formats masked card last4 and countdown', () {
      expect(WmFormatters.maskedCardShort('4417'), '•••• 4417');
      expect(WmFormatters.countdown(42), '0:42');
      expect(WmFormatters.countdown(65), '1:05');
      expect(WmFormatters.countdown(-3), '0:00');
    });
  });

  group('WmValidators', () {
    test('wallet OTP accepts any 6 digits except 000000', () {
      expect(WmValidators.validateWalletOtp('481920'), isNull);
      expect(WmValidators.validateWalletOtp('000000'), isNotNull);
      expect(WmValidators.validateWalletOtp('12345'), isNotNull);
      expect(WmValidators.validateWalletOtp('12345a'), isNotNull);
    });

    test('document file validator enforces type and 5 MB limit', () {
      expect(
        WmValidators.validateDocumentFile(
          fileName: 'passport.jpg',
          sizeInBytes: 1024 * 1024,
        ),
        isNull,
      );
      expect(
        WmValidators.validateDocumentFile(
          fileName: 'id_scan.PDF',
          sizeInBytes: WmValidators.maxDocumentBytes,
        ),
        isNull,
      );
      expect(
        WmValidators.validateDocumentFile(
          fileName: 'archive.zip',
          sizeInBytes: 1024,
        ),
        isNotNull,
      );
      expect(
        WmValidators.validateDocumentFile(
          fileName: 'huge.png',
          sizeInBytes: WmValidators.maxDocumentBytes + 1,
        ),
        isNotNull,
      );
      expect(
        WmValidators.validateDocumentFile(
          fileName: 'empty.jpg',
          sizeInBytes: 0,
        ),
        isNotNull,
      );
    });
  });
}
