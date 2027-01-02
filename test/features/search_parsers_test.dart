import 'package:flutter_test/flutter_test.dart';
import 'package:traincue/features/search/data/search_parsers.dart';

void main() {
  test('skips broken rows and tolerates missing fields', () {
    final trains = parseTrains([
      {'number': '12309', 'runDays': null},
      {'name': 'no number'},
      'junk',
    ]);

    expect(trains.single.code, '12309');
    expect(trains.single.name, '12309');
    expect(trains.single.runDays, isEmpty);
  });

  test('returns an empty list for unexpected data', () {
    expect(parseStations({'oops': true}), isEmpty);
    expect(parseStations(null), isEmpty);
  });
}
