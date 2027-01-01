import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../shared/widgets/journey.dart';
import '../domain/board_train.dart';

class BoardCard extends StatelessWidget {
  const BoardCard({super.key, required this.train, required this.onTap});

  final BoardTrain train;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final status = switch (train.state) {
      '' || 'scheduled' => '',
      'cancelled' => 'Cancelled',
      _ => train.delay > 0 ? '${train.delay} min late' : 'On time',
    };
    final warn = train.state == 'cancelled' || train.delay > 0;

    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TrainTag(number: train.number, name: train.name),
              const SizedBox(height: 4),
              Text('${train.from} → ${train.to}', style: TextStyle(fontSize: 12, color: muted)),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Stat('Arrives', train.arrival.isEmpty ? '-' : train.arrival),
                  Stat('Departs', train.departure.isEmpty ? '-' : train.departure),
                  Stat('Platform', train.platform.isEmpty ? '-' : train.platform,
                      align: CrossAxisAlignment.end),
                ],
              ),
              if (status.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(status,
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: warn ? AppColors.late(context) : Theme.of(context).colorScheme.primary)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
