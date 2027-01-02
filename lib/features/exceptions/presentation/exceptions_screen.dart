import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/cache_ttl.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/filter_list_page.dart';
import '../../train_info/presentation/info_page.dart';
import '../data/exception_parser.dart';

/// One request for everything; filtering happens on the phone.
class ExceptionsScreen extends ConsumerStatefulWidget {
  const ExceptionsScreen({super.key});

  @override
  ConsumerState<ExceptionsScreen> createState() => _ExceptionsScreenState();
}

class _ExceptionsScreenState extends ConsumerState<ExceptionsScreen> {
  static const _types = {
    '': 'All',
    'CANCELLED': 'Cancelled',
    'PARTIALLY_CANCELLED': 'Partly cancelled',
    'RESCHEDULED': 'Rescheduled',
    'DIVERTED': 'Diverted',
  };
  static const InfoQuery _query = (path: '/v1/trains/exceptions', ttl: CacheTtl.exceptions);

  String _type = '';
  String _text = '';

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(infoProvider(_query));
    final text = _text.trim().toLowerCase();
    final alerts = data.hasValue
        ? parseAlerts(data.value)
            .where((a) => _type.isEmpty || a.types.contains(_type))
            .where((a) => '${a.number} ${a.name} ${a.from} ${a.to}'.toLowerCase().contains(text))
            .toList()
        : <TrainAlert>[];

    return FilterListPage(
      title: 'Cancellations',
      top: [
        TextFormField(
          initialValue: _text,
          onChanged: (v) => setState(() => _text = v),
          decoration: const InputDecoration(hintText: 'Filter by train or station code', prefixIcon: Icon(Icons.search)),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final t in _types.entries)
              ChoiceChip(label: Text(t.value), selected: _type == t.key, onSelected: (_) => setState(() => _type = t.key)),
          ],
        ),
        const SizedBox(height: 12),
        ...data.when(
          loading: () => const [Center(child: CircularProgressIndicator())],
          error: (e, _) => [
            EmptyState(icon: Icons.cloud_off, title: 'Not available', message: '$e'),
            FilledButton(onPressed: () => ref.invalidate(infoProvider(_query)), child: const Text('Try again')),
          ],
          data: (_) => [Text('${alerts.length} trains')],
        ),
        const SizedBox(height: 8),
      ],
      count: alerts.length,
      itemBuilder: (context, i) {
        final a = alerts[i];
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Card(
            child: ListTile(
              title: Text('${a.number}  ${a.name}'),
              subtitle: Text('${a.from} → ${a.to} · ${a.date}\n${a.message}'),
              onTap: () => context.push('/live/${a.number}'),
            ),
          ),
        );
      },
    );
  }
}
