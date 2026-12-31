import 'package:flutter/material.dart';

import 'route_line.dart';

/// Departure, duration and arrival above the route line.
class JourneySummary extends StatelessWidget {
  const JourneySummary({
    super.key,
    required this.start,
    required this.startSub,
    required this.middle,
    required this.end,
    required this.endSub,
    required this.progress,
    this.onDark = false,
  });

  final String start, startSub, middle, end, endSub;
  final double progress;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = onDark ? Colors.white : scheme.onSurface;
    final muted = onDark ? Colors.white60 : scheme.onSurfaceVariant;

    Widget side(String big, String small, CrossAxisAlignment align) => Expanded(
          child: Column(
            crossAxisAlignment: align,
            children: [
              Text(big, style: TextStyle(color: text, fontSize: 22, fontWeight: FontWeight.w700)),
              Text(small,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: muted, fontSize: 12)),
            ],
          ),
        );

    return Column(
      children: [
        Row(
          children: [
            side(start, startSub, CrossAxisAlignment.start),
            Text(middle, style: TextStyle(color: text, fontSize: 12, fontWeight: FontWeight.w700)),
            side(end, endSub, CrossAxisAlignment.end),
          ],
        ),
        const SizedBox(height: 8),
        RouteLine(progress: progress),
      ],
    );
  }
}

class TrainTag extends StatelessWidget {
  const TrainTag({super.key, required this.number, required this.name, this.onDark = false});

  final String number, name;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            border: Border.all(color: accent),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(number, style: TextStyle(color: accent, fontSize: 11, fontWeight: FontWeight.w700)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: onDark ? Colors.white : null, fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }
}

/// Dashed tear line with the two ticket notches.
class TicketCut extends StatelessWidget {
  const TicketCut({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget notch(double dx) => Transform.translate(
          offset: Offset(dx, 0),
          child: CircleAvatar(radius: 11, backgroundColor: scheme.surface),
        );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          notch(-11),
          Expanded(
            child: LayoutBuilder(
              builder: (_, box) => Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(
                  (box.maxWidth / 10).floor(),
                  (_) => Container(width: 5, height: 2, color: scheme.outlineVariant),
                ),
              ),
            ),
          ),
          notch(11),
        ],
      ),
    );
  }
}

class Stat extends StatelessWidget {
  const Stat(this.label, this.value, {super.key, this.align = CrossAxisAlignment.start});

  final String label, value;
  final CrossAxisAlignment align;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: align,
        children: [
          Text(label, style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant)),
          Text(value, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        ],
      );
}
