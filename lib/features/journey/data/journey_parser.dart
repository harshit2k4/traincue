import '../../../shared/json.dart';
import '../domain/journey.dart';

int _int(Object? v) => asNum(v)?.round() ?? 0;

Leg _leg(Map<String, dynamic> row) {
  final train = asMap(row['train']);
  final from = asMap(row['from']);
  final to = asMap(row['to']);
  final classes = train['classes'];
  return (
    number: asText(train['number']),
    name: asText(train['name']),
    classes: classes is List ? classes.join(' ') : '',
    from: asText(from['code']),
    to: asText(to['code']),
    departure: asText(from['departure']),
    arrival: asText(to['arrival']),
    date: asText(from['date']),
    expectedDelay: _int(row['expectedDelayMinutes']),
    delayKnown: row['delayKnown'] == true,
    reliability: asText(row['reliability']),
  );
}

List<Segment> parseJourney(Object? data) => [
      for (final segment in asMaps(asMap(data)['segments']))
        (
          from: asText(segment['from']),
          to: asText(segment['to']),
          options: [
            // Direct trains are single legs.
            for (final row in asMaps(asMap(segment['plan'])['direct']))
              (legs: [_leg(row)], transfers: const <Transfer>[], minutes: _int(row['durationMinutes']), recommended: false),
            for (final row in asMaps(asMap(segment['plan'])['itineraries']))
              (
                legs: asMaps(row['legs']).map(_leg).toList(),
                transfers: [
                  for (final t in asMaps(row['transfers']))
                    (
                      station: asText(asMap(t['station'])['code']),
                      wait: _int(t['waitMinutes']),
                      risk: asText(t['risk']),
                    ),
                ],
                minutes: _int(row['totalDurationMinutes']),
                recommended: row['recommended'] == true,
              ),
          ],
        ),
    ];

List<History> parseHistory(Object? data) => [
      for (final row in asMaps(asMap(data)['delays']))
        (
          train: asText(row['train']),
          station: asText(row['station']),
          averageDelay: _int(row['arrivalDelayMinutes']),
          onTime: _int(row['ontimeCount']),
          samples: _int(row['samples']),
        ),
    ];
