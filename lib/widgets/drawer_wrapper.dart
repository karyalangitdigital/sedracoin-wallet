import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/core_providers.dart';

class DrawerWrapper extends ConsumerWidget {
  final Widget child;

  const DrawerWrapper({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider);

    final bottom = MediaQuery.heightOf(context) * 0.035;

    return Container(
      decoration: BoxDecoration(
        color: theme.backgroundDark,
      ),
      child: SafeArea(
        minimum: .only(top: 14, bottom: bottom),
        child: child,
      ),
    );
  }
}
