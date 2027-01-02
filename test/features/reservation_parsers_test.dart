import 'package:flutter_test/flutter_test.dart';
import 'package:traincue/features/reservation/data/reservation_parsers.dart';

void main() {
  test('drops zero fare parts and reads string amounts', () {
    final lines = parseFare({
      'breakdown': {'baseFare': '1290', 'tatkalFare': '0', 'totalFare': '1447'},
    });

    expect(lines.map((l) => l.label), ['Base fare', 'Total']);
    expect(lines.last.amount, 1447);
  });

  test('handles missing prediction and seats', () {
    expect(parsePrediction({}), isNull);
    expect(parsePrediction({'probability': 0.85})?.percent, 85);
    expect(parseSeats(null), isEmpty);
  });
}
