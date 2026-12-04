import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sedra_wallet/encrypt/crypter.dart';
import 'package:sedra_wallet/encrypt/kdf/sha256_kdf.dart';
import 'package:sedra_wallet/sedra/utils.dart';
import 'package:sedra_wallet/util/encryption_util.dart';

const kPassword = 'correct horse battery staple';
const kPlainText = 'legal winner thank year wave sausage worth useful';

void main() {
  test('new ciphertexts round-trip and use the versioned header', () {
    final encrypted = NanoCrypt.encrypt(
      Uint8List.fromList(stringToBytesUtf8(kPlainText)),
      kPassword,
    );

    expect(bytesUtf8ToString(encrypted.sublist(0, 8)), 'SedraV2!');
    expect(
      bytesUtf8ToString(NanoCrypt.decrypt(encrypted, kPassword)),
      kPlainText,
    );
  });

  test('legacy Salted__ ciphertexts still decrypt', () {
    final legacy = NanoCrypt.encrypt(
      Uint8List.fromList(stringToBytesUtf8(kPlainText)),
      kPassword,
      kdf: Sha256KDF(),
    );

    expect(bytesUtf8ToString(legacy.sublist(0, 8)), 'Salted__');
    expect(bytesUtf8ToString(NanoCrypt.decrypt(legacy, kPassword)), kPlainText);
  });

  test('isEncryptedHex recognizes both formats but not plaintext', () {
    final v2 = bytesToHex(
      NanoCrypt.encrypt(
        Uint8List.fromList(stringToBytesUtf8(kPlainText)),
        kPassword,
      ),
    );
    final legacy = bytesToHex(
      NanoCrypt.encrypt(
        Uint8List.fromList(stringToBytesUtf8(kPlainText)),
        kPassword,
        kdf: Sha256KDF(),
      ),
    );

    expect(EncryptionUtil.isEncryptedHex(v2), isTrue);
    expect(EncryptionUtil.isEncryptedHex(legacy), isTrue);
    expect(
      EncryptionUtil.isEncryptedHex(bytesToHex(stringToBytesUtf8(kPlainText))),
      isFalse,
    );
    expect(EncryptionUtil.isEncryptedHex('not hex at all'), isFalse);
  });

  test('a wrong password does not return the plaintext', () {
    final encrypted = NanoCrypt.encrypt(
      Uint8List.fromList(stringToBytesUtf8(kPlainText)),
      kPassword,
    );

    expect(
      () => bytesUtf8ToString(NanoCrypt.decrypt(encrypted, 'wrong password')),
      throwsA(anything),
    );
  });

  test('each encryption uses a fresh salt', () {
    final first = NanoCrypt.encrypt(
      Uint8List.fromList(stringToBytesUtf8(kPlainText)),
      kPassword,
    );
    final second = NanoCrypt.encrypt(
      Uint8List.fromList(stringToBytesUtf8(kPlainText)),
      kPassword,
    );

    expect(first, isNot(equals(second)));
    expect(
      bytesUtf8ToString(NanoCrypt.decrypt(second, kPassword)),
      kPlainText,
    );
  });
}
