import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';

import '../contacts/contact.dart';

import '../sedra/sedra.dart';
import '../transactions/transaction_types.dart';
import '../txnotes/txnotes_types.dart';
import '../push/push_types.dart';
import '../transactions/tx_sync/tx_sync_types.dart';
import '../util/vault.dart';

import '../wallet_address/wallet_address.dart';
import 'boxes.dart';
import 'json_type_adapter.dart';

typedef BoxKey = String;

int _getTypeId<T>() {
  switch (T) {
    case WalletAddress:
      return 0;
    case AddressBalance:
      return 1;
    case Contact:
      return 2;
    case Tx:
      return 3;
    case Utxo:
      return 4;
    case TxNote:
      return 5;
    case TxIndex:
      return 6;
    case PushSettings:
      return 7;
    case AddressTxSync:
      return 8;
  }
  throw 'Unknown type $T';
}

final walletAddressAdapter = JsonTypeAdapter(
  typeId: _getTypeId<WalletAddress>(),
  fromJson: WalletAddress.fromJson,
);
final addressBalanceAdapter = JsonTypeAdapter(
  typeId: _getTypeId<AddressBalance>(),
  fromJson: AddressBalance.fromJson,
);
final contactAdapter = JsonTypeAdapter(
  typeId: _getTypeId<Contact>(),
  fromJson: Contact.fromJson,
);
final txAdapter = JsonTypeAdapter(
  typeId: _getTypeId<Tx>(),
  fromJson: Tx.fromJson,
);
final utxoAdapter = JsonTypeAdapter(
  typeId: _getTypeId<Utxo>(),
  fromJson: Utxo.fromJson,
);
final txNoteAdapter = JsonTypeAdapter(
  typeId: _getTypeId<TxNote>(),
  fromJson: TxNote.fromJson,
);

final txIndexAdapter = JsonTypeAdapter(
  typeId: _getTypeId<TxIndex>(),
  fromJson: TxIndex.fromJson,
);

final pushSettingsAdapter = JsonTypeAdapter(
  typeId: _getTypeId<PushSettings>(),
  fromJson: PushSettings.fromJson,
);
final addressTxSyncAdapter = JsonTypeAdapter(
  typeId: _getTypeId<AddressTxSync>(),
  fromJson: AddressTxSync.fromJson,
);

class Database {
  Database._();

  static late Database _instance;
  factory Database() => _instance;

  static bool _isInitialized = false;
  static Future<void> _initHive() async {
    await Hive.initFlutter('sedracoin_wallet');

    Hive.registerAdapter(walletAddressAdapter);
    Hive.registerAdapter(addressBalanceAdapter);
    Hive.registerAdapter(contactAdapter);
    Hive.registerAdapter(txAdapter);
    Hive.registerAdapter(utxoAdapter);
    Hive.registerAdapter(txNoteAdapter);
    Hive.registerAdapter(txIndexAdapter);
    Hive.registerAdapter(pushSettingsAdapter);
    Hive.registerAdapter(addressTxSyncAdapter);
  }

  static Future<void> init() async {
    if (_isInitialized) return;
    await _initHive();
    _instance = Database._();
    try {
      await _instance._init();
    } catch (_) {
      // Clean recovery if previous boxes or keys are corrupted
      await reset();
    }
    _isInitialized = true;
  }

  static Future<Database> reset() async {
    await Hive.deleteFromDisk();

    _instance = Database._();
    await _instance._init();
    return _instance;
  }

  late final BoxKey contactsBox;
  late final BoxKey pushInfoBox;
  late final BoxKey settingsBox;
  late final BoxKey txNotesBox;

  static Future<HiveCipher> _getBoxCipher(BoxKey boxKey, Vault vault) async {
    var secureKey = await vault.get(boxKey);
    if (secureKey == null) {
      secureKey = Database.generateSecureKey();
      await vault.set(boxKey, secureKey);
    }
    return HiveAesCipher(base64Decode(secureKey));
  }

  Future<void> _init() async {
    await Hive.initFlutter('sedracoin_wallet');

    const kContactsBoxId = '_contactsBox';
    const kSettingsBoxId = '_settingsBox';
    const kPushInfoBoxId = '_pushInfoBox';
    const kTxNotesBoxId = '_txNotesBox';

    final vault = Vault();
    var secureKey = await vault.getDbKey();

    contactsBox =
        blake2bDigest(data: stringToBytesUtf8('$kContactsBoxId#$secureKey')).hex;
    settingsBox =
        blake2bDigest(data: stringToBytesUtf8('$kSettingsBoxId#$secureKey')).hex;
    pushInfoBox =
        blake2bDigest(data: stringToBytesUtf8('$kPushInfoBoxId#$secureKey')).hex;
    txNotesBox =
        blake2bDigest(data: stringToBytesUtf8('$kTxNotesBoxId#$secureKey')).hex;

    Future<Box> openInternalBox<T>(String box, {bool encrypted = false}) async {
      return Hive.openBox<T>(
        box,
        encryptionCipher: encrypted ? await _getBoxCipher(box, vault) : null,
      );
    }

    // Open sequentially to avoid concurrent Keystore lockups
    await openInternalBox<Contact>(contactsBox, encrypted: true);
    await openInternalBox<TxNote>(txNotesBox, encrypted: true);
    await openInternalBox<PushSettings>(pushInfoBox, encrypted: true);
    await openInternalBox(settingsBox, encrypted: true);
  }

  static Future<void> openBox<T>(
    String boxKey, {
    bool lazy = false,
    String? encryptionKey,
  }) async {
    HiveCipher? chipher;
    if (encryptionKey != null) {
      chipher = HiveAesCipher(base64Decode(encryptionKey));
    }
    if (lazy) {
      await Hive.openLazyBox<T>(boxKey, encryptionCipher: chipher);
    } else {
      await Hive.openBox<T>(boxKey, encryptionCipher: chipher);
    }
  }

  static Future<void> closeBox<T>(String boxKey, {bool lazy = false}) async {
    if (Hive.isBoxOpen(boxKey)) {
      final box = lazy ? Hive.lazyBox<T>(boxKey) : Hive.box<T>(boxKey);
      await box.close();
    }
  }

  static bool isBoxOpen(String boxKey) => Hive.isBoxOpen(boxKey);

  static Future<void> closeAll() => Hive.close();

  static String generateSecureKey() => base64Encode(Hive.generateSecureKey());

  static Future<void> removeBox(String boxKey) =>
      Hive.deleteBoxFromDisk(boxKey);

  TypedBox<T> getTypedBox<T>(BoxKey boxKey) {
    assert(Hive.isBoxOpen(boxKey));
    final box = Hive.box<T>(boxKey);
    return TypedBox(box);
  }

  IndexedTypedBox<T> getIndexedTypedBox<T>(BoxKey boxKey) {
    assert(Hive.isBoxOpen(boxKey));
    final box = Hive.box<T>(boxKey);
    return IndexedTypedBox(box);
  }

  LazyTypedBox<T> getLazyTypedBox<T>(BoxKey boxKey) {
    assert(Hive.isBoxOpen(boxKey));
    final box = Hive.lazyBox<T>(boxKey);
    return LazyTypedBox(box);
  }

  GenericBox getGenericBox(BoxKey boxKey) {
    assert(Hive.isBoxOpen(boxKey));
    final box = Hive.box(boxKey);
    return GenericBox(box);
  }

  LazyGenericBox getLazyGenericBox(BoxKey boxKey) {
    assert(Hive.isBoxOpen(boxKey));
    final box = Hive.lazyBox(boxKey);
    return LazyGenericBox(box);
  }
}
