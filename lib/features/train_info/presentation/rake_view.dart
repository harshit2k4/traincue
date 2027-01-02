import 'package:flutter/material.dart';

import '../domain/train_info.dart';

/// Coaches in order from position 1. Tap one to see its berths.
class RakeView extends StatefulWidget {
  const RakeView({super.key, required this.layout});

  final CoachLayout layout;

  @override
  State<RakeView> createState() => _RakeViewState();
}

class _RakeViewState extends State<RakeView> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final rake = widget.layout.rake;
    final coach = rake[_selected.clamp(0, rake.length - 1)];
    final cabins = widget.layout.cabins[coach.classCode] ?? const [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 0; i < rake.length; i++)
              ChoiceChip(
                label: Text('${i + 1}. ${rake[i].code}'),
                selected: i == _selected,
                onSelected: (_) => setState(() => _selected = i),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text(coach.className, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        if (coach.berths > 0) Text('${coach.berths} berths'),
        const SizedBox(height: 8),
        for (final cabin in cabins)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final berth in cabin)
                      Container(
                        width: 52,
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          children: [
                            Text(berth.number, style: const TextStyle(fontWeight: FontWeight.w700)),
                            Text(berth.type, style: const TextStyle(fontSize: 11)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
