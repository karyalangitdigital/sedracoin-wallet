import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'base_theme.dart';

class SedraDarkTheme extends BaseTheme {
  // Apple iOS System Blue & Accents
  static const brightBlue = Color(0xFF0A84FF); // Apple iOS Dark System Blue
  static const appleIndigo = Color(0xFF5E5CE6);
  static const appleTeal = Color(0xFF64D2FF);

  static const green = Color(0xFF30D158); // Apple iOS Dark System Green
  static const greenDark = Color(0xFF30D158);

  // Apple dark mode hierarchy: Pure black canvas + Elevated system materials
  static const darkCanvas = Color(0xFF000000); // System Background (Dark)
  static const secondaryDark = Color(0xFF1C1C1E); // Secondary System Grouped Background
  static const tertiaryDark = Color(0xFF2C2C2E); // Tertiary System Fill / Card

  static const white = Color(0xFFFFFFFF);
  static const black = Color(0xFF000000);

  @override
  Color primary = brightBlue;
  @override
  Color primary60 = brightBlue.withValues(alpha: 0.6);
  @override
  Color primary45 = brightBlue.withValues(alpha: 0.45);
  @override
  Color primary30 = brightBlue.withValues(alpha: 0.3);
  @override
  Color primary20 = brightBlue.withValues(alpha: 0.2);
  @override
  Color primary15 = brightBlue.withValues(alpha: 0.15);
  @override
  Color primary10 = brightBlue.withValues(alpha: 0.1);

  @override
  Color success = green;
  @override
  Color success60 = green.withValues(alpha: 0.6);
  @override
  Color success30 = green.withValues(alpha: 0.3);
  @override
  Color success15 = green.withValues(alpha: 0.15);

  @override
  Color successDark = greenDark;
  @override
  Color successDark30 = greenDark.withValues(alpha: 0.3);

  @override
  Color background = darkCanvas;
  @override
  Color background40 = darkCanvas.withValues(alpha: 0.4);
  @override
  Color background00 = darkCanvas.withValues(alpha: 0.0);

  @override
  Color backgroundDark = secondaryDark;
  @override
  Color backgroundDark00 = secondaryDark.withValues(alpha: 0.0);

  @override
  Color backgroundDarkest = darkCanvas;

  @override
  Color text = white.withValues(alpha: 0.96);
  @override
  Color text60 = white.withValues(alpha: 0.60);
  @override
  Color text45 = white.withValues(alpha: 0.45);
  @override
  Color text30 = white.withValues(alpha: 0.30);
  @override
  Color text20 = white.withValues(alpha: 0.20);
  @override
  Color text15 = white.withValues(alpha: 0.15);
  @override
  Color text10 = white.withValues(alpha: 0.1);
  @override
  Color text05 = white.withValues(alpha: 0.05);
  @override
  Color text03 = white.withValues(alpha: 0.03);

  @override
  Color overlay20 = black.withValues(alpha: 0.2);
  @override
  Color overlay30 = black.withValues(alpha: 0.3);
  @override
  Color overlay50 = black.withValues(alpha: 0.5);
  @override
  Color overlay70 = black.withValues(alpha: 0.7);
  @override
  Color overlay80 = black.withValues(alpha: 0.8);
  @override
  Color overlay85 = black.withValues(alpha: 0.85);
  @override
  Color overlay90 = black.withValues(alpha: 0.9);

  @override
  Color barrier = black.withValues(alpha: 0.7);
  @override
  Color barrierWeaker = black.withValues(alpha: 0.4);
  @override
  Color barrierWeakest = black.withValues(alpha: 0.3);
  @override
  Color barrierStronger = black.withValues(alpha: 0.85);

  @override
  Color animationOverlayMedium = black.withValues(alpha: 0.7);
  @override
  Color animationOverlayStrong = black.withValues(alpha: 0.85);

  @override
  Brightness brightness = .dark;

  @override
  SystemUiOverlayStyle systemOverlayStyle = .light.copyWith(
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: .light,
    systemNavigationBarContrastEnforced: false,
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: .light,
    statusBarBrightness: .dark,
  );
  @override
  SystemUiOverlayStyle statusBar = .light.copyWith(
    statusBarColor: Colors.transparent,
  );

  @override
  BoxShadow boxShadow = BoxShadow(
    color: black.withValues(alpha: 0.35),
    blurRadius: 20,
    offset: const Offset(0, 8),
    spreadRadius: 0,
  );
  @override
  BoxShadow boxShadowButton = BoxShadow(
    color: brightBlue.withValues(alpha: 0.28),
    blurRadius: 16,
    offset: const Offset(0, 6),
    spreadRadius: -2,
  );
}
