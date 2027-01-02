import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/config/cache_ttl.dart';
import '../../../shared/format.dart';
import '../../../shared/json.dart';
import '../../../shared/widgets/journey.dart';
import '../../../shared/widgets/page_body.dart';
import 'prediction_panel.dart';

class PnrScreen extends ConsumerStatefulWidget {
  const PnrScreen({super.key});

  @override
  ConsumerState<PnrScreen> createState() => _PnrScreenState();
}

class _PnrScreenState extends ConsumerState<PnrScreen> {
  final _controller = TextEditingController();
  Map<String, dynamic>? _data;
  String? _message;
  bool _loading = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    final pnr = _controller.text;
    if (_loading) return;
    if (pnr.length != 10) {
      setState(() => _message = 'A PNR has 10 digits.');
      return;
    }
    setState(() {
      _loading = true;
      _message = null;
      _data = null;
    });
    try {
      final result = await ref.read(fetcherProvider).fetch(
            'pnr/$pnr',
            ttl: CacheTtl.pnr,
            load: () => ref.read(apiClientProvider).get('/v1/pnr/$pnr'),
          );
      _data = asMap(result.data);
      _message = result.staleReason == null ? null : '${result.staleReason!.message} ${ago(result.savedAt)}';
    } catch (e) {
      _message = '$e';
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: PageBody(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text('PNR status', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800)),
              const SizedBox(height: 16),
              TextField(
                controller: _controller,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                onSubmitted: (_) => _check(),
                decoration: const InputDecoration(hintText: '10 digit PNR'),
              ),
              const SizedBox(height: 12),
              FilledButton(onPressed: _loading ? null : _check, child: const Text('Check status')),
              const SizedBox(height: 16),
              if (_loading) const Center(child: CircularProgressIndicator()),
              if (_message != null) Text(_message!),
              if (_data != null) _ticket(_data!),
            ],
          ),
        ),
      );

  Widget _ticket(Map<String, dynamic> d) {
    final train = asMap(d['train']);
    final journey = asMap(d['journey']);
    final from = asMap(train['boardingPoint']);
    final to = asMap(train['reservationUpto']);
    return Card(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              children: [
                TrainTag(number: asText(train['number']), name: asText(train['name'])),
                const SizedBox(height: 14),
                JourneySummary(
                  start: asText(from['code']),
                  startSub: asText(from['name']),
                  middle: asText(journey['date']),
                  end: asText(to['code']),
                  endSub: asText(to['name']),
                  progress: 0.5,
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Stat('Class', asText(journey['class'])),
                    Stat('Quota', asText(journey['quota'])),
                    Stat('Chart', asMap(d['charting'])['isPrepared'] == true ? 'Ready' : 'Pending',
                        align: CrossAxisAlignment.end),
                  ],
                ),
              ],
            ),
          ),
          const TicketCut(),
          // Only useful while someone is still waiting for a berth.
          if (asMaps(d['passengers']).any((p) => p['isWaitlisted'] == true || p['isRAC'] == true))
            PredictionPanel(key: ValueKey(asText(d['pnrNumber'])), pnr: asText(d['pnrNumber'])),
          for (final p in asMaps(d['passengers']))
            ListTile(
              title: Text('Passenger ${asText(p['passengerNumber'])}'),
              subtitle: Text('Booked ${asText(p['bookingStatus'])}'),
              trailing: Text(
                [asText(p['currentStatus']), asText(p['coach']), asText(p['berthNumber']), asText(p['berthCode'])]
                    .where((v) => v.isNotEmpty && v != '0')
                    .join(' '),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
        ],
      ),
    );
  }
}
