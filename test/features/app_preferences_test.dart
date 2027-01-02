import 'package:flutter_test/flutter_test.dart';
import 'package:traincue/features/settings/domain/app_preferences.dart';

void main() {
  test('greets by time of day', () {
    const prefs = AppPreferences();
    String at(int hour) => prefs.greetingAt(DateTime(2027, 1, 1, hour));

    expect(at(5), 'Good morning');
    expect(at(12), 'Good afternoon');
    expect(at(17), 'Good evening');
    expect(at(2), 'Good evening');
  });

  test('a custom greeting wins', () {
    const prefs = AppPreferences(greeting: 'Namaste');

    expect(prefs.greetingAt(DateTime(2027, 1, 1, 9)), 'Namaste');
  });
}
