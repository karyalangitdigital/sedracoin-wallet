import '../rpc.dart';
import '../transaction.dart';
import '../types.dart';
import '../utils.dart';
import 'send_tx.dart';
import 'signer_base.dart';

typedef SignatureDetails = ({String signature, String hash});

class WalletService {
  final SignerBase signer;
  final RpcService rpc;

  const WalletService({
    required this.signer,
    required this.rpc,
  });

  SendTx createSendTx({
    required Address toAddress,
    required Amount amount,
    required List<Utxo> spendableUtxos,
    List<Utxo>? selectedUtxos,
    required int feeRate,
    Amount? minFee,
    required Address changeAddress,
    Uint8List? payload,
    String? note,
  }) {
    final txBuilder = TxBuilder(
      utxos: spendableUtxos,
      changeAddress: changeAddress,
      payload: payload,
      feeRate: .from(feeRate),
      minFee: minFee?.raw ?? .zero,
    );

    final tx = txBuilder.createTx(
      selectedUtxos: selectedUtxos,
      address: toAddress,
      amount: amount.raw,
    );

    final sendTx = SendTx(
      uri: SedraUri(
        address: toAddress,
        amount: amount,
      ),
      tx: tx,
      utxos: txBuilder.selectedUtxos,
      userSelected: selectedUtxos?.isNotEmpty ?? false,
      amount: amount,
      change: .raw(txBuilder.change),
      changeAddress: txBuilder.changeAddress,
      note: note,
      mass: txBuilder.mass,
    );
    SendTx.registerBurnedChange(sendTx, txBuilder.burnedChange);
    return sendTx;
  }

  BatchSendTx createBatchSendTx({
    required List<Payment> payments,
    required List<Utxo> spendableUtxos,
    required int feeRate,
    Amount? minFee,
    required Address changeAddress,
  }) {
    final txBuilder = TxBuilder(
      utxos: spendableUtxos,
      changeAddress: changeAddress,
      feeRate: .from(feeRate),
      minFee: minFee?.raw ?? .zero,
    );

    final tx = txBuilder.createBatchTx(payments: payments);
    final total = payments.fold(
      BigInt.zero,
      (sum, payment) => sum + payment.$2,
    );

    return BatchSendTx(
      tx: tx,
      payments: payments,
      utxos: txBuilder.selectedUtxos,
      total: .raw(total),
      change: .raw(txBuilder.change),
      changeAddress: txBuilder.changeAddress,
      mass: txBuilder.mass,
      burnedChange: txBuilder.burnedChange,
    );
  }

  SendTx createCompoundTx({
    required Address compoundAddress,
    required List<Utxo> utxos,
    required int feeRate,
    Amount? minFee,
  }) {
    final txBuilder = TxBuilder(
      utxos: utxos,
      changeAddress: compoundAddress,
      feeRate: .from(feeRate),
      minFee: minFee?.raw ?? .zero,
    );

    final tx = txBuilder.createCompoundTx();

    return SendTx(
      uri: SedraUri(
        address: compoundAddress,
        amount: .raw(txBuilder.amount),
      ),
      tx: tx,
      utxos: txBuilder.selectedUtxos,
      amount: .raw(txBuilder.amount),
      change: .raw(txBuilder.change),
      changeAddress: txBuilder.changeAddress,
      mass: txBuilder.mass,
    );
  }

  void _validateFee(RawTransaction tx) {
    // hard cap on fee of 100 SDR
    if (tx.fee > kSompiPerSedra * .from(100)) {
      throw Exception('Abnormal fee');
    }
  }

  Future<String> sendTransaction(RawTransaction tx, {bool rbf = false}) async {
    _validateFee(tx);

    await _signTransaction(tx);

    if (rbf) {
      return rpc.submitTransactionReplacement(tx);
    }

    final txId = await rpc.submitTransaction(tx);
    return txId;
  }

  Future<void> _signTransaction(RawTransaction tx) async {
    final hashType = SigHashType.sigHashAll;
    final reusedValues = SigHashReusedValues();

    // Sign all inputs
    for (int index = 0; index < tx.inputs.length; ++index) {
      final input = tx.inputs[index];

      final hash = getSchnorrSignatureHash(
        tx: tx,
        inputIndex: index,
        hashType: hashType,
        reusedValues: reusedValues,
      );

      final signature = await signer.sign(hash, input.address);

      final signatureScript =
          [signature.length + 1] + signature + [hashType.raw];
      input.signatureScript.setAll(0, signatureScript);
    }
  }

  Future<SignatureDetails> signPersonalMessage(
    String message, {
    required Address address,
  }) async {
    final canSign = await signer.canSignForAddress(address);
    if (!canSign) {
      throw Exception('Cannot sign for address $address');
    }

    final hash = hashPersonalMessage(message);
    final signature = await signer.sign(hash, address);

    return (signature: signature.hex, hash: hash.hex);
  }
}
