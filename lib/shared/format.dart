const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

String two(int n) => n.toString().padLeft(2, '0');
String month(DateTime d) => _months[d.month - 1];
String dayLabel(DateTime d) => '${_days[d.weekday - 1]}, ${d.day} ${month(d)}';
String isoDate(DateTime d) => '${d.year}-${two(d.month)}-${two(d.day)}';

/// HH:mm exactly as the server sent it, so it stays in Indian time.
String clock(String iso) => iso.length >= 16 ? iso.substring(11, 16) : '--:--';

String shiftClock(String iso, int minutes) {
  final time = clock(iso);
  if (time == '--:--') return time;
  final total = (int.parse(time.substring(0, 2)) * 60 + int.parse(time.substring(3)) + minutes) % 1440;
  return '${two(total ~/ 60)}:${two(total % 60)}';
}

String duration(int minutes) => '${minutes ~/ 60}h ${two(minutes % 60)}m';

String ago(DateTime t) {
  final m = DateTime.now().difference(t).inMinutes;
  if (m < 1) return 'Updated just now';
  if (m < 60) return 'Updated $m min ago';
  return 'Updated ${t.day} ${month(t)}, ${two(t.hour)}:${two(t.minute)}';
}
