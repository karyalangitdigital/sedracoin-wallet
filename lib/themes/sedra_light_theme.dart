import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'base_theme.dart';

class SedraLightTheme extends BaseTheme {
  // Apple iOS System Blue & Light Palette
  static const deepBlue = Color(0xFF007AFF); // Apple iOS Light System Blue
  static const green = Color(0xFF34C759); // Apple iOS Light System Green
  static const greenLight = Color(0xFF34C759);

  static const white = Color(0xFFFFFFFF);
  static const systemGroupedBg = Color(0xFFF2F2F7); // Apple Secondary System Background
  static const systemCardBg = Color(0xFFFFFFFF); // Clean white card surface
  static const labelPrimary = Color(0xFF000000);
  static const labelSecondary = Color(0xFF3C3C43);

  static const grey = Color(0xFF3C3C43);
  static const black = Color(0xFF000000);

  @override
  Color primary = deepBlue;
  @override
  Color primary60 = deepBlue.withValues(alpha: 0.60);
  @override
  Color primary45 = deepBlue.withValues(alpha: 0.45);
  @override
  Color primary30 = deepBlue.withValues(alpha: 0.30);
  @override
  Color primary20 = deepBlue.withValues(alpha: 0.20);
  @override
  Color primary15 = deepBlue.withValues(alpha: 0.15);
  @override
  Color primary10 = deepBlue.withValues(alpha: 0.10);

  @override
  Color success = green;
  @override
  Color success60 = green.withValues(alpha: 0.60);
  @override
  Color success30 = green.withValues(alpha: 0.30);
  @override
  Color success15 = green.withValues(alpha: 0.15);

  @override
  Color successDark = greenLight;
  @override
  Color successDark30 = greenLight.withValues(alpha: 0.30);

  @override
  Color background = systemGroupedBg;
  @override
  Color background40 = systemGroupedBg.withValues(alpha: 0.4);
  @override
  Color background00 = systemGroupedBg.withValues(alpha: 0.0);

  @override
  Color backgroundDark = systemCardBg;
  @override
  Color backgroundDark00 = systemCardBg.withValues(alpha: 0.0);

  @override
  Color backgroundDarkest = systemGroupedBg;

  @override
  Color text = labelPrimary.withValues(alpha: 0.92);
  @override
  Color text60 = labelSecondary.withValues(alpha: 0.60);
  @override
  Color text45 = labelSecondary.withValues(alpha: 0.45);
  @override
  Color text30 = labelSecondary.withValues(alpha: 0.30);
  @override
  Color text20 = labelSecondary.withValues(alpha: 0.20);
  @override
  Color text15 = labelSecondary.withValues(alpha: 0.15);
  @override
  Color text10 = grey.withValues(alpha: 0.1);
  @override
  Color text05 = grey.withValues(alpha: 0.05);
  @override
  Color text03 = grey.withValues(alpha: 0.03);

  @override
  Color overlay90 = black.withValues(alpha: 0.9);
  @override
  Color overlay85 = black.withValues(alpha: 0.85);
  @override
  Color overlay80 = black.withValues(alpha: 0.8);
  @override
  Color overlay70 = black.withValues(alpha: 0.70);
  @override
  Color overlay50 = black.withValues(alpha: 0.5);
  @override
  Color overlay30 = black.withValues(alpha: 0.3);
  @override
  Color overlay20 = black.withValues(alpha: 0.2);

  @override
  Color barrier = black.withValues(alpha: 0.7);
  @override
  Color barrierWeaker = black.withValues(alpha: 0.4);
  @override
  Color barrierWeakest = black.withValues(alpha: 0.3);
  @override
  Color barrierStronger = black.withValues(alpha: 0.85);

  @override
  Color animationOverlayMedium = white.withValues(alpha: 0.7);
  @override
  Color animationOverlayStrong = white.withValues(alpha: 0.85);

  @override
  Brightness brightness = .light;

  @override
  SystemUiOverlayStyle systemOverlayStyle = .dark.copyWith(
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: .dark,
    systemNavigationBarContrastEnforced: false,
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: .dark,
    statusBarBrightness: .light,
  );

  @override
  SystemUiOverlayStyle statusBar = .dark.copyWith(
    statusBarColor: Colors.transparent,
  );
  @override
  BoxShadow boxShadow = BoxShadow(
    color: black.withValues(alpha: 0.06),
    blurRadius: 18,
    offset: const Offset(0, 6),
    spreadRadius: 0,
  );
  @override
  BoxShadow boxShadowButton = BoxShadow(
    color: deepBlue.withValues(alpha: 0.22),
    blurRadius: 16,
    offset: const Offset(0, 6),
    spreadRadius: -2,
  );
}
