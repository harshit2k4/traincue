import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/app_preferences.dart';

class PreferencesStore {
  PreferencesStore(this._prefs);

  final SharedPreferences _prefs;

  AppPreferences load() {
    const fallback = AppPreferences();
    return AppPreferences(
      name: _prefs.getString('name') ?? fallback.name,
      greeting: _prefs.getString('greeting') ?? fallback.greeting,
      headline: _prefs.getString('headline') ?? fallback.headline,
      themeMode: ThemeMode.values.asNameMap()[_prefs.getString('theme')] ??
          fallback.themeMode,
      accent: Accent.values.asNameMap()[_prefs.getString('accent')] ??
          fallback.accent,
      fromCode: _prefs.getString('fromCode') ?? '',
      fromName: _prefs.getString('fromName') ?? '',
      toCode: _prefs.getString('toCode') ?? '',
      toName: _prefs.getString('toName') ?? '',
      pinnedTrain: _prefs.getString('pinnedTrain') ?? '',
    );
  }

  Future<void> save(AppPreferences p) async {
    await _prefs.setString('name', p.name);
    await _prefs.setString('greeting', p.greeting);
    await _prefs.setString('headline', p.headline);
    await _prefs.setString('theme', p.themeMode.name);
    await _prefs.setString('accent', p.accent.name);
    await _prefs.setString('fromCode', p.fromCode);
    await _prefs.setString('fromName', p.fromName);
    await _prefs.setString('toCode', p.toCode);
    await _prefs.setString('toName', p.toName);
    await _prefs.setString('pinnedTrain', p.pinnedTrain);
  }
}
