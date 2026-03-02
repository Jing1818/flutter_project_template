import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';
import 'package:flutter/foundation.dart'; // For debugPrint

class EncryptionHelper {
  static final EncryptionHelper instance = EncryptionHelper._init();
  EncryptionHelper._init();

  final _storage = const FlutterSecureStorage();
  final _keyKey = 'tree_hole_encryption_key';
  encrypt.Key? _key;

  Future<void> init() async {
    if (_key != null) return;

    String? keyString = await _storage.read(key: _keyKey);
    if (keyString == null) {
      // Generate a new 32 byte key (256 bit)
      final key = encrypt.Key.fromSecureRandom(32);
      keyString = base64Url.encode(key.bytes);
      await _storage.write(key: _keyKey, value: keyString);
    }

    _key = encrypt.Key(base64Url.decode(keyString));
  }

  // Encrypts the plain text
  Future<String> encryptContent(String plainText) async {
    await init();
    final iv = encrypt.IV.fromSecureRandom(16);
    final encrypter = encrypt.Encrypter(encrypt.AES(_key!));

    final encrypted = encrypter.encrypt(plainText, iv: iv);
    // Return IV + Encrypted Data (so we can decrypt it)
    // Format: iv_base64:encrypted_base64
    return "${iv.base64}:${encrypted.base64}";
  }

  // Decrypts the encrypted text
  Future<String> decryptContent(String encryptedText) async {
    await init();
    try {
      if (!encryptedText.contains(':')) {
        return encryptedText; // Plain text fallback
      }
      final parts = encryptedText.split(':');
      if (parts.length != 2) {
        // Fallback for legacy plain text or corrupted data
        return encryptedText;
      }

      final iv = encrypt.IV.fromBase64(parts[0]);
      final encryptedData = encrypt.Encrypted.fromBase64(parts[1]);
      final encrypter = encrypt.Encrypter(encrypt.AES(_key!));

      return encrypter.decrypt(encryptedData, iv: iv);
    } catch (e) {
      // If decryption fails (e.g. wrong key, plain text), return original
      return encryptedText;
    }
  }

  // --- Public Gentle Wall Encryption (Symmetric Fixed Key) ---
  // Note: In a real high-security app, keys should not be hardcoded.
  // This provides basic privacy against database inspection.

  // 32 chars for AES-256
  static final _publicFixedKey =
      encrypt.Key.fromUtf8('TreeHoleGentleWallPublicKey2026!');
  // 16 chars for IV
  static final _publicFixedIV = encrypt.IV.fromUtf8('TreeHolePublicIV');

  String encryptPublicContent(String plainText) {
    try {
      final encrypter = encrypt.Encrypter(
          encrypt.AES(_publicFixedKey, mode: encrypt.AESMode.cbc));
      final encrypted = encrypter.encrypt(plainText, iv: _publicFixedIV);
      return encrypted.base64;
    } catch (e) {
      debugPrint("Public Encryption Error: $e");
      return plainText;
    }
  }

  String decryptPublicContent(String encryptedBase64) {
    try {
      // Check if it looks like base64
      if (encryptedBase64.isEmpty) return "";
      // Simple heuristic check or just try decrypt

      final encrypter = encrypt.Encrypter(
          encrypt.AES(_publicFixedKey, mode: encrypt.AESMode.cbc));
      final encryptedData = encrypt.Encrypted.fromBase64(encryptedBase64);
      return encrypter.decrypt(encryptedData, iv: _publicFixedIV);
    } catch (e) {
      // Fallback to original text if decryption fails (e.g. it was plain text)
      return encryptedBase64;
    }
  }
}
