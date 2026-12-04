import 'dart:async';

import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stream_transform/stream_transform.dart';

import '../app_providers.dart';
import '../database/boxes.dart';
import '../sedra/types.dart';
import 'utxos_notifier.dart';

final _utxoBoxProvider = Provider.autoDispose<TypedBox<Utxo>>((ref) {
  final boxInfo = ref.watch(walletBoxInfoProvider);
  final db = ref.watch(dbProvider);

  final boxKey = boxInfo.utxo.boxKey;
  final box = db.getTypedBox<Utxo>(boxKey);

  return box;
});

final utxosChangedProvider = StreamProvider.autoDispose((ref) {
  final rpc = ref.watch(sedraRpcProvider);
  final addresses = ref.watch(allAddressesProvider);

  ref.onDispose(() async {
    try {
      await rpc.stopNotifyingUtxosChanged(addresses);
    } catch (_) {}
  });

  return rpc.notifyUtxosChanged(addresses);
});

final utxosChangedDebouncedProvider = StreamProvider.autoDispose((ref) {
  final controller = StreamController<UtxosChanged>();
  ref.listen(utxosChangedProvider, (_, next) {
    if (next.asData?.value case final message?) {
      controller.add(message);
    }
  });

  ref.onDispose(controller.close);

  return controller.stream
      .debounceBuffer(const Duration(milliseconds: 500))
      .map(UtxosChanged.merge)
      .where((merged) => merged.added.isNotEmpty || merged.removed.isNotEmpty);
});

final utxoNotifierProvider = ChangeNotifierProvider.autoDispose((ref) {
  final rpc = ref.watch(sedraRpcProvider);
  final utxoBox = ref.watch(_utxoBoxProvider);
  final log = ref.watch(loggerProvider);

  final notifier = UtxosNotifier(
    rpc: rpc,
    utxoBox: utxoBox,
    log: log,
  );

  ref.listen(
    balanceNotifierProvider.select((notifier) => notifier.balances),
    (_, balances) {
      log.d('UTXOs - Refresh with balances for ${balances.keys}');
      notifier.refreshWithBalances(balances: balances);
    },
  );

  ref.listen(utxosChangedDebouncedProvider, (_, next) {
    if (next.asData?.value case final message?) {
      final addresses = Set.of(
        message.removed.followedBy(message.added).map((utxo) => utxo.address),
      );
      log.d('UTXOs - Refresh with utxos changed for $addresses');
      notifier.refresh(addresses: addresses);
    }
  });

  ref.onDispose(() {
    notifier.disposed = true;
  });

  return notifier;
});

final utxoListProvider = Provider.autoDispose((ref) {
  return ref.watch(
    utxoNotifierProvider.select((notifier) => notifier.utxoList),
  );
});

final spendableUtxosProvider = Provider.autoDispose((ref) {
  final utxos = ref.watch(utxoListProvider);
  final virtualDaaScore = ref.read(lastKnownVirtualDaaScoreProvider);

  // Do not offer UTXOs that an in-flight (mempool or locally tracked) payment
  // already spends. Relying only on the node's mempool view is unsafe while
  // the node is slow/offline: the wallet could build a conflicting second
  // transaction and waste its fee.
  final pendingOutpoints = <String>{};
  for (final tx in ref.watch(txNotifierProvider).pendingTxs) {
    for (final input in tx.apiTx.inputs) {
      pendingOutpoints.add(
        '${input.previousOutpoint.transactionId}:'
        '${input.previousOutpoint.index}',
      );
    }
  }
  final mempoolTxs = ref.watch(pendingTxsProvider).valueOrNull;
  if (mempoolTxs != null) {
    for (final tx in mempoolTxs) {
      for (final input in tx.inputs) {
        pendingOutpoints.add(
          '${input.previousOutpoint.transactionId}:'
          '${input.previousOutpoint.index}',
        );
      }
    }
  }

  final spendableUtxos = utxos.where((utxo) {
    final outpoint =
        '${utxo.outpoint.transactionId}:${utxo.outpoint.index}';
    if (pendingOutpoints.contains(outpoint)) {
      return false;
    }
    if (!utxo.utxoEntry.isCoinbase) {
      return true;
    }
    return utxo.utxoEntry.blockDaaScore + .from(1000) < virtualDaaScore;
  }).toList();

  spendableUtxos.sort(
    (a, b) => b.utxoEntry.amount.compareTo(a.utxoEntry.amount),
  );

  return spendableUtxos;
});

final selectedUtxosProvider =
    StateProvider.autoDispose<ISet<Utxo>>((ref) => ISet());
