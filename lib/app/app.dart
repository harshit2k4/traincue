import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/settings/presentation/preferences_controller.dart';
import 'router.dart';
import 'theme.dart';

class TrainCueApp extends ConsumerWidget {
  const TrainCueApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(preferencesProvider);
    return MaterialApp.router(
      title: 'TrainCue',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light, prefs.accent.color),
      darkTheme: buildTheme(Brightness.dark, prefs.accent.color),
      themeMode: prefs.themeMode,
      routerConfig: router,
    );
  }
}
