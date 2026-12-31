class Trip {
  const Trip({
    required this.number,
    required this.name,
    required this.type,
    required this.departure,
    required this.arrival,
    required this.fromCode,
    required this.toCode,
    required this.minutes,
    required this.halts,
    required this.distance,
  });

  final String number, name, type, departure, arrival, fromCode, toCode;
  final int minutes, halts, distance;
}
