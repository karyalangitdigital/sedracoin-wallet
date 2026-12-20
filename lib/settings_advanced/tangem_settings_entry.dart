import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_providers.dart';
import '../settings_drawer/single_line_item.dart';
import '../util/ui_util.dart';

class TangemSettingsEntry extends ConsumerWidget {
  const TangemSettingsEntry({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    String? localeStr;
    try {
      localeStr = ref.watch(languageProvider).getLocaleString();
    } catch (_) {}
    final isIndo = (localeStr ?? 'en').toLowerCase().startsWith('id') ||
        (localeStr ?? 'en').toLowerCase().startsWith('ms');

    Future<void> scanTangemCard() async {
      final tangem = ref.read(tangemServiceProvider);
      try {
        final card = await tangem.scanCard(
          initialMessageHeader: 'Sedra Hardware Wallet',
        );
        UIUtil.showSnackbar('Tangem Card Detected: ${card.cardId}');
      } catch (e) {
        final errStr = e.toString().toLowerCase();
        // Tangem SDK cancellation codes / messages
        if (errStr.contains('cancelled') ||
            errStr.contains('50002') ||
            errStr.contains('user_cancelled')) {
          // Normal cancellation (user tapped outside or dismissed bottom sheet)
          UIUtil.showSnackbar(isIndo ? 'Pindaian NFC dibatalkan' : 'NFC scan cancelled');
        } else {
          UIUtil.showSnackbar(
            isIndo
                ? 'Kartu Tangem tidak terdeteksi atau tidak didukung'
                : 'Tangem card not detected or not supported',
          );
        }
      }
    }

    return SingleLineItem(
      heading: 'Tangem Hardware Wallet (NFC)',
      settingIcon: Icons.nfc_rounded,
      onPressed: scanTangemCard,
    );
  }
}

