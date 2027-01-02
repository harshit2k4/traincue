import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/format.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/journey.dart';
import '../../../shared/widgets/page_body.dart';
import '../../../shared/widgets/page_header.dart';
import '../../settings/presentation/preferences_controller.dart';
import '../domain/live_status.dart';
import 'live_providers.dart';
import 'stop_tile.dart';

class LiveScreen extends ConsumerWidget {
  const LiveScreen({super.key, required this.number});

  final String number;

  Future<void> _refresh(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(liveRefreshProvider)(number);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Could not refresh: $e')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pinned = ref.watch(preferencesProvider).pinnedTrain == number;
    final live = ref.watch(liveProvider(number));
    final header = PageHeader(
      title: 'Live status',
      action: SquareButton(
        icon: pinned ? Icons.star : Icons.star_border,
        tooltip: pinned ? 'Unpin' : 'Pin to home',
        onTap: () {
          final prefs = ref.read(preferencesProvider);
          ref.read(preferencesProvider.notifier)
              .change(prefs.copyWith(pinnedTrain: pinned ? '' : number));
        },
      ),
    );

    return Scaffold(
      body: PageBody(
        child: RefreshIndicator(
          onRefresh: () => _refresh(context, ref),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              header,
              ...live.when(
                skipLoadingOnReload: true,
                loading: () => const [Center(child: CircularProgressIndicator())],
                error: (e, _) => [
                  EmptyState(icon: Icons.cloud_off, title: 'No live status', message: '$e'),
                  FilledButton(onPressed: () => _refresh(context, ref), child: const Text('Try again')),
                ],
                data: (r) => _content(context, r),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _content(BuildContext context, LiveResult result) {
    final LiveStatus s = result.status;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final first = s.stops.firstOrNull;
    final last = s.stops.lastOrNull;
    return [
      Text(
        [if (s.startDate != null) dayLabel(s.startDate!), number].join(' · '),
        style: TextStyle(color: muted, fontSize: 12),
      ),
      Text(s.name, style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w800)),
      Text(result.warning == null ? ago(result.savedAt) : '${result.warning} ${ago(result.savedAt)}',
          style: TextStyle(color: muted, fontSize: 12)),
      const SizedBox(height: 14),
      if (first != null && last != null) ...[
        Card(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
                child: JourneySummary(
                  start: first.code,
                  startSub: first.scheduled,
                  middle: s.durationMinutes > 0 ? duration(s.durationMinutes) : '',
                  end: last.code,
                  endSub: last.scheduled,
                  progress: s.progress,
                ),
              ),
              const TicketCut(),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Stat('Delay', '${s.delay} min'),
                    Stat('Next stop', s.nextCode.isEmpty ? '-' : s.nextCode),
                    Stat('Expected', last.expected, align: CrossAxisAlignment.end),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (label, icon, page) in const [
              ('Coaches', Icons.view_week_outlined, 'coaches'),
              ('Delay report', Icons.history, 'delay'),
              ('Route', Icons.map_outlined, 'route'),
            ])
              ActionChip(
                avatar: Icon(icon, size: 18),
                label: Text(label),
                onPressed: () => context.push('/train/$number/$page'),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text('Tap a station for its coach position.', style: TextStyle(fontSize: 12, color: muted)),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                for (var i = 0; i < s.stops.length; i++)
                  InkWell(
                    onTap: () => context.push('/train/$number/coaches?station=${s.stops[i].code}'),
                    child: StopTile(
                      stop: s.stops[i],
                      isNext: s.stops[i].code == s.nextCode,
                      isLast: i == s.stops.length - 1,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ] else
        const EmptyState(icon: Icons.route, title: 'No route data'),
    ];
  }
}
