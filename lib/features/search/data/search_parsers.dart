import '../domain/search_result.dart';

String? _text(Object? v) {
  final s = v?.toString().trim();
  return s == null || s.isEmpty ? null : s;
}

/// Skips broken rows instead of failing the whole list.
List<StationResult> parseStations(Object? data) => [
      if (data is List)
        for (final row in data.whereType<Map>())
          if (_text(row['code']) case final code?)
            StationResult(code, _text(row['name']) ?? code, city: _text(row['city'])),
    ];

List<TrainResult> parseTrains(Object? data) => [
      if (data is List)
        for (final row in data.whereType<Map>())
          if (_text(row['number']) case final number?)
            TrainResult(
              number,
              _text(row['name']) ?? number,
              from: _text(row['source']),
              to: _text(row['dest']),
              runDays: switch (row['runDays']) {
                final List days => days.map((d) => d.toString()).toList(),
                _ => const [],
              },
            ),
    ];
