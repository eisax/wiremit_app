/// Shared validation rules for OTP and document uploads.
abstract final class WmValidators {
  static const int maxDocumentBytes = 5 * 1024 * 1024; // 5 MB
  static const Set<String> allowedDocumentExtensions = {
    'jpg',
    'jpeg',
    'png',
    'pdf',
  };

  /// Validates a 6-digit wallet provisioning OTP.
  ///
  /// Per the brief: any 6-digit code is accepted except `000000`, which fails.
  static String? validateWalletOtp(String code) {
    final trimmed = code.trim();
    if (trimmed.length != 6 || !RegExp(r'^\d{6}$').hasMatch(trimmed)) {
      return 'Enter the 6-digit code sent to your phone.';
    }
    if (trimmed == '000000') {
      return 'That code is not valid. Check the SMS and try again.';
    }
    return null;
  }

  /// Validates an uploaded identity document file's extension and byte size.
  static String? validateDocumentFile({
    required String fileName,
    required int sizeInBytes,
  }) {
    final dotIndex = fileName.lastIndexOf('.');
    final ext = dotIndex == -1
        ? ''
        : fileName.substring(dotIndex + 1).toLowerCase();
    if (!allowedDocumentExtensions.contains(ext)) {
      return 'Unsupported file type. Upload a JPG, PNG, or PDF.';
    }
    if (sizeInBytes <= 0) {
      return 'The selected file appears to be empty.';
    }
    if (sizeInBytes > maxDocumentBytes) {
      return 'File is larger than 5 MB. Choose a smaller file.';
    }
    return null;
  }
}
