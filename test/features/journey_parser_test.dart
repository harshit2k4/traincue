import 'package:flutter_test/flutter_test.dart';
import 'package:traincue/features/exceptions/data/exception_parser.dart';
import 'package:traincue/features/journey/data/journey_parser.dart';

void main() {
  test('treats a direct train as a one leg option', () {
    final segments = parseJourney({
      'segments': [
        {
          'plan': {
            'direct': [
              {
                'train': {'number': '1', 'classes': ['SL', '3A']},
                'durationMinutes': 90,
              },
            ],
          },
        },
      ],
    });

    final option = segments.single.options.single;
    expect(option.legs.single.classes, 'SL 3A');
    expect(option.minutes, 90);
    expect(option.transfers, isEmpty);
  });

  test('collects every alert type', () {
    final alerts = parseAlerts({
      'trains': [
        {
          'trainNumber': '1',
          'primaryType': 'MULTIPLE',
          'multipleExceptions': [
            {'type': 'diverted'},
          ],
        },
      ],
    });

    expect(alerts.single.types, contains('DIVERTED'));
  });
}
