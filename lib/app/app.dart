import 'package:flutter/material.dart';

import 'router.dart';
import 'theme.dart';

class TrainCueApp extends StatelessWidget {
  const TrainCueApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp.router(
        title: 'TrainCue',
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        routerConfig: router,
      );
}
