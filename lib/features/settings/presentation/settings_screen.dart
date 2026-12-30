import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../shared/widgets/quota_label.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _controller = TextEditingController();
  bool _hasKey = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final key = await ref.read(apiKeyStoreProvider).read();
    if (mounted) setState(() => _hasKey = key != null && key.isNotEmpty);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _say(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _save() async {
    if (_controller.text.trim().isEmpty) return;
    await ref.read(apiKeyStoreProvider).write(_controller.text);
    _controller.clear();
    await _load();
    _say('Key saved');
  }

  Future<void> _remove() async {
    await ref.read(apiKeyStoreProvider).clear();
    await _load();
    _say('Key removed');
  }

  Future<void> _clearCache() async {
    await ref.read(cacheStoreProvider).clear();
    _say('Cache cleared');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Settings')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _controller,
              obscureText: true,
              autocorrect: false,
              enableSuggestions: false,
              decoration: InputDecoration(
                labelText: 'RailRadar API key',
                helperText: _hasKey ? 'A key is saved' : 'No key saved',
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(onPressed: _save, child: const Text('Save key')),
            TextButton(
              onPressed: _hasKey ? _remove : null,
              child: const Text('Remove key'),
            ),
            const Divider(),
            const ListTile(title: Text('Quota'), subtitle: QuotaLabel()),
            ListTile(title: const Text('Clear cache'), onTap: _clearCache),
          ],
        ),
      );
}
