import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../domain/live_status.dart';

class StopTile extends StatelessWidget {
  const StopTile({super.key, required this.stop, required this.isNext, required this.isLast});

  final Stop stop;
  final bool isNext, isLast;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final muted = scheme.onSurfaceVariant;
    final ring = stop.passed || isNext ? scheme.primary : scheme.outlineVariant;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 44,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(stop.expected, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                if (stop.expected != stop.scheduled)
                  Text(stop.scheduled,
                      style: TextStyle(fontSize: 11, color: muted, decoration: TextDecoration.lineThrough)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            children: [
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: stop.passed ? scheme.primary : scheme.surfaceContainerLow,
                  border: Border.all(color: ring, width: 3),
                  boxShadow: isNext
                      ? [BoxShadow(color: scheme.primary.withValues(alpha: 0.25), spreadRadius: 5)]
                      : null,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(width: 2, color: stop.passed ? scheme.primary : scheme.outlineVariant),
                ),
            ],
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(stop.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                  Text(
                    [stop.code, if (stop.platform.isNotEmpty) 'Platform ${stop.platform}'].join(' · '),
                    style: TextStyle(fontSize: 12, color: muted),
                  ),
                ],
              ),
            ),
          ),
          Text(
            stop.delay > 0 ? '+${stop.delay} min' : 'On time',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: stop.delay > 0 ? AppColors.late(context) : scheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}
