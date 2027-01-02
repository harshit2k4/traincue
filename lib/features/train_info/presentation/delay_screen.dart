import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/config/cache_ttl.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/journey.dart';
import '../data/train_info_parsers.dart';
import 'info_page.dart';

class DelayScreen extends StatelessWidget {
  const DelayScreen({super.key, required this.number});

  final String number;

  @override
  Widget build(BuildContext context) => InfoPage(
        title: 'Delay report',
        number: number,
        query: (path: '/v1/trains/$number/delay', ttl: CacheTtl.fare),
        builder: (context, data) {
          final report = parseDelay(data);
          if (report.stops.isEmpty) {
            return const [EmptyState(icon: Icons.history, title: 'No delay history')];
          }
          return [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Stat('Punctuality', '${report.punctuality}%'),
                    Stat('Average delay', '${report.averageArrival} min'),
                    Stat('Worst at', report.worst.isEmpty ? '-' : report.worst, align: CrossAxisAlignment.end),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  for (final s in report.stops)
                    ListTile(
                      title: Text(s.name),
                      subtitle: Text('${s.code} · departs ${s.departure} min late on average'),
                      trailing: Text(
                        '${s.arrival} min',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: s.arrival > 0 ? AppColors.late(context) : Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ];
        },
      );
}
