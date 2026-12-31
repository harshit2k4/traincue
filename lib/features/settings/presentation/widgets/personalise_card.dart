import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/app_preferences.dart';
import '../preferences_controller.dart';

class PersonaliseCard extends ConsumerStatefulWidget {
  const PersonaliseCard({super.key});

  @override
  ConsumerState<PersonaliseCard> createState() => _PersonaliseCardState();
}

class _PersonaliseCardState extends ConsumerState<PersonaliseCard> {
  late final _initial = ref.read(preferencesProvider);
  late final _name = TextEditingController(text: _initial.name);
  late final _greeting = TextEditingController(text: _initial.greeting);
  late final _headline = TextEditingController(text: _initial.headline);

  @override
  void dispose() {
    _name.dispose();
    _greeting.dispose();
    _headline.dispose();
    super.dispose();
  }

  Future<void> _change(AppPreferences next) =>
      ref.read(preferencesProvider.notifier).change(next);

  Future<void> _saveText() async {
    final messenger = ScaffoldMessenger.of(context);
    final headline = _headline.text.trim();
    if (headline.isEmpty) _headline.text = const AppPreferences().headline;
    await _change(ref.read(preferencesProvider).copyWith(
          name: _name.text.trim(),
          greeting: _greeting.text.trim(),
          headline: _headline.text.trim(),
        ));
    messenger.showSnackBar(const SnackBar(content: Text('Saved')));
  }

  Widget _field(TextEditingController controller, String label, int max, [String? hint]) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: TextField(
          controller: controller,
          maxLength: max,
          decoration: InputDecoration(labelText: label, helperText: hint, counterText: ''),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(preferencesProvider);
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Theme(
          data: theme.copyWith(
            inputDecorationTheme: theme.inputDecorationTheme
                .copyWith(fillColor: theme.colorScheme.surface),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Personalise', style: theme.textTheme.titleSmall),
              const SizedBox(height: 12),
              _field(_name, 'Your name', 30),
              _field(_greeting, 'Greeting', 40, 'Leave empty to follow the time of day'),
              _field(_headline, 'Home headline', 40),
              const SizedBox(height: 4),
              FilledButton(onPressed: _saveText, child: const Text('Save')),
              const SizedBox(height: 20),
              SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(value: ThemeMode.system, label: Text('Auto')),
                  ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                  ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
                ],
                selected: {prefs.themeMode},
                onSelectionChanged: (s) => _change(prefs.copyWith(themeMode: s.first)),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (final accent in Accent.values)
                    IconButton(
                      tooltip: accent.name,
                      iconSize: 36,
                      color: accent.color,
                      icon: Icon(prefs.accent == accent ? Icons.check_circle : Icons.circle),
                      onPressed: () => _change(prefs.copyWith(accent: accent)),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
