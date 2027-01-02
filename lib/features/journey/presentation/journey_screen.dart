import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/config/cache_ttl.dart';
import '../../../shared/format.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/filter_list_page.dart';
import '../../home/presentation/widgets/route_picker.dart';
import '../../settings/presentation/preferences_controller.dart';
import '../data/journey_parser.dart';
import '../domain/journey.dart';
import 'itinerary_card.dart';

class JourneyScreen extends ConsumerStatefulWidget {
  const JourneyScreen({super.key});

  @override
  ConsumerState<JourneyScreen> createState() => _JourneyScreenState();
}

class _JourneyScreenState extends ConsumerState<JourneyScreen> {
  DateTime _date = DateTime.now();
  int _maxTransfers = 1;
  String _via = '';
  List<Segment>? _segments;
  String? _message;
  bool _loading = false;
  int _requestId = 0;

  /// Results are dropped when any choice changes.
  void _reset() {
    _requestId++;
    _segments = null;
    _message = null;
    _loading = false;
  }

  Future<void> _plan() async {
    final prefs = ref.read(preferencesProvider);
    final stops = [prefs.fromCode, if (_via.isNotEmpty) _via.toUpperCase(), prefs.toCode];
    if (prefs.fromCode.isEmpty || prefs.toCode.isEmpty) {
      setState(() => _message = 'Choose both stations first.');
      return;
    }
    for (var i = 1; i < stops.length; i++) {
      if (stops[i] == stops[i - 1]) {
        setState(() => _message = 'Two stops in a row are the same.');
        return;
      }
    }
    final body = {
      'stops': stops,
      'date': isoDate(_date),
      'maxTransfers': _maxTransfers,
      'maxItineraries': 10,
    };
    setState(() {
      _reset();
      _loading = true;
    });
    final id = _requestId;
    List<Segment>? segments;
    String? message;
    try {
      final result = await ref.read(fetcherProvider).fetch(
            'journey/${jsonEncode(body)}',
            ttl: CacheTtl.exceptions,
            load: () => ref.read(apiClientProvider).post('/v1/journeys/plan', body),
          );
      segments = parseJourney(result.data);
    } catch (e) {
      message = '$e';
    }
    if (!mounted || id != _requestId) return;
    setState(() {
      _segments = segments;
      _message = message;
      _loading = false;
    });
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.isBefore(today) ? today : _date,
      firstDate: today,
      lastDate: today.add(const Duration(days: 120)),
    );
    if (picked == null) return;
    setState(() {
      _date = picked;
      _reset();
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(preferencesProvider, (_, _) => setState(_reset));
    // One list of headings and cards, built lazily.
    final rows = <Object>[
      for (final s in _segments ?? const <Segment>[]) ...[
        '${s.from} → ${s.to}${s.options.isEmpty ? ': no options found' : ''}',
        ...s.options,
      ],
    ];
    return FilterListPage(
      title: 'Journey planner',
      top: [
        const RoutePicker(),
        const SizedBox(height: 10),
        TextFormField(
          initialValue: _via,
          maxLength: 10,
          textCapitalization: TextCapitalization.characters,
          onChanged: (v) => setState(() {
            _via = v.trim();
            _reset();
          }),
          decoration: const InputDecoration(hintText: 'Via station code (optional)', counterText: ''),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _pickDate,
          icon: const Icon(Icons.calendar_today_outlined),
          label: Text(dayLabel(_date)),
        ),
        Wrap(
          spacing: 8,
          children: [
            for (final n in const [0, 1, 2])
              ChoiceChip(
                label: Text(n == 0 ? 'Direct' : 'Up to $n changes'),
                selected: _maxTransfers == n,
                onSelected: (_) => setState(() {
                  _maxTransfers = n;
                  _reset();
                }),
              ),
          ],
        ),
        const SizedBox(height: 10),
        FilledButton(onPressed: _loading ? null : _plan, child: const Text('Plan journey')),
        const SizedBox(height: 12),
        if (_loading) const Center(child: CircularProgressIndicator()),
        if (_message != null) EmptyState(icon: Icons.info_outline, title: _message!),
      ],
      count: rows.length,
      itemBuilder: (context, i) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: switch (rows[i]) {
          final Itinerary option => ItineraryCard(key: ValueKey(option), option: option),
          final heading => Text('$heading', style: const TextStyle(fontWeight: FontWeight.w700)),
        },
      ),
    );
  }
}
