/// Shared formatting utilities (pure Dart, zero UI dependencies).
abstract final class WmFormatters {
  /// Formats [amount] with thousands separators and 2 decimal places,
  /// e.g. `USD 1,240.50`.
  static String currency(String currencyCode, double amount) {
    final isNegative = amount < 0;
    final abs = amount.abs();
    final fixed = abs.toStringAsFixed(2);
    final parts = fixed.split('.');
    final intPart = parts[0];
    final decPart = parts[1];

    final buffer = StringBuffer();
    for (var i = 0; i < intPart.length; i++) {
      final reverseIndex = intPart.length - i;
      if (i > 0 && reverseIndex % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(intPart[i]);
    }

    final sign = isNegative ? '-' : '';
    return '$sign$currencyCode ${buffer.toString()}.$decPart';
  }

  /// Formats a masked card number like `•••• 4417`.
  static String maskedCardShort(String last4) => '•••• $last4';

  /// Formats a countdown in seconds as `m:ss`, e.g. `0:42`.
  static String countdown(int totalSeconds) {
    final clamped = totalSeconds < 0 ? 0 : totalSeconds;
    final minutes = clamped ~/ 60;
    final seconds = (clamped % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}
