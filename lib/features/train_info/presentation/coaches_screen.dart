import 'package:flutter/material.dart';

import '../../../core/config/cache_ttl.dart';
import '../../../shared/widgets/empty_state.dart';
import '../data/train_info_parsers.dart';
import '../domain/train_info.dart';
import 'info_page.dart';
import 'rake_view.dart';

class CoachesScreen extends StatelessWidget {
  const CoachesScreen({super.key, required this.number, this.station});

  final String number;

  /// When set, shows the formation and platform at that station.
  final String? station;

  @override
  Widget build(BuildContext context) => InfoPage(
        title: station == null ? 'Coaches' : 'Coaches at $station',
        number: number,
        query: (
          path: '/v1/trains/$number/coaches${station == null ? '' : '/$station'}',
          ttl: CacheTtl.schedule,
        ),
        builder: (context, data) {
          final CoachLayout layout = parseCoaches(data);
          if (layout.rake.isEmpty) {
            return const [EmptyState(icon: Icons.train_outlined, title: 'No coach data')];
          }
          return [
            if (layout.platform.isNotEmpty) Text('Platform ${layout.platform}'),
            if (layout.reversal) const Text('The train reverses at this station.'),
            const SizedBox(height: 8),
            RakeView(layout: layout),
          ];
        },
      );
}
