import 'package:flutter_test/flutter_test.dart';
import 'package:traincue/features/station/data/board_parser.dart';

void main() {
  test('reads both live and timetable shapes', () {
    final trains = parseBoard({
      'trains': [
        {
          'train': {'number': '1', 'source': 'REWA'},
          'stop': {'arrival': '14:15'},
          'live': {'expectedArrivalTime': '2026-11-02T14:30:00+05:30', 'delayMinutes': 15},
        },
        {
          'train': {'number': '2', 'source': {'code': 'INDB'}, 'runDays': ['mon']},
          'stop': {'arrival': null, 'departure': '13:55'},
        },
      ],
    });

    expect(trains.first.from, 'REWA');
    expect(trains.first.arrival, '14:30');
    expect(trains.last.from, 'INDB');
    expect(trains.last.arrival, isEmpty);
    expect(trains.last.runsOn(DateTime(2027, 1, 4)), isTrue); // Monday
    expect(trains.last.runsOn(DateTime(2027, 1, 5)), isFalse);
  });
}
