import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_providers.dart';

class SheetHandle extends ConsumerWidget {
  const SheetHandle({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider);

    return Container(
      margin: const EdgeInsets.only(top: 8, bottom: 4),
      height: 5,
      width: 36,
      decoration: BoxDecoration(
        color: theme.text.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }
}
