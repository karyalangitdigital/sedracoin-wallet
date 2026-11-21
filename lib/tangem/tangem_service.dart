import 'dart:convert';
import 'package:tangem_sdk/tangem_sdk.dart';

/// Tangem response wrapper for scanned card details.
class TangemCardData {
  final String cardId;
  final String? walletPublicKey;
  final String? curve;

  const TangemCardData({
    required this.cardId,
    this.walletPublicKey,
    this.curve,
  });
}

/// Service abstraction for interacting with physical Tangem NFC cards.
/// Provides zero-cost cold storage signing and card scanning capabilities.
class TangemService {
  final TangemSdk _sdk;

  TangemService([TangemSdk? sdk]) : _sdk = sdk ?? TangemSdk();

  /// Scans a Tangem card using device NFC reader.
  /// Handles native iOS/Android NFC bottom sheet prompts.
  Future<TangemCardData> scanCard({String? initialMessageHeader}) async {
    const int idScan = 1;
    final request = JSONRPCRequest('scan', {}, idScan);
    final completeRequest = {
      'JSONRPCRequest': jsonEncode(request),
      if (initialMessageHeader != null)
        'initialMessage': Message(initialMessageHeader, 'Hold card near NFC sensor').toJson(),
    };

    final rawResponse = await _sdk.runJSONRPCRequest(completeRequest);
    final jsonRpcResponse = JSONRPCResponse.fromJson(jsonDecode(rawResponse));

    if (jsonRpcResponse.error != null) {
      throw Exception('Tangem NFC Scan error: ${jsonRpcResponse.error}');
    }

    final result = jsonRpcResponse.result as Map<String, dynamic>;
    final cardId = result['cardId'] as String;
    String? publicKey;
    String? curve;

    final wallets = result['wallets'];
    if (wallets is List && wallets.isNotEmpty) {
      final firstWallet = wallets[0] as Map<String, dynamic>;
      publicKey = firstWallet['publicKey'] as String?;
      curve = firstWallet['curve'] as String?;
    }

    return TangemCardData(
      cardId: cardId,
      walletPublicKey: publicKey,
      curve: curve,
    );
  }

  /// Signs cryptographic hashes using Tangem card's internal hardware chip.
  Future<String> signHash({
    required String cardId,
    required String walletPublicKey,
    required String hashHex,
    String? pinOrAccessCode,
  }) async {
    const int idSign = 2;
    final request = JSONRPCRequest(
      'sign_hash',
      {
        'walletPublicKey': walletPublicKey,
        'hash': hashHex,
      },
      idSign,
    );

    final completeRequest = {
      'JSONRPCRequest': jsonEncode(request),
      'cardId': cardId,
      ?'accessCode': pinOrAccessCode,
    };

    final rawResponse = await _sdk.runJSONRPCRequest(completeRequest);
    final jsonRpcResponse = JSONRPCResponse.fromJson(jsonDecode(rawResponse));

    if (jsonRpcResponse.error != null) {
      throw Exception('Tangem NFC Signature error: ${jsonRpcResponse.error}');
    }

    final result = jsonRpcResponse.result as Map<String, dynamic>;
    final signature = result['signature'] as String? ?? '';
    return signature;
  }
}
