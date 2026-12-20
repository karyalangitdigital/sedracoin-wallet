import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_icons.dart';
import '../app_providers.dart';
import '../themes/themes.dart';
import '../widgets/reicon_icon.dart';

//Settings item without any dropdown option but rather a direct functionality
class SingleLineItem extends ConsumerWidget {
  final String heading;
  final IconData? settingIcon;
  final String? reiconPath;
  final Widget? iconWidget;
  final double iconSize;
  final VoidCallback? onPressed;

  const SingleLineItem({
    super.key,
    required this.heading,
    this.settingIcon,
    this.reiconPath,
    this.iconWidget,
    this.iconSize = 23,
    this.onPressed,
  });

  Widget _buildIcon(BaseTheme theme) {
    if (iconWidget != null) {
      return iconWidget!;
    }
    if (reiconPath != null) {
      return ReiconIcon(reiconPath!, size: iconSize, color: theme.primary);
    }
    if (settingIcon != null) {
      return Icon(settingIcon, color: theme.primary, size: iconSize);
    }
    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider);
    final styles = ref.watch(stylesProvider);

    final margins = <IconData, (double, double)>{
      AppIcons.logout: (6, 0),
      Icons.settings_applications: (0, 0),
      AppIcons.changerepresentative: (0, 6),
      AppIcons.backupseed: (1, 5),
      AppIcons.transferfunds: (2, 4),
    };

    final start = settingIcon != null ? (margins[settingIcon]?.$1 ?? 3) : 3.0;
    final end = settingIcon != null ? (margins[settingIcon]?.$2 ?? 3) : 3.0;

    return TextButton(
      style: styles.defaultTextButtonStyle,
      onPressed: () => onPressed?.call(),
      child: Container(
        height: 52,
        margin: const .directional(start: 30),
        child: Row(
          children: [
            Container(
              margin: const .directional(end: 13),
              child: Container(
                margin: .directional(top: 3, start: start, bottom: 3, end: end),
                child: _buildIcon(theme),
              ),
            ),
            Expanded(
              child: Text(
                heading,
                style: styles.textStyleSettingItemHeader,
                maxLines: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
