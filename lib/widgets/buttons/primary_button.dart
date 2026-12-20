import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app_providers.dart';
import '../apple_pressable.dart';

class PrimaryButton extends ConsumerWidget {
  final String title;
  final bool disabled;
  final Function? onPressed;

  const PrimaryButton({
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
                borderRadius: BorderRadius.circular(16),
                color: disabled ? theme.primary60 : theme.primary,
                boxShadow: disabled ? [] : [theme.boxShadowButton],
              ),
              height: 50,
              alignment: Alignment.center,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: styles.textStyleButtonPrimary.copyWith(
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
