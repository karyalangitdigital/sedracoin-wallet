import 'dart:convert';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';

import '../model/keyiv.dart';
import 'kdf.dart';

/// PBKDF2-HMAC-SHA256 key derivation.
///
/// Unlike the legacy [Sha256Kdf], PBKDF2 deliberately makes each guessing
/// attempt expensive, which slows down offline brute-force attacks against a
/// stolen seed/mnemonic ciphertext.
class Pbkdf2Kdf extends KDF {
  /// OWASP recommends at least 600k iterations for PBKDF2-HMAC-SHA256, but a
  /// pure-Dart implementation would be unusably slow on low-end phones. This
  /// value is still high enough to make large-scale offline guessing costly.
  static const defaultIterations = 150000;

  /// 32-byte AES key + 16-byte IV.
  static const _derivedLength = 48;

  final int iterations;

  Pbkdf2Kdf({this.iterations = defaultIterations});

  @override
  KeyIV deriveKey(String password, {required Uint8List salt}) {
    final derivator = PBKDF2KeyDerivator(HMac(SHA256Digest(), 64))
      ..init(Pbkdf2Parameters(salt, iterations, _derivedLength));

    final derived = derivator.process(
      Uint8List.fromList(utf8.encode(password)),
    );

    return KeyIV(
      derived.sublist(0, 32),
      derived.sublist(32, _derivedLength),
    );
  }
}
