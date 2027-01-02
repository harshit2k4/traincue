import 'dart:math';

import '../../../shared/json.dart';
import '../domain/train_info.dart';

int _int(Object? v) => asNum(v)?.round() ?? 0;

DelayReport parseDelay(Object? data) {
  final root = asMap(data);
  final summary = asMap(root['summary']);
  final worst = asMap(summary['maxDelayStation']);
  return (
    punctuality: asNum(summary['punctualityPercentage']) ?? 0,
    averageArrival: _int(summary['averageArrivalDelayMinutes']),
    worst: asText(worst['stationCode']),
    stops: [
      for (final r in asMaps(root['route']))
        (
          code: asText(r['stationCode']),
          name: asText(r['stationName']),
          arrival: _int(r['arrivalDelayMinutes']),
          departure: _int(r['departureDelayMinutes']),
        ),
    ],
  );
}

CoachLayout parseCoaches(Object? data) {
  final root = asMap(data);
  final station = asMap(root['station']);
  return (
    rake: [
      for (final c in asMaps(root['rake']))
        (
          code: asText(c['code']),
          classCode: asText(c['classType']),
          className: asText(c['className']),
          berths: _int(c['totalBerths']),
        ),
    ],
    cabins: {
      for (final MapEntry(:key, :value) in asMap(root['blueprints']).entries)
        key: [
          for (final cabin in asMaps(asMap(value)['cabins']))
            [
              for (final part in ['main', 'side'])
                for (final b in asMaps(cabin[part]))
                  (number: asText(b['number']), type: asText(b['type'])),
            ],
        ],
    },
    platform: asText(station['platform']),
    reversal: root['reversal'] == true,
  );
}

/// GeoJSON sends [lng, lat]. x is longitude and y is latitude.
RouteMap parseRoute(Object? data) {
  final root = asMap(data);
  final coordinates = asMap(asMap(root['geojson'])['geometry'])['coordinates'];
  return (
    line: [
      if (coordinates is List)
        for (final pair in coordinates)
          if (pair is List && pair.length >= 2)
            if ((asNum(pair[0]), asNum(pair[1])) case (final x?, final y?))
              Point(x.toDouble(), y.toDouble()),
    ],
    stops: [
      for (final s in asMaps(root['stops']))
        if ((asNum(s['lng']), asNum(s['lat'])) case (final x?, final y?))
          (code: asText(s['code']), name: asText(s['name']), at: Point(x.toDouble(), y.toDouble())),
    ],
  );
}
