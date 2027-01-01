class BoardTrain {
  const BoardTrain({
    required this.number,
    required this.name,
    required this.type,
    required this.from,
    required this.to,
    required this.arrival,
    required this.departure,
    required this.platform,
    required this.runDays,
    this.state = '',
    this.delay = 0,
  });

  final String number, name, type, from, to, arrival, departure, platform, state;
  final List<String> runDays;
  final int delay;

  bool runsOn(DateTime date) {
    const days = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];
    return runDays.isEmpty || runDays.contains(days[date.weekday - 1]);
  }
}
