import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_providers.dart';
import '../l10n/l10n.dart';
import '../receive/receive_sheet.dart';
import '../send_sheet/send_sheet.dart';
import 'apple_pressable.dart';
import 'sheet_util.dart';

class ActionButton extends ConsumerWidget {
  final String title;
  final VoidCallback? onPressed;
  final IconData? icon;

  const ActionButton({
    super.key,
    required this.title,
    required this.onPressed,
    this.icon,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider);
    final styles = ref.watch(stylesProvider);

    return ApplePressable(
      onPressed: () {
        ref.read(hapticUtilProvider).tap();
        onPressed?.call();
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: theme.primary,
          boxShadow: [theme.boxShadowButton],
        ),
        height: 52,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 8),
            ],
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: styles.textStyleButtonPrimary.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 17,
                  letterSpacing: -0.2,
                ),
                maxLines: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ReceiveActionButton extends ConsumerWidget {
  final VoidCallback? onPressed;

  const ReceiveActionButton({
    super.key,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider);
    final l10n = l10nOf(context);

    return ActionButton(
      title: l10n.receive,
      icon: Icons.arrow_downward_rounded,
      onPressed: () {
        onPressed?.call();
        Sheets.showAppHeightNineSheet(
          context: context,
          widget: const ReceiveSheet(),
          theme: theme,
        );
      },
    );
  }
}

class SendActionButton extends ConsumerWidget {
  final VoidCallback? onPressed;

  const SendActionButton({
    super.key,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider);
    final l10n = l10nOf(context);

    Future<void> sendAction() async {
      if (onPressed != null) {
        onPressed?.call();
        return;
      }

      Sheets.showAppHeightNineSheet(
        context: context,
        widget: const SendSheet(),
        theme: theme,
      );
    }

    return ActionButton(
      title: l10n.send,
      icon: Icons.arrow_upward_rounded,
      onPressed: sendAction,
    );
  }
}
