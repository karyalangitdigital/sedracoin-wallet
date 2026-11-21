import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_providers.dart';
import '../util/ui_util.dart';

class BackgroundBalanceSyncService {
  Timer? _periodicTimer;
  BigInt? _lastKnownBalance;
  bool _isRunning = false;

  void startSync(WidgetRef ref) {
    if (_isRunning) return;
    _isRunning = true;

    // Check every 30 seconds while app is in background/idle
    _periodicTimer = Timer.periodic(const Duration(seconds: 30), (timer) async {
      try {
        final walletAuth = ref.read(walletAuthProvider);
        if (walletAuth == null) return;

        final balanceNotifier = ref.read(balanceNotifierProvider);
        final currentBalance = balanceNotifier.totalBalance.raw;

        if (_lastKnownBalance != null && currentBalance > _lastKnownBalance!) {
          final diff = currentBalance - _lastKnownBalance!;
          final diffSdr = (diff / BigInt.from(100000000)).toStringAsFixed(2);
          
          UIUtil.showSnackbar(
            'Deposit Received: +$diffSdr SDR added to your wallet balance!',
          );
        }

        _lastKnownBalance = currentBalance;
      } catch (_) {
        // Silent catch to prevent background errors from interrupting UI
      }
    });
  }

  void stopSync() {
    _periodicTimer?.cancel();
    _periodicTimer = null;
    _isRunning = false;
  }
}

final backgroundBalanceSyncProvider = Provider<BackgroundBalanceSyncService>((ref) {
  final service = BackgroundBalanceSyncService();
  ref.onDispose(() {
    service.stopSync();
  });
  return service;
});
