import 'package:flutter_test/flutter_test.dart';
import 'package:traincue/features/train_info/data/train_info_parsers.dart';

void main() {
  test('reads route points as longitude then latitude', () {
    final route = parseRoute({
      'geojson': {
        'geometry': {
          'coordinates': [
            [75.7, 22.5],
            ['bad'],
          ],
        },
      },
    });

    expect(route.line.single.x, 75.7);
    expect(route.line.single.y, 22.5);
  });

  test('joins main and side berths', () {
    final layout = parseCoaches({
      'blueprints': {
        '3A': {
          'cabins': [
            {
              'main': [{'number': 1, 'type': 'LB'}],
              'side': [{'number': 7, 'type': 'SL'}],
            },
          ],
        },
      },
    });

    expect(layout.cabins['3A']!.single.map((b) => b.number), ['1', '7']);
    expect(parseDelay(null).stops, isEmpty);
  });
}
