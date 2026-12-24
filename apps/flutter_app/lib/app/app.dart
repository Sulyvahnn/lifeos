import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/lifeos_theme.dart';
import 'lifeos_shell.dart';
import 'providers.dart';

/// Root LifeOS [MaterialApp] bound to [LifeOsTheme] and persisted [ThemeMode].
class LifeOsApp extends ConsumerWidget {
  const LifeOsApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'LifeOS',
      debugShowCheckedModeBanner: false,
      theme: LifeOsTheme.light(),
      darkTheme: LifeOsTheme.dark(),
      themeMode: themeMode,
      home: const LifeOsShell(),
    );
  }
}
