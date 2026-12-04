import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'aes/aes_cbcpkcs7.dart';
import 'kdf/kdf.dart';
import 'kdf/pbkdf2_kdf.dart';
import 'kdf/sha256_kdf.dart';

/// Utility for encrypting and decrypting
class NanoCrypt {
  /// Legacy OpenSSL-style header used by old ciphertexts.
  static const _legacyMagic = 'Salted__';

  /// Versioned header that marks PBKDF2-derived ciphertexts.
  static const _v2Magic = 'SedraV2!';

  static const _legacySaltLength = 8;
  static const _v2SaltLength = 16;

  /// Decrypts a value with a password using AES/CBC/PKCS7.
  ///
  /// Ciphertexts written by older app versions (`Salted__` header) still use
  /// the legacy SHA-256 KDF, while new ciphertexts use PBKDF2-HMAC-SHA256.
  static Uint8List decrypt(Uint8List value, String password, {KDF? kdf}) {
    final valBytes = Uint8List.fromList(value);
    if (valBytes.length < 16) {
      throw const FormatException('Encrypted value is too short');
    }

    final header = utf8.decode(valBytes.sublist(0, 8));
    final KDF effectiveKdf;
    final int saltLength;

    if (kdf != null) {
      effectiveKdf = kdf;
      saltLength = _legacySaltLength;
    } else if (header == _v2Magic) {
      effectiveKdf = Pbkdf2Kdf();
      saltLength = _v2SaltLength;
    } else if (header == _legacyMagic) {
      effectiveKdf = Sha256KDF();
      saltLength = _legacySaltLength;
    } else {
      throw const FormatException('Unknown encrypted value header');
    }

    if (valBytes.length < 8 + saltLength) {
      throw const FormatException('Encrypted value is too short');
    }

    final salt = valBytes.sublist(8, 8 + saltLength);
    final key = effectiveKdf.deriveKey(password, salt: salt);

    final encData = valBytes.sublist(8 + saltLength);
    return AesCbcPkcs7.decrypt(encData, key: key.key, iv: key.iv);
  }

  /// Encrypts a value using AES/CBC/PKCS7 with PBKDF2-HMAC-SHA256.
  ///
  /// Passing an explicit [kdf] keeps the legacy `Salted__` layout for
  /// backwards compatibility and tests.
  static Uint8List encrypt(Uint8List value, String password, {KDF? kdf}) {
    final valBytes = Uint8List.fromList(value);
    final effectiveKdf = kdf ?? Pbkdf2Kdf();
    final saltLength = kdf == null ? _v2SaltLength : _legacySaltLength;
    final magic = kdf == null ? _v2Magic : _legacyMagic;

    final salt = Uint8List(saltLength);
    final rng = Random.secure();
    for (var i = 0; i < saltLength; i++) {
      salt[i] = rng.nextInt(256);
    }

    final keyInfo = effectiveKdf.deriveKey(password, salt: salt);
    final encrypted = AesCbcPkcs7.encrypt(
      valBytes,
      key: keyInfo.key,
      iv: keyInfo.iv,
    );

    return Uint8List.fromList(utf8.encode(magic) + salt + encrypted);
  }
}
