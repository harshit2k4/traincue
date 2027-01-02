import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/page_body.dart';
import '../../../shared/widgets/page_header.dart';
import '../../live_status/presentation/live_providers.dart';
import '../../settings/presentation/preferences_controller.dart';
import 'widgets/pinned_train.dart';
import 'widgets/route_picker.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: () => setState(() {}));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final number = ref.read(preferencesProvider).pinnedTrain;
    if (number.isEmpty) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(liveRefreshProvider)(number);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Could not refresh: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(preferencesProvider);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    // First line bold, last word light, as in the design.
    final words = prefs.headline.split(' ');
    final lead = words.length > 1 ? words.sublist(0, words.length - 1).join(' ') : prefs.headline;
    final tail = words.length > 1 ? words.last : '';
    final ready = prefs.fromCode.isNotEmpty && prefs.toCode.isNotEmpty && prefs.fromCode != prefs.toCode;

    return Scaffold(
      body: PageBody(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(prefs.greetingAt(DateTime.now()), style: TextStyle(fontSize: 12, color: muted)),
                      Text(prefs.name.isEmpty ? 'Traveller' : prefs.name,
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
                SquareButton(icon: Icons.refresh, tooltip: 'Refresh pinned train', onTap: _refresh),
              ],
            ),
            const SizedBox(height: 18),
            Text.rich(
              TextSpan(children: [
                TextSpan(text: lead),
                if (tail.isNotEmpty)
                  TextSpan(text: '\n$tail', style: const TextStyle(fontWeight: FontWeight.w400)),
              ]),
              style: const TextStyle(fontSize: 40, height: 1.05, letterSpacing: -1, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 18),
            const RoutePicker(),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: ready ? () => context.push('/trains') : null,
              child: const Text('Find trains', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
            const SizedBox(height: 20),
            PinnedTrain(number: prefs.pinnedTrain),
            const SizedBox(height: 20),
            const Text('More', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Card(
              child: Column(
                children: [
                  for (final (icon, label, path) in const [
                    (Icons.alt_route, 'Journey planner', '/journey'),
                    (Icons.warning_amber_rounded, 'Cancellations and diversions', '/exceptions'),
                    (Icons.directions_transit, 'Local trains', '/local'),
                  ])
                    ListTile(
                      leading: Icon(icon),
                      title: Text(label),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push(path),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
