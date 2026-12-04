import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sedra_wallet/sedra/sedra.dart';

Address testAddress(int seed) {
  final publicKey = Uint8List(32);
  for (var i = 0; i < publicKey.length; i++) {
    publicKey[i] = (seed + i) & 0xff;
  }
  return Address.publicKey(prefix: .sedra, publicKey: publicKey);
}

Utxo utxoWithAmount(BigInt amount, String address) {
  return Utxo(
    address: address,
    outpoint: Outpoint(
      transactionId: 'a' * 64,
      index: 0,
    ),
    utxoEntry: UtxoEntry(
      amount: amount,
      scriptPublicKey: ScriptPublicKey(
        scriptPublicKey: Uint8List(0),
        version: 0,
      ),
      blockDaaScore: BigInt.zero,
      isCoinbase: false,
    ),
  );
}

void main() {
  test('batch creates one output per recipient plus change', () {
    final change = testAddress(1);
    final recipientA = testAddress(2);
    final recipientB = testAddress(3);
    final utxo = utxoWithAmount(
      kSompiPerSedra * BigInt.from(10),
      change.encodeAddress(),
    );

    final builder = TxBuilder(
      utxos: [utxo],
      changeAddress: change,
      feeRate: BigInt.one,
      minFee: BigInt.zero,
    );

    final payments = <Payment>[
      (recipientA, kSompiPerSedra * BigInt.from(2)),
      (recipientB, kSompiPerSedra * BigInt.from(2)),
    ];
    final tx = builder.createBatchTx(payments: payments);

    // Two recipient outputs plus a change output.
    expect(tx.outputs, hasLength(3));
    expect(builder.change, greaterThan(BigInt.zero));
    expect(builder.burnedChange, BigInt.zero);
    expect(builder.amount, payments.fold(BigInt.zero, (s, p) => s + p.$2));

    final outputTotal = tx.outputs.fold(BigInt.zero, (s, o) => s + o.value);
    expect(outputTotal + tx.fee, kSompiPerSedra * BigInt.from(10));

    // The change output is the last one and pays back to the change address.
    expect(tx.outputs.last.value, builder.change);
    expect(
      tx.outputs.last.scriptPublicKey.scriptPublicKey,
      payToAddressScript(change).scriptPublicKey,
    );
  });

  test('batch reports leftover change that is too small to return', () {
    final change = testAddress(4);
    final recipient = testAddress(5);
    // Large enough that the output's storage mass stays valid, but with a
    // single sompi left over that is below the minimum change target.
    final amount = BigInt.from(20_000_000);

    final builder = TxBuilder(
      utxos: [utxoWithAmount(amount + BigInt.one, change.encodeAddress())],
      changeAddress: change,
      feeRate: BigInt.zero,
      minFee: BigInt.zero,
    );

    final tx = builder.createBatchTx(payments: [(recipient, amount)]);

    // Only the recipient output exists; the 1 sompi leftover is burned.
    expect(tx.outputs, hasLength(1));
    expect(builder.change, BigInt.zero);
    expect(builder.burnedChange, BigInt.one);
    expect(tx.fee, BigInt.one);
  });

  test('batch rejects an empty recipient list', () {
    final change = testAddress(6);
    final builder = TxBuilder(
      utxos: [utxoWithAmount(kSompiPerSedra, change.encodeAddress())],
      changeAddress: change,
      feeRate: BigInt.one,
      minFee: BigInt.zero,
    );

    expect(() => builder.createBatchTx(payments: []), throwsException);
  });

  test('batch rejects more than the available balance', () {
    final change = testAddress(7);
    final builder = TxBuilder(
      utxos: [utxoWithAmount(kSompiPerSedra, change.encodeAddress())],
      changeAddress: change,
      feeRate: BigInt.one,
      minFee: BigInt.zero,
    );

    expect(
      () => builder.createBatchTx(
        payments: [(change, kSompiPerSedra * BigInt.from(2))],
      ),
      throwsException,
    );
  });
}
