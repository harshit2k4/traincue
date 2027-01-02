import '../../../shared/json.dart';

typedef TrainAlert = ({
  String number,
  String name,
  String date,
  String from,
  String to,
  String message,
  Set<String> types,
});

List<TrainAlert> parseAlerts(Object? data) => [
      for (final row in asMaps(asMap(data)['trains']))
        if (asText(row['trainNumber']).isNotEmpty)
          (
            number: asText(row['trainNumber']),
            name: asText(row['trainName']),
            date: asText(row['startDate']),
            from: asText(row['sourceStationCode']),
            to: asText(row['destinationStationCode']),
            message: asText(row['message']),
            types: {
              asText(row['primaryType']).toUpperCase(),
              for (final e in [...asMaps(row['exceptions']), ...asMaps(row['multipleExceptions'])])
                asText(e['type']).toUpperCase(),
            },
          ),
    ];
