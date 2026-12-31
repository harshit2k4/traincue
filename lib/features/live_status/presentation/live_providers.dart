import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/cache/cached_fetcher.dart';
import '../../../core/config/cache_ttl.dart';
import '../data/live_parser.dart';
import '../domain/live_status.dart';

typedef LiveResult = ({LiveStatus status, DateTime savedAt, String? warning});

Future<Fetched> _fetch(Ref ref, String number, bool force) =>
    ref.read(fetcherProvider).fetch(
          'live/$number',
          ttl: CacheTtl.live,
          forceRefresh: force,
          load: () => ref
              .read(apiClientProvider)
              .get('/v1/trains/$number/live', {'haltsOnly': true}),
        );

final liveProvider =
    FutureProvider.autoDispose.family<LiveResult, String>((ref, number) async {
  final result = await _fetch(ref, number, false);
  return (
    status: parseLive(result.data),
    savedAt: result.savedAt,
    warning: result.staleReason?.message,
  );
});

final liveRefreshProvider = Provider<Future<void> Function(String)>((ref) {
  return (number) async {
    try {
      await _fetch(ref, number, true);
    } finally {
      ref.invalidate(liveProvider(number));
    }
  };
});
