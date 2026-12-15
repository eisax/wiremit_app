import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';

/// Encrypts captured identity images using AES-GCM-256 before writing to
/// app-private temporary storage, and deletes them once submitted or abandoned.
class CryptoStorageService {
  CryptoStorageService({FlutterSecureStorage? secureStorage})
      : _secureStorage = secureStorage ?? const FlutterSecureStorage();

  static const _keyStorageKey = 'wm_kyc_aes_key_v1';
  final FlutterSecureStorage _secureStorage;
  final AesGcm _cipher = AesGcm.with256bits();

  Future<SecretKey> _getOrCreateKey() async {
    final existing = await _secureStorage.read(key: _keyStorageKey);
    if (existing != null && existing.isNotEmpty) {
      return SecretKey(base64Decode(existing));
    }
    final secretKey = await _cipher.newSecretKey();
    final raw = await secretKey.extractBytes();
    await _secureStorage.write(
      key: _keyStorageKey,
      value: base64Encode(raw),
    );
    return secretKey;
  }

  /// Encrypts [plainBytes] and writes `[nonce(12) + mac(16) + ciphertext]`
  /// to a private file, returning its file path.
  Future<String> writeEncryptedBytes({
    required String fileName,
    required Uint8List plainBytes,
  }) async {
    final dir = await getTemporaryDirectory();
    final kycDir = Directory('${dir.path}/wm_kyc_encrypted');
    if (!await kycDir.exists()) {
      await kycDir.create(recursive: true);
    }

    final key = await _getOrCreateKey();
    final secretBox = await _cipher.encrypt(plainBytes, secretKey: key);
    final payload = BytesBuilder(copy: false)
      ..add(secretBox.nonce)
      ..add(secretBox.mac.bytes)
      ..add(secretBox.cipherText);

    final file = File('${kycDir.path}/$fileName.enc');
    await file.writeAsBytes(payload.toBytes(), flush: true);
    return file.path;
  }

  /// Decrypts a file previously written by [writeEncryptedBytes] in memory.
  Future<Uint8List?> readDecryptedBytes(String? path) async {
    if (path == null || path.isEmpty) return null;
    final file = File(path);
    if (!await file.exists()) return null;

    final data = await file.readAsBytes();
    if (data.length < 28) return null;

    final nonce = data.sublist(0, 12);
    final macBytes = data.sublist(12, 28);
    final cipherText = data.sublist(28);

    final key = await _getOrCreateKey();
    final secretBox = SecretBox(
      cipherText,
      nonce: nonce,
      mac: Mac(macBytes),
    );
    final clear = await _cipher.decrypt(secretBox, secretKey: key);
    return Uint8List.fromList(clear);
  }

  /// Deletes a specific encrypted file if it exists.
  Future<void> deleteEncryptedFile(String? path) async {
    if (path == null || path.isEmpty) return;
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }

  /// Purges the entire encrypted KYC directory (called on submit or abandon).
  Future<void> purgeAll() async {
    final dir = await getTemporaryDirectory();
    final kycDir = Directory('${dir.path}/wm_kyc_encrypted');
    if (await kycDir.exists()) {
      await kycDir.delete(recursive: true);
    }
  }
}
