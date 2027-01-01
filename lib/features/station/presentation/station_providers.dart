import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/cache/cached_fetcher.dart';
import '../../../core/config/cache_ttl.dart';
import '../data/board_parser.dart';
import '../domain/board_train.dart';

/// hours = 0 means the full timetable.
typedef BoardQuery = ({String code, int hours});
typedef Board = ({List<BoardTrain> trains, DateTime savedAt, String? warning});

Future<Fetched> _fetch(Ref ref, BoardQuery q, bool force) {
  final live = q.hours > 0;
  return ref.read(fetcherProvider).fetch(
        'station/${q.code}/${q.hours}',
        ttl: live ? CacheTtl.stationLive : CacheTtl.schedule,
        forceRefresh: force,
        load: () => live
            ? ref.read(apiClientProvider).get('/v1/stations/${q.code}/live', {'hours': q.hours})
            : ref.read(apiClientProvider).get('/v1/stations/${q.code}/trains'),
      );
}

final boardProvider =
    FutureProvider.autoDispose.family<Board, BoardQuery>((ref, q) async {
  final result = await _fetch(ref, q, false);
  return (
    trains: parseBoard(result.data),
    savedAt: result.savedAt,
    warning: result.staleReason?.message,
  );
});

final boardRefreshProvider = Provider<Future<void> Function(BoardQuery)>((ref) {
  return (q) async {
    try {
      await _fetch(ref, q, true);
    } finally {
      ref.invalidate(boardProvider(q));
    }
  };
});
