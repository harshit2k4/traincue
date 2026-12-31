import 'package:flutter_test/flutter_test.dart';
import 'package:traincue/features/live_status/data/live_parser.dart';
import 'package:traincue/shared/format.dart';

void main() {
  test('estimates upcoming stops from the current delay', () {
    final status = parseLive({
      'delayMinutes': 12,
      'route': [
        {'stationCode': 'A', 'scheduledDeparture': '2026-12-31T23:50:00+05:30'},
        {'stationCode': 'B', 'scheduledArrival': '2027-01-01T04:40:00+05:30'},
      ],
    });

    expect(status.stops.first.expected, '00:02');
    expect(status.stops.last.expected, '04:52');
    expect(status.progress, 0);
  });

  test('survives empty data', () {
    expect(parseLive(null).stops, isEmpty);
    expect(clock(''), '--:--');
  });
}
