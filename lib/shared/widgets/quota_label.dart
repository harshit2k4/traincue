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
        builder: (_, quota, _) => Text(quota == null
            ? 'Quota shows after the first request'
            : '${quota.remaining} of ${quota.limit} requests left'),
      );
}
