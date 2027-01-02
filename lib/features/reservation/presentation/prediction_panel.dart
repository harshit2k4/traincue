import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/config/cache_ttl.dart';
import '../data/reservation_parsers.dart';

/// Loads only on tap, so it costs a request only when wanted.
class PredictionPanel extends ConsumerStatefulWidget {
  const PredictionPanel({super.key, required this.pnr});

  final String pnr;

  @override
  ConsumerState<PredictionPanel> createState() => _PredictionPanelState();
}

class _PredictionPanelState extends ConsumerState<PredictionPanel> {
  Prediction? _result;
  String? _message;
  bool _loading = false;

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _message = null;
    });
    try {
      final fetched = await ref.read(fetcherProvider).fetch(
            'prediction/${widget.pnr}',
            ttl: CacheTtl.pnr,
            load: () => ref.read(apiClientProvider).get('/v1/pnr/${widget.pnr}/prediction'),
          );
      _result = parsePrediction(fetched.data);
      if (_result == null) _message = 'No prediction available.';
    } catch (e) {
      _message = '$e';
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (result == null)
            OutlinedButton(
              onPressed: _loading ? null : _load,
              child: Text(_loading ? 'Checking' : 'Check confirmation chance'),
            )
          else ...[
            Text('${result.percent}% · ${result.header}',
                style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: result.percent / 100, minHeight: 8),
            const SizedBox(height: 4),
            const Text('An estimate, not a guarantee.', style: TextStyle(fontSize: 12)),
          ],
          if (_message != null) Text(_message!),
        ],
      ),
    );
  }
}
