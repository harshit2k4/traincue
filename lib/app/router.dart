import 'package:go_router/go_router.dart';

import '../features/exceptions/presentation/exceptions_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/journey/presentation/journey_screen.dart';
import '../features/live_status/presentation/live_screen.dart';
import '../features/reservation/presentation/fare_screen.dart';
import '../features/reservation/presentation/pnr_screen.dart';
import '../features/search/presentation/search_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/station/presentation/station_screen.dart';
import '../features/suburban/presentation/suburban_screen.dart';
import '../features/train_info/presentation/coaches_screen.dart';
import '../features/train_info/presentation/delay_screen.dart';
import '../features/train_info/presentation/route_screen.dart';
import '../features/trains_between/presentation/trains_screen.dart';
import 'app_shell.dart';

StatefulShellBranch _branch(String path, GoRouterWidgetBuilder builder) =>
    StatefulShellBranch(routes: [GoRoute(path: path, builder: builder)]);

final router = GoRouter(
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (_, _, shell) => AppShell(shell: shell),
      branches: [
        _branch('/', (_, _) => const HomeScreen()),
        _branch('/stations', (_, _) => const SearchScreen()),
        _branch('/pnr', (_, _) => const PnrScreen()),
        _branch('/settings', (_, _) => const SettingsScreen()),
      ],
    ),
    GoRoute(path: '/pick-station', builder: (_, _) => const SearchScreen(pickStation: true)),
    GoRoute(path: '/trains', builder: (_, _) => const TrainsScreen()),
    GoRoute(
      path: '/station/:code',
      builder: (_, state) {
        final code = state.pathParameters['code']!;
        return StationScreen(code: code, name: state.uri.queryParameters['name'] ?? code);
      },
    ),
    GoRoute(
      path: '/fare/:number',
      builder: (_, state) {
        final q = state.uri.queryParameters;
        return FareScreen(
          number: state.pathParameters['number']!,
          from: q['from'] ?? '',
          to: q['to'] ?? '',
          date: q['date'] ?? '',
        );
      },
    ),
    GoRoute(
      path: '/train/:number/coaches',
      builder: (_, state) => CoachesScreen(
        number: state.pathParameters['number']!,
        station: state.uri.queryParameters['station'],
      ),
    ),
    GoRoute(
      path: '/train/:number/delay',
      builder: (_, state) => DelayScreen(number: state.pathParameters['number']!),
    ),
    GoRoute(
      path: '/train/:number/route',
      builder: (_, state) => RouteScreen(number: state.pathParameters['number']!),
    ),
    GoRoute(path: '/journey', builder: (_, _) => const JourneyScreen()),
    GoRoute(path: '/exceptions', builder: (_, _) => const ExceptionsScreen()),
    GoRoute(path: '/local', builder: (_, _) => const SuburbanScreen()),
    GoRoute(
      path: '/live/:number',
      builder: (_, state) => LiveScreen(number: state.pathParameters['number']!),
    ),
  ],
);
