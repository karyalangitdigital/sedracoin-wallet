import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app_providers.dart';
import '../apple_pressable.dart';

class PrimaryOutlineButton extends ConsumerWidget {
  final String title;
  final Function? onPressed;
  final bool disabled;

  const PrimaryOutlineButton({
    super.key,
    required this.title,
    this.disabled = false,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider);
    final styles = ref.watch(stylesProvider);

    return Row(
      children: [
        Expanded(
          child: ApplePressable(
            pressedScale: disabled ? 1.0 : 0.96,
            onPressed: disabled
                ? null
                : () {
                    ref.read(hapticUtilProvider).tap();
                    onPressed?.call();
                  },
            child: Container(
              decoration: BoxDecoration(
                color: theme.backgroundDark,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: disabled
                      ? theme.primary.withValues(alpha: 0.3)
                      : theme.primary,
                  width: 1.0,
                ),
              ),
              height: 50,
              alignment: Alignment.center,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: (disabled
                          ? styles.textStyleButtonPrimaryOutlineDisabled
                          : styles.textStyleButtonPrimaryOutline)
                      .copyWith(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.2,
                  ),
                  maxLines: 1,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class PrimaryOutlineDarkButton extends ConsumerWidget {
  final String title;
  final Function? onPressed;
  final bool disabled;

  const PrimaryOutlineDarkButton({
    super.key,
    required this.title,
    this.disabled = false,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider);
    final styles = ref.watch(stylesProvider);

    return Row(
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: theme.backgroundDarkest,
              borderRadius: .circular(100),
              boxShadow: [theme.boxShadowButton],
            ),
            height: 48,
            child: OutlinedButton(
              style: disabled
                  ? styles.disabledPrimaryOutlinedDarkButtonStyle
                  : styles.outlinedPrimaryDarkButtonStyle,
              onPressed: () {
                if (!disabled) {
                  ref.read(hapticUtilProvider).tap();
                  onPressed?.call();
                }
              },
              child: FittedBox(
                fit: .scaleDown,
                child: Text(
                  title,
                  textAlign: .center,
                  style: disabled
                      ? styles.textStyleButtonPrimaryOutlineDisabled
                      : styles.textStyleButtonPrimaryOutline,
                  maxLines: 1,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
