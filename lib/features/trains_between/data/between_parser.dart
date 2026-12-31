import '../../../shared/json.dart';
import '../domain/trip.dart';

List<Trip> parseTrips(Object? data) => [
      for (final row in asMaps(asMap(data)['trains']))
        if (asText(asMap(row['train'])['number']).isNotEmpty)
          Trip(
            number: asText(asMap(row['train'])['number']),
            name: asText(asMap(row['train'])['name']),
            type: asText(asMap(row['train'])['type']),
            departure: asText(asMap(row['from'])['departure']),
            arrival: asText(asMap(row['to'])['arrival']),
            fromCode: asText(asMap(row['from'])['code']),
            toCode: asText(asMap(row['to'])['code']),
            minutes: asNum(row['duration'])?.round() ?? 0,
            halts: asNum(row['totalHaltsBetween'])?.round() ?? 0,
            distance: asNum(row['distance'])?.round() ?? 0,
          ),
    ];
