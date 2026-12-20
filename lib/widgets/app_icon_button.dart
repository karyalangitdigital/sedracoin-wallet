import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_providers.dart';
import 'apple_pressable.dart';

class AppIconButton extends ConsumerWidget {
  final IconData? icon;
  final Widget? iconWidget;
  final Size size;
  final Color? color;
  final VoidCallback? onPressed;

  const AppIconButton({
    super.key,
    this.icon,
    this.iconWidget,
    this.size = const Size(40, 40),
    this.color,
    required this.onPressed,
  }) : assert(icon != null || iconWidget != null, 'Either icon or iconWidget must be provided');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider);

    return ApplePressable(
      pressedScale: 0.90,
      onPressed: () {
        ref.read(hapticUtilProvider).tap();
        onPressed?.call();
      },
      child: Container(
        height: size.height,
        width: size.width,
        decoration: BoxDecoration(
          color: theme.text10,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: iconWidget ?? Icon(icon!, color: color ?? theme.text, size: 20),
      ),
    );
  }
}
