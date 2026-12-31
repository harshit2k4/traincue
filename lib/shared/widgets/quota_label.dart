import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/quota/quota_tracker.dart';

class QuotaLabel extends ConsumerWidget {
  const QuotaLabel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ValueListenableBuilder<Quota?>(
        valueListenable: ref.watch(quotaProvider),
        builder: (context, quota, _) {
          final fraction = quota == null || quota.limit <= 0
              ? 0.0
              : (quota.remaining / quota.limit).clamp(0.0, 1.0);
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('API requests', style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: fraction,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  const SizedBox(height: 8),
                  Text(quota == null
                      ? 'Shown after your first request'
                      : '${quota.remaining} of ${quota.limit} left'),
                ],
              ),
            ),
          );
        },
      );
}
