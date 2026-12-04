import 'package:freezed_annotation/freezed_annotation.dart';

import '../transaction.dart';
import '../types.dart';

part 'send_tx.freezed.dart';

final Expando<BigInt> _burnedChange = Expando<BigInt>('burnedChange');

/// Result of building a transaction with multiple recipients.
class BatchSendTx {
  final RawTransaction tx;
  final List<Payment> payments;
  final List<Utxo> utxos;
  final Amount total;
  final Amount change;
  final Address changeAddress;
  final BigInt mass;
  final BigInt burnedChange;

  const BatchSendTx({
    required this.tx,
    required this.payments,
    required this.utxos,
    required this.total,
    required this.change,
    required this.changeAddress,
    required this.mass,
    required this.burnedChange,
  });

  Amount get fee => .raw(tx.fee);
}

@freezed
sealed class SendTx with _$SendTx {
  const SendTx._();

  factory SendTx({
    required SedraUri uri,
    required RawTransaction tx,
    required List<Utxo> utxos,
    @Default(false) bool userSelected,
    required Amount amount,
    required Amount change,
    required Address changeAddress,
    String? note,
    required BigInt mass,
  }) = _SendTx;

  Address get address => uri.address;

  Amount get fee => .raw(tx.fee);

  /// Change that was too small to be a valid output and was paid as an extra
  /// fee instead of being returned to the wallet.
  BigInt get burnedChange => _burnedChange[this] ?? .zero;

  static void registerBurnedChange(SendTx tx, BigInt value) {
    if (value > .zero) {
      _burnedChange[tx] = value;
    }
  }

  Uint8List? get payload => tx.payload;

  List<Utxo>? get userSelectedUtxos => userSelected ? utxos : null;

  bool get isCompoundTx =>
      tx.inputs.length > 1 &&
      tx.outputs.length == 1 &&
      address == changeAddress;
}
