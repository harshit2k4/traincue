import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/preferences_store.dart';
import '../domain/app_preferences.dart';

final preferencesStoreProvider = Provider<PreferencesStore>(
  (ref) => throw UnimplementedError('Overridden in main.dart'),
);

final preferencesProvider =
    NotifierProvider<PreferencesController, AppPreferences>(
        PreferencesController.new);

class PreferencesController extends Notifier<AppPreferences> {
  @override
  AppPreferences build() => ref.read(preferencesStoreProvider).load();

  Future<void> change(AppPreferences next) async {
    state = next;
    await ref.read(preferencesStoreProvider).save(next);
  }
}
