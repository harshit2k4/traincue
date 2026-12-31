class Stop {
  const Stop({
    required this.code,
    required this.name,
    required this.scheduled,
    required this.expected,
    required this.delay,
    required this.platform,
    required this.passed,
  });

  final String code, name, scheduled, expected, platform;
  final int delay;
  final bool passed;
}

class LiveStatus {
  const LiveStatus({
    required this.number,
    required this.name,
    required this.startDate,
    required this.delay,
    required this.progress,
    required this.durationMinutes,
    required this.nextCode,
    required this.nextName,
    required this.stops,
  });

  final String number, name, nextCode, nextName;
  final DateTime? startDate;
  final int delay, durationMinutes;
  final double progress;
  final List<Stop> stops;
}
