// ignore_for_file: constant_identifier_names

import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../themes/themes.dart';
import 'setting_item.dart';

enum ThemeOptions {
  SEDRA_DARK,
  SEDRA_LIGHT;

  // Backward compatibility alias
  static const ThemeOptions KASPIUM_DARK = SEDRA_DARK;
  static const ThemeOptions KASPIUM_LIGHT = SEDRA_LIGHT;
}

class ThemeSetting extends SettingSelectionItem {
  final ThemeOptions theme;

  const ThemeSetting(this.theme);

  @override
  String getDisplayName(BuildContext context) {
    final l10n = l10nOf(context);

    return switch (theme) {
      .SEDRA_LIGHT => l10n.themeLight,
      .SEDRA_DARK => l10n.themeDark,
    };
  }

  BaseTheme getTheme() {
    return switch (theme) {
      .SEDRA_LIGHT => SedraLightTheme(),
      .SEDRA_DARK => SedraDarkTheme(),
    };
  }

  // For saving to shared prefs
  String getId() => theme.name;
}
