import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme.dart';
import '../../../../shared/format.dart';
import '../../../../shared/widgets/journey.dart';
import '../../../live_status/presentation/live_providers.dart';

class PinnedTrain extends ConsumerWidget {
  const PinnedTrain({super.key, required this.number});

  final String number;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final live = number.isEmpty ? null : ref.watch(liveProvider(number));
    final saved = live?.value?.savedAt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(child: Text('Pinned', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700))),
            if (saved != null) Text(ago(saved), style: TextStyle(fontSize: 12, color: muted)),
          ],
        ),
        const SizedBox(height: 10),
        Card(
          color: AppColors.feature(context),
          child: InkWell(
            onTap: number.isEmpty ? () => context.go('/stations') : () => context.push('/live/$number'),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: live == null
                  ? _note('Open a train and tap the star to pin it here.')
                  : live.when(
                      skipLoadingOnReload: true,
                      loading: () => _note('Loading $number'),
                      error: (e, _) => _note('$number: $e'),
                      data: (r) {
                        final s = r.status;
                        final first = s.stops.firstOrNull;
                        final last = s.stops.lastOrNull;
                        if (first == null || last == null) return _note('${s.name}: no route data');
                        return Column(
                          children: [
                            TrainTag(number: number, name: s.name, onDark: true),
                            const SizedBox(height: 14),
                            JourneySummary(
                              start: first.scheduled,
                              startSub: first.name,
                              middle: '',
                              end: last.scheduled,
                              endSub: last.name,
                              progress: s.progress,
                              onDark: true,
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: _note(s.nextName.isEmpty ? '' : 'Next: ${s.nextName}'),
                                ),
                                Text(
                                  s.delay > 0 ? '${s.delay} min late' : 'On time',
                                  style: const TextStyle(
                                      color: Color(0xFFFFCB52), fontSize: 12, fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _note(String text) => Text(text, style: const TextStyle(color: Colors.white, fontSize: 13));
}
