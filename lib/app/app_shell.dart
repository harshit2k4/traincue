import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  static const _items = [
    (Icons.home_outlined, 'Home'),
    (Icons.train_outlined, 'Stations'),
    (Icons.confirmation_number_outlined, 'PNR'),
    (Icons.settings_outlined, 'Settings'),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: shell,
      bottomNavigationBar: Material(
        color: scheme.surfaceContainerLow,
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(child: _item(i, scheme)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _item(int i, ColorScheme scheme) {
    final selected = shell.currentIndex == i;
    final color = selected ? scheme.onSurface : scheme.onSurfaceVariant;
    return InkWell(
      onTap: () => shell.goBranch(i, initialLocation: selected),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0, 12, 0, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_items[i].$1, size: 22, color: color),
            const SizedBox(height: 4),
            Text(_items[i].$2,
                style: TextStyle(
                    fontSize: 11,
                    color: color,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w400)),
          ],
        ),
      ),
    );
  }
}
