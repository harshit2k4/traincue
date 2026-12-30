abstract final class CacheTtl {
  static const live = Duration(minutes: 3);
  static const stationLive = Duration(minutes: 3);
  static const pnr = Duration(minutes: 15);
  static const seats = Duration(minutes: 30);
  static const exceptions = Duration(hours: 1);
  static const fare = Duration(days: 1);
  static const schedule = Duration(days: 7);
  static const lookup = Duration(days: 30);
}
