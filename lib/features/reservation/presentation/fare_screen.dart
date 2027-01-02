import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../app/theme.dart';
import '../../../core/config/cache_ttl.dart';
import '../../../shared/format.dart';
import '../../../shared/widgets/page_body.dart';
import '../../../shared/widgets/page_header.dart';
import '../data/reservation_parsers.dart';

class FareScreen extends ConsumerStatefulWidget {
  const FareScreen({super.key, required this.number, required this.from, required this.to, required this.date});

  final String number, from, to, date;

  @override
  ConsumerState<FareScreen> createState() => _FareScreenState();
}

class _FareScreenState extends ConsumerState<FareScreen> {
  static const _classes = ['SL', '3A', '3E', '2A', '1A', 'CC', 'EC', '2S'];
  static const _quotas = {'GN': 'General', 'TQ': 'Tatkal', 'PT': 'Premium Tatkal', 'LD': 'Ladies', 'SS': 'Senior'};

  late DateTime _date = DateTime.tryParse(widget.date) ?? DateTime.now();
  String _class = '3A';
  String _quota = 'GN';
  bool _loading = false;
  List<SeatDay>? _seats;
  List<FareLine>? _fare;
  String? _seatError, _fareError;

  /// Old results no longer match once a choice changes.
  void _select(VoidCallback change) => setState(() {
        change();
        _seats = null;
        _fare = null;
        _seatError = null;
        _fareError = null;
      });

  Future<Object?> _get(String kind, Duration ttl) async {
    final query = {
      'from': widget.from,
      'to': widget.to,
      'date': isoDate(_date),
      'class': _class,
      'quota': _quota,
    };
    final result = await ref.read(fetcherProvider).fetch(
          '$kind/${widget.number}/${query.values.join('/')}',
          ttl: ttl,
          load: () => ref.read(apiClientProvider).get('/v1/trains/${widget.number}/$kind', query),
        );
    return result.data;
  }

  /// Two requests. One failing does not hide the other.
  Future<void> _check() async {
    _select(() => _loading = true);
    List<SeatDay>? seats;
    List<FareLine>? fare;
    String? seatError, fareError;
    await Future.wait([
      () async {
        try {
          seats = parseSeats(await _get('seats', CacheTtl.seats));
        } catch (e) {
          seatError = '$e';
        }
      }(),
      () async {
        try {
          fare = parseFare(await _get('fare', CacheTtl.fare));
        } catch (e) {
          fareError = '$e';
        }
      }(),
    ]);
    if (!mounted) return;
    setState(() {
      _seats = seats;
      _fare = fare;
      _seatError = seatError;
      _fareError = fareError;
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
    if (picked != null) _select(() => _date = picked);
  }

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Scaffold(
      body: PageBody(
        // Choices stay locked while a check is running.
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const PageHeader(title: 'Seats and fare'),
            Text(widget.number, style: TextStyle(fontSize: 12, color: muted)),
            Text('${widget.from} – ${widget.to}',
                style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w800)),
            const SizedBox(height: 14),
            AbsorbPointer(
              absorbing: _loading,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.calendar_today_outlined),
                      title: Text(dayLabel(_date)),
                      onTap: _pickDate,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final c in _classes)
                        ChoiceChip(label: Text(c), selected: _class == c, onSelected: (_) => _select(() => _class = c)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final q in _quotas.entries)
                        ChoiceChip(
                            label: Text(q.value),
                            selected: _quota == q.key,
                            onSelected: (_) => _select(() => _quota = q.key)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(onPressed: _loading ? null : _check, child: const Text('Check (2 requests)')),
            const SizedBox(height: 16),
            if (_loading) const Center(child: CircularProgressIndicator()),
            if (_fareError != null) Text('Fare: $_fareError'),
            if (_fare != null) _fareCard(_fare!),
            const SizedBox(height: 12),
            if (_seatError != null) Text('Seats: $_seatError'),
            if (_seats != null) _seatCard(_seats!),
            if (_seats != null || _fare != null) ...[
              const SizedBox(height: 12),
              Text('Third party data. Confirm on IRCTC before booking.',
                  style: TextStyle(fontSize: 12, color: muted)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _fareCard(List<FareLine> lines) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              if (lines.isEmpty) const Text('No fare for this class.'),
              for (final line in lines)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(line.label),
                      Text('₹${line.amount}',
                          style: TextStyle(
                              fontWeight: FontWeight.w700, fontSize: line.label == 'Total' ? 20 : 14)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      );

  Widget _seatCard(List<SeatDay> days) => Card(
        child: Column(
          children: [
            if (days.isEmpty) const ListTile(title: Text('No availability data.')),
            for (final day in days)
              ListTile(
                title: Text(switch (DateTime.tryParse(day.date)) {
                  final d? => dayLabel(d),
                  null => day.date,
                }),
                trailing: Text(
                  day.status,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: day.available ? Theme.of(context).colorScheme.primary : AppColors.late(context),
                  ),
                ),
              ),
          ],
        ),
      );
}
