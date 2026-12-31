import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'app/app.dart';
import 'app/providers.dart';
import 'core/cache/cache_store.dart';
import 'features/settings/data/preferences_store.dart';
import 'features/settings/presentation/preferences_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (Platform.isLinux) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  final cache = await SqliteCacheStore.open();
  final prefs = PreferencesStore(await SharedPreferences.getInstance());
  runApp(ProviderScope(
    // Automatic provider retries would spend the API quota.
    retry: (_, _) => null,
    overrides: [
      cacheStoreProvider.overrideWithValue(cache),
      preferencesStoreProvider.overrideWithValue(prefs),
    ],
    child: const TrainCueApp(),
  ));
}
