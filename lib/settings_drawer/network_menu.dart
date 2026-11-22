import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_providers.dart';
import '../l10n/l10n.dart';
import '../settings/block_explorer.dart';
import '../settings/sedra_api_settings.dart';
import '../settings/node_settings.dart';
import '../widgets/app_icon_button.dart';
import '../widgets/drawer_wrapper.dart';
import '../widgets/gradient_widgets.dart';
import '../widgets/reicon_chevron.dart';
import 'settings_header.dart';

class NetworkMenu extends ConsumerWidget {
  final VoidCallback onBackAction;

  const NetworkMenu({super.key, required this.onBackAction});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider);
    final styles = ref.watch(stylesProvider);
    final l10n = l10nOf(context);

    return DrawerWrapper(
      child: Column(
        children: [
          Container(
            margin: const .only(bottom: 6, top: 0),
            child: Row(
              children: [
                IconButton(
                  icon: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: theme.text,
                    size: 20,
                  ),
                  tooltip: 'Back',
                  onPressed: onBackAction,
                ),
                Text(
                  l10n.networkHeader,
                  style: styles.textStyleSettingsHeader.copyWith(
                    fontSize: 20.0,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                ListView(
                  padding: const .only(top: 15),
                  children: [
                    SettingsHeader(title: l10n.preferences),
                    const NodeSettingsEntry(),
                    const SedraApiSettingsUrlEntry(),
                    const BlockExplorerEntry(),
                  ],
                ),
                const ListBottomGradient(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
