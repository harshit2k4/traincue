import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/theme.dart';
import '../../../core/config/cache_ttl.dart';
import '../../../shared/format.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/page_body.dart';
import '../../../shared/widgets/page_header.dart';
import '../../settings/presentation/preferences_controller.dart';
import '../data/between_parser.dart';
import '../domain/trip.dart';
import 'trip_card.dart';

typedef TripQuery = ({String from, String to, String date});

final tripsProvider =
    FutureProvider.autoDispose.family<List<Trip>, TripQuery>((ref, q) async {
  final result = await ref.read(fetcherProvider).fetch(
        'between/${q.from}/${q.to}/${q.date}',
        ttl: CacheTtl.schedule,
        load: () => ref
            .read(apiClientProvider)
            .get('/v1/trains/between/${q.from}/${q.to}', {'date': q.date}),
      );
  return parseTrips(result.data);
});

class TrainsScreen extends ConsumerStatefulWidget {
  const TrainsScreen({super.key});

  @override
  ConsumerState<TrainsScreen> createState() => _TrainsScreenState();
}

class _TrainsScreenState extends ConsumerState<TrainsScreen> {
  final _today = DateTime.now();
  late DateTime _date = _today;
  bool _fastestFirst = false;

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(preferencesProvider);
    final query = (from: prefs.fromCode, to: prefs.toCode, date: isoDate(_date));
    final trips = ref.watch(tripsProvider(query));
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return Scaffold(
      body: PageBody(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            PageHeader(
              title: 'Trains',
              action: SquareButton(
                icon: Icons.swap_vert,
                tooltip: _fastestFirst ? 'Sort by departure' : 'Sort fastest first',
                onTap: () => setState(() => _fastestFirst = !_fastestFirst),
              ),
            ),
            Text('${dayLabel(_date)} · ${_fastestFirst ? 'Fastest first' : 'By departure'}',
                style: TextStyle(color: muted, fontSize: 12)),
            Text('${prefs.fromName} – ${prefs.toName}',
                style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w800)),
            const SizedBox(height: 14),
            Row(
              children: [
                for (var i = -1; i <= 3; i++)
                  Expanded(child: _dateTile(DateTime(_today.year, _today.month, _today.day + i))),
              ],
            ),
            const SizedBox(height: 16),
            ...trips.when(
              loading: () => const [Center(child: CircularProgressIndicator())],
              error: (e, _) => [
                EmptyState(icon: Icons.cloud_off, title: 'Could not load trains', message: '$e'),
                FilledButton(
                  onPressed: () => ref.invalidate(tripsProvider(query)),
                  child: const Text('Try again'),
                ),
              ],
              data: _list,
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _list(List<Trip> trips) {
    if (trips.isEmpty) {
      return const [EmptyState(icon: Icons.search_off, title: 'No direct trains on this date')];
    }
    final sorted = [...trips]..sort((a, b) => _fastestFirst
        ? a.minutes.compareTo(b.minutes)
        : a.departure.compareTo(b.departure));
    return [
      for (var i = 0; i < sorted.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: TripCard(
            trip: sorted[i],
            highlighted: i == 0,
            onTap: () => context.push('/live/${sorted[i].number}'),
            onFare: () => context.push(Uri(path: '/fare/${sorted[i].number}', queryParameters: {
              'from': sorted[i].fromCode,
              'to': sorted[i].toCode,
              'date': isoDate(_date),
            }).toString()),
          ),
        ),
    ];
  }

  Widget _dateTile(DateTime d) {
    final selected = isoDate(d) == isoDate(_date);
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Material(
        color: selected ? AppColors.feature(context) : scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => setState(() => _date = d),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 11),
            child: Column(
              children: [
                Text('${d.day}',
                    style: TextStyle(fontWeight: FontWeight.w700, color: selected ? Colors.white : null)),
                Text(month(d),
                    style: TextStyle(fontSize: 12, color: selected ? Colors.white60 : scheme.onSurfaceVariant)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
