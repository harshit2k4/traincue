import '../../../shared/json.dart';

typedef SeatDay = ({String date, String status, bool available});
typedef FareLine = ({String label, num amount});
typedef Prediction = ({int percent, String header});

List<SeatDay> parseSeats(Object? data) => [
      for (final row in asMaps(asMap(data)['calendar']))
        if (asText(row['date']).isNotEmpty)
          (
            date: asText(row['date']),
            status: asText(row['status']),
            available: row['isAvailable'] == true,
          ),
    ];

/// Non-zero parts of the fare, with the total last.
List<FareLine> parseFare(Object? data) {
  final b = asMap(asMap(data)['breakdown']);
  const labels = {
    'baseFare': 'Base fare',
    'reservationCharge': 'Reservation',
    'superfastCharge': 'Superfast',
    'tatkalFare': 'Tatkal',
    'dynamicFare': 'Dynamic fare',
    'cateringCharge': 'Catering',
    'otherCharge': 'Other',
    'goodsServiceTax': 'GST',
    'totalFare': 'Total',
  };
  return [
    for (final MapEntry(:key, :value) in labels.entries)
      if (asNum(b[key]) case final amount? when amount != 0) (label: value, amount: amount),
  ];
}

Prediction? parsePrediction(Object? data) {
  final map = asMap(data);
  final p = asNum(map['probability']);
  if (p == null) return null;
  return (percent: (p.clamp(0, 1) * 100).round(), header: asText(map['header']));
}
