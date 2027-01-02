import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/config/cache_ttl.dart';
import '../../../shared/format.dart';
import '../data/journey_parser.dart';
import '../domain/journey.dart';

class ItineraryCard extends ConsumerStatefulWidget {
  const ItineraryCard({super.key, required this.option});

  final Itinerary option;

  @override
  ConsumerState<ItineraryCard> createState() => _ItineraryCardState();
}

class _ItineraryCardState extends ConsumerState<ItineraryCard> {
  List<History>? _history;
  String? _message;
  bool _loading = false;

  Future<void> _loadHistory() async {
    final pairs = [
      for (final leg in widget.option.legs) {'train': leg.number, 'station': leg.to},
    ];
    setState(() {
      _loading = true;
      _message = null;
    });
    try {
      final result = await ref.read(fetcherProvider).fetch(
            'overlay/${pairs.map((p) => '${p['train']}@${p['station']}').join(',')}',
            ttl: CacheTtl.fare,
            load: () => ref.read(apiClientProvider).post('/v1/journeys/overlay', {'pairs': pairs}),
          );
      _history = parseHistory(result.data);
      if (_history!.isEmpty) _message = 'No delay history.';
    } catch (e) {
      _message = '$e';
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final option = widget.option;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                [
                  duration(option.minutes),
                  option.transfers.isEmpty ? 'Direct' : '${option.transfers.length} change',
                  if (option.recommended) 'Recommended',
                ].join(' · '),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            for (var i = 0; i < option.legs.length; i++) ...[
              _leg(option.legs[i]),
              if (i < option.transfers.length)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'Change at ${option.transfers[i].station} · wait ${duration(option.transfers[i].wait)} · ${option.transfers[i].risk}',
                    style: TextStyle(fontSize: 12, color: muted),
                  ),
                ),
            ],
            if (_history != null)
              for (final h in _history!)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text('${h.train} at ${h.station}: ${h.averageDelay} min late on average, '
                      'on time ${h.onTime} of ${h.samples}'),
                ),
            if (_message != null) Padding(padding: const EdgeInsets.all(16), child: Text(_message!)),
            if (_history == null)
              TextButton(
                onPressed: _loading ? null : _loadHistory,
                child: Text(_loading ? 'Loading' : 'Delay history'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _leg(Leg leg) => ListTile(
        title: Text('${leg.number}  ${leg.name}'),
        subtitle: Text([
          '${leg.from} ${leg.departure} → ${leg.to} ${leg.arrival}',
          leg.date,
          if (leg.classes.isNotEmpty) leg.classes,
          if (leg.delayKnown) 'Usually ${leg.expectedDelay} min late · ${leg.reliability}',
        ].join('\n')),
        onTap: () => context.push('/live/${leg.number}'),
      );
}
