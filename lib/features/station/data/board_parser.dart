import '../../../shared/format.dart';
import '../../../shared/json.dart';
import '../domain/board_train.dart';

/// The live board sends station codes as text, the timetable as objects.
String _code(Object? v) => v is Map ? asText(v['code']) : asText(v);

List<BoardTrain> parseBoard(Object? data) {
  final trains = <BoardTrain>[];
  for (final row in asMaps(asMap(data)['trains'])) {
    final train = asMap(row['train']);
    final stop = asMap(row['stop']);
    final live = asMap(row['live']);
    final number = asText(train['number']);
    if (number.isEmpty) continue;

    /// Expected time when the board has one, otherwise the timetable time.
    String time(String expected, String scheduled) {
      final iso = asText(live[expected]);
      return iso.isNotEmpty ? clock(iso) : asText(stop[scheduled]);
    }

    trains.add(BoardTrain(
      number: number,
      name: asText(train['name']),
      type: asText(train['type']),
      from: _code(train['source']),
      to: _code(train['destination']),
      arrival: time('expectedArrivalTime', 'arrival'),
      departure: time('expectedDepartureTime', 'departure'),
      platform: asText(stop['platform']),
      runDays: [
        if (train['runDays'] case final List days) ...days.map((d) => '$d'.toLowerCase()),
      ],
      state: asText(live['type']),
      delay: asNum(live['delayMinutes'])?.round() ?? 0,
    ));
  }
  return trains;
}
