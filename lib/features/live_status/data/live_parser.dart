import '../../../shared/format.dart';
import '../../../shared/json.dart';
import '../domain/live_status.dart';

LiveStatus parseLive(Object? data) {
  final root = asMap(data);
  final train = asMap(root['train']);
  final next = asMap(root['nextHalt']);
  final here = asMap(root['currentLocation']);
  final delay = asNum(root['delayMinutes'])?.round() ?? 0;
  final covered = asNum(here['distanceFromOriginKm']) ?? 0;
  final total = asNum(train['distance']) ?? 0;
  final rows = asMaps(root['route']).where((r) => r['isHalt'] != false).toList();

  final stops = <Stop>[];
  for (var i = 0; i < rows.length; i++) {
    final r = rows[i];
    // The last stop only has an arrival, the first only a departure.
    final arriving = i == rows.length - 1;
    var scheduled = asText(r[arriving ? 'scheduledArrival' : 'scheduledDeparture']);
    if (scheduled.isEmpty) scheduled = asText(r['scheduledArrival']);
    final actual = asText(r[arriving ? 'actualArrival' : 'actualDeparture']);
    final reported = asNum(r[arriving ? 'delayArrival' : 'delayDeparture'])?.round();
    final passed = actual.isNotEmpty || asText(r['status']) == 'departed';
    final late = reported ?? (passed && actual.isEmpty ? 0 : delay);

    stops.add(Stop(
      code: asText(r['stationCode']),
      name: asText(r['stationName']),
      scheduled: clock(scheduled),
      expected: actual.isNotEmpty ? clock(actual) : shiftClock(scheduled, late),
      delay: late,
      platform: asText(r['platform']),
      passed: passed,
    ));
  }

  return LiveStatus(
    number: asText(root['trainNumber']),
    name: asText(root['trainName']),
    startDate: DateTime.tryParse(asText(root['startDate'])),
    delay: delay,
    progress: total > 0 ? (covered / total).clamp(0, 1).toDouble() : 0,
    durationMinutes: asNum(train['duration'])?.round() ?? 0,
    nextCode: asText(next['stationCode']),
    nextName: asText(next['stationName']),
    stops: stops,
  );
}
