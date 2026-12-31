import 'package:flutter/material.dart';

enum Accent {
  mint(Color(0xFF1FC48A)),
  sky(Color(0xFF4DA3FF)),
  violet(Color(0xFF9B87F5)),
  amber(Color(0xFFFFB534));

  const Accent(this.color);
  final Color color;
}

class AppPreferences {
  const AppPreferences({
    this.name = '',
    this.greeting = '',
    this.headline = 'Track your train',
    this.themeMode = ThemeMode.system,
    this.accent = Accent.mint,
    this.fromCode = '',
    this.fromName = '',
    this.toCode = '',
    this.toName = '',
    this.pinnedTrain = '',
  });

  final String fromCode;
  final String fromName;
  final String toCode;
  final String toName;
  final String pinnedTrain;

  final String name;

  /// Empty means greet by time of day.
  final String greeting;
  final String headline;
  final ThemeMode themeMode;
  final Accent accent;

  String greetingAt(DateTime time) {
    if (greeting.isNotEmpty) return greeting;
    return switch (time.hour) {
      >= 5 && < 12 => 'Good morning',
      >= 12 && < 17 => 'Good afternoon',
      _ => 'Good evening',
    };
  }

  AppPreferences copyWith({
    String? name,
    String? greeting,
    String? headline,
    ThemeMode? themeMode,
    Accent? accent,
    String? fromCode,
    String? fromName,
    String? toCode,
    String? toName,
    String? pinnedTrain,
  }) =>
      AppPreferences(
        name: name ?? this.name,
        greeting: greeting ?? this.greeting,
        headline: headline ?? this.headline,
        themeMode: themeMode ?? this.themeMode,
        accent: accent ?? this.accent,
        fromCode: fromCode ?? this.fromCode,
        fromName: fromName ?? this.fromName,
        toCode: toCode ?? this.toCode,
        toName: toName ?? this.toName,
        pinnedTrain: pinnedTrain ?? this.pinnedTrain,
      );
}
