import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers.dart';

class ApiKeyCard extends ConsumerStatefulWidget {
  const ApiKeyCard({super.key});

  @override
  ConsumerState<ApiKeyCard> createState() => _ApiKeyCardState();
}

class _ApiKeyCardState extends ConsumerState<ApiKeyCard> {
  final _controller = TextEditingController();
  String? _saved;
  String? _error;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    _run(() async {});
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Runs a storage action, then reloads. Failures are shown, not swallowed.
  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
      final key = await ref.read(apiKeyStoreProvider).read();
      if (!mounted) return;
      setState(() {
        _saved = key == null || key.isEmpty ? null : key;
        _error = null;
      });
    } catch (e) {
      if (mounted) setState(() => _error = 'Secure storage failed: $e');
    }
  }

  Future<void> _save() async {
    final key = _controller.text.trim();
    if (key.isEmpty) return;
    await _run(() async {
      await ref.read(apiKeyStoreProvider).write(key);
      _controller.clear();
    });
  }

  String _mask(String key) => key.length <= 8
      ? '••••••••'
      : '${key.substring(0, 3)}••••••••${key.substring(key.length - 4)}';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final saved = _saved;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('RailRadar API key', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            if (saved == null)
              const Text('No key saved yet')
            else
              Row(
                children: [
                  Icon(Icons.check_circle, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Expanded(child: Text('Saved: ${_mask(saved)}')),
                  IconButton(
                    tooltip: 'Remove key',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _run(ref.read(apiKeyStoreProvider).clear),
                  ),
                ],
              ),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              obscureText: !_visible,
              autocorrect: false,
              enableSuggestions: false,
              onSubmitted: (_) => _save(),
              decoration: InputDecoration(
                hintText: saved == null ? 'Paste your key' : 'Paste a new key to replace',
                suffixIcon: IconButton(
                  icon: Icon(_visible ? Icons.visibility_off : Icons.visibility),
                  onPressed: () => setState(() => _visible = !_visible),
                ),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(onPressed: _save, child: const Text('Save key')),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
            ],
          ],
        ),
      ),
    );
  }
}
