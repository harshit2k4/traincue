import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/page_header.dart';
import '../../../search/domain/search_result.dart';
import '../../../settings/presentation/preferences_controller.dart';

/// The From and To card.
class RoutePicker extends ConsumerWidget {
  const RoutePicker({super.key});

  Future<void> _pick(BuildContext context, WidgetRef ref, bool isFrom) async {
    final station = await context.push<StationResult>('/pick-station');
    if (station == null || !context.mounted) return;
    final prefs = ref.read(preferencesProvider);
    await ref.read(preferencesProvider.notifier).change(isFrom
        ? prefs.copyWith(fromCode: station.code, fromName: station.name)
        : prefs.copyWith(toCode: station.code, toName: station.name));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(preferencesProvider);
    final scheme = Theme.of(context).colorScheme;

    Widget row(String label, String name, bool isFrom) => InkWell(
          onTap: () => _pick(context, ref, isFrom),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 13,
                  height: 13,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isFrom ? null : scheme.primary,
                    border: Border.all(color: scheme.primary, width: 3),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
                      Text(name.isEmpty ? 'Choose station' : name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),
        );

    return Card(
      child: Stack(
        alignment: Alignment.centerRight,
        children: [
          Column(
            children: [
              row('From', prefs.fromName, true),
              const Divider(height: 1, indent: 43, endIndent: 16),
              row('To', prefs.toName, false),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: SquareButton(
              icon: Icons.swap_vert,
              tooltip: 'Swap',
              onTap: () => ref.read(preferencesProvider.notifier).change(prefs.copyWith(
                    fromCode: prefs.toCode,
                    fromName: prefs.toName,
                    toCode: prefs.fromCode,
                    toName: prefs.fromName,
                  )),
            ),
          ),
        ],
      ),
    );
  }
}
