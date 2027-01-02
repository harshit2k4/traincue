import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../shared/format.dart';
import '../../../shared/widgets/journey.dart';
import '../domain/trip.dart';

class TripCard extends StatelessWidget {
  const TripCard({super.key, required this.trip, required this.highlighted, required this.onTap, required this.onFare});

  final VoidCallback onFare;

  final Trip trip;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final chips = [
      if (trip.type.isNotEmpty) trip.type,
      '${trip.halts} halts',
      if (trip.distance > 0) '${trip.distance} km',
    ];
    return Card(
      color: highlighted ? AppColors.feature(context) : null,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TrainTag(number: trip.number, name: trip.name, onDark: highlighted),
              const SizedBox(height: 14),
              JourneySummary(
                start: trip.departure,
                startSub: trip.fromCode,
                middle: duration(trip.minutes),
                end: trip.arrival,
                endSub: trip.toCode,
                progress: 0.5,
                onDark: highlighted,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final chip in chips)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.13),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(chip,
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: highlighted ? Colors.white : null)),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: onFare,
                  icon: const Icon(Icons.event_seat_outlined, size: 18),
                  label: const Text('Seats and fare'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
