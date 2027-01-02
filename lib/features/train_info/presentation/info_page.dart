import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/page_body.dart';
import '../../../shared/widgets/page_header.dart';

typedef InfoQuery = ({String path, Duration ttl});

final infoProvider =
    FutureProvider.autoDispose.family<Object?, InfoQuery>((ref, q) async {
  final result = await ref.read(fetcherProvider).fetch(
        'info:${q.path}',
        ttl: q.ttl,
        load: () => ref.read(apiClientProvider).get(q.path),
      );
  return result.data;
});

/// Header, loading and error handling shared by the train detail screens.
class InfoPage extends ConsumerWidget {
  const InfoPage({super.key, required this.title, required this.number, required this.query, required this.builder});

  final String title, number;
  final InfoQuery query;
  final List<Widget> Function(BuildContext, Object?) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(infoProvider(query));
    return Scaffold(
      body: PageBody(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            PageHeader(title: title),
            Text(number, style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w800)),
            const SizedBox(height: 14),
            ...data.when(
              loading: () => const [Center(child: CircularProgressIndicator())],
              error: (e, _) => [
                EmptyState(icon: Icons.cloud_off, title: 'Not available', message: '$e'),
                FilledButton(
                  onPressed: () => ref.invalidate(infoProvider(query)),
                  child: const Text('Try again'),
                ),
              ],
              data: (value) => builder(context, value),
            ),
          ],
        ),
      ),
    );
  }
}
