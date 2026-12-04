import 'package:collection/collection.dart';

import 'api_client.dart';
import 'api_types.dart';
import 'json_client.dart';

class ApiService {
  static const kMaxActiveAddressBatch = 100;

  static const kMaxTxIdBatch = 500;

  static const kMaxPageLimit = 500;

  static const kTxIdFields = ['transaction_id', 'block_time'];

  final ApiClient _api;
  const ApiService(this._api);

  ApiService.url(String url) : _api = ApiClient.url(url);

  Future<int> getTxCountForAddress(String address) {
    return _api.getTransactionsCount(address: address);
  }

  Future<List<ApiTransaction>> getTxsForAddress(
    String address, {
    ResolvePreviousOutpoints resolvePreviousOutpoints = .light,
    int pageSize = 20,
    int maxPages = 100,
    required bool Function(Iterable<ApiTransaction> txs) shouldLoadMore,
  }) async {
    bool loadMore = true;
    int page = 0;
    final txs = <ApiTransaction>[];

    while (loadMore) {
      final result = await _api.getFullTransactions(
        address: address,
        resolvePreviousOutpoints: resolvePreviousOutpoints,
        limit: pageSize,
        offset: page * pageSize,
      );

      final txPage = result.map(ApiTransaction.fromJson);
      txs.addAll(txPage);

      page += 1;
      loadMore =
          txPage.length == pageSize &&
          page < maxPages &&
          shouldLoadMore(txPage);
    }

    return txs;
  }

  Future<ApiTxPage> getTxsPageForAddress(
    String address, {
    int limit = kMaxPageLimit,
    int? before,
    int? after,
    ResolvePreviousOutpoints resolvePreviousOutpoints = .light,
  }) async {
    final page = await _api.getFullTransactionsPage(
      address: address,
      limit: limit,
      before: before,
      after: after,
      resolvePreviousOutpoints: resolvePreviousOutpoints,
    );

    return ApiTxPage(
      txs: page.data.map(ApiTransaction.fromJson).toList(),
      nextBefore: page.nextBefore,
      nextAfter: page.nextAfter,
    );
  }

  Future<ApiTxIdPage> getTxIdPageForAddress(
    String address, {
    int limit = kMaxPageLimit,
    int? before,
    int? after,
  }) async {
    try {
      final page = await _api.getFullTransactionsPage(
        address: address,
        limit: limit,
        before: before,
        after: after,
        fields: kTxIdFields,
        resolvePreviousOutpoints: .no,
      );

      return ApiTxIdPage(
        ids: page.data.map(ApiTxId.fromJson).toList(),
        nextBefore: page.nextBefore,
        nextAfter: page.nextAfter,
      );
    } catch (e) {
      if (e is ApiException) {
        // Fallback for REST APIs (like Sedra) that don't support
        // /full-transactions-page or fail on specific fields query params.
        //
        // Block-time cursors are exclusive, so a page boundary that falls in
        // the middle of a block would silently drop the remaining transactions
        // of that block. Overshoot the boundary and include every transaction
        // sharing that block time before advancing the cursor.
        final txs = <ApiTxId>[];
        int offset = 0;
        const fetchLimit = 100;
        final backward = before != null || after == null;

        Future<Iterable<JsonObject>> fetchPage() async {
          try {
            return await _api.getFullTransactions(
              address: address,
              limit: fetchLimit,
              offset: offset,
              fields: kTxIdFields,
              resolvePreviousOutpoints: .no,
            );
          } catch (_) {
            return await _api.getFullTransactions(
              address: address,
              limit: fetchLimit,
              offset: offset,
            );
          }
        }

        if (backward) {
          int? boundary;
          var done = false;
          while (!done) {
            final data = await fetchPage();
            if (data.isEmpty) break;

            for (final item in data) {
              final tx = ApiTxId.fromJson(item);
              if (before != null && tx.blockTime >= before) continue;

              if (boundary == null) {
                txs.add(tx);
                if (txs.length >= limit) boundary = tx.blockTime;
              } else if (tx.blockTime == boundary) {
                txs.add(tx);
              } else if (tx.blockTime < boundary) {
                done = true;
                break;
              }
            }
            offset += fetchLimit;
          }

          return ApiTxIdPage(
            ids: txs,
            nextBefore: boundary,
            nextAfter: null,
          );
        }

        // Forward sync: the API is newest-first with an exclusive `after`
        // cursor. Walk down from the newest page until the cursor is reached,
        // then return the oldest `limit` of the new transactions so the caller
        // climbs in ascending order without skipping a block.
        final matching = <ApiTxId>[];
        var reachedCursor = false;
        while (!reachedCursor) {
          final data = await fetchPage();
          if (data.isEmpty) break;

          for (final item in data) {
            final tx = ApiTxId.fromJson(item);
            if (tx.blockTime <= after) {
              // Everything after this point in the newest-first feed is
              // already synced.
              reachedCursor = true;
              break;
            }
            matching.add(tx);
          }
          offset += fetchLimit;
        }

        matching.sort((a, b) => a.blockTime.compareTo(b.blockTime));

        int? boundary;
        for (final tx in matching) {
          if (txs.length < limit) {
            txs.add(tx);
            if (txs.length >= limit) boundary = tx.blockTime;
          } else if (tx.blockTime == boundary) {
            txs.add(tx);
          } else if (tx.blockTime > boundary!) {
            break;
          }
        }

        return ApiTxIdPage(
          ids: txs,
          nextBefore: null,
          nextAfter: boundary,
        );
      }
      rethrow;
    }
  }

  Future<List<ApiTransaction>> getTxsWithIds(
    Iterable<String> ids, {
    ResolvePreviousOutpoints resolvePreviousOutpoints = .light,
  }) async {
    final txs = <ApiTransaction>[];

    for (final idsSlice in ids.slices(kMaxTxIdBatch)) {
      final data = await _api.getTransactions(
        ids: idsSlice,
        resolvePreviousOutpoints: resolvePreviousOutpoints,
      );

      final transactions = data.map(ApiTransaction.fromJson);
      txs.addAll(transactions);
    }

    return txs;
  }

  Future<ApiTransaction?> getTxWithId(
    String id, {
    ResolvePreviousOutpoints resolvePreviousOutpoints = .light,
  }) async {
    final data = await _api.getTransaction(
      id: id,
      resolvePreviousOutpoints: resolvePreviousOutpoints,
    );
    if (data == null) {
      return null;
    }
    final result = ApiTransaction.fromJson(data);

    return result;
  }

  Future<List<ApiActiveAddress>> checkActive({
    required Iterable<String> addresses,
  }) async {
    final result = <ApiActiveAddress>[];

    for (final batch in addresses.slices(kMaxActiveAddressBatch)) {
      try {
        final data = await _api.getActive(addresses: batch);
        result.addAll(data.map(ApiActiveAddress.fromJson));
      } catch (e) {
        if (e is ApiException && e.statusCode == 404) {
          for (final address in batch) {
            try {
              final count = await getTxCountForAddress(address);
              if (count > 0) {
                result.add(
                  ApiActiveAddress(
                    address: address,
                    active: true,
                    lastTxBlockTime: 1,
                  ),
                );
              }
            } catch (_) {}
          }
        } else {
          rethrow;
        }
      }
    }

    return result;
  }
}
