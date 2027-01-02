import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/cache_ttl.dart';
import '../../../shared/json.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/filter_list_page.dart';
import '../../train_info/presentation/info_page.dart';

class SuburbanScreen extends ConsumerStatefulWidget {
  const SuburbanScreen({super.key});

  @override
  ConsumerState<SuburbanScreen> createState() => _SuburbanScreenState();
}

class _SuburbanScreenState extends ConsumerState<SuburbanScreen> {
  static const _cities = ['Mumbai', 'Kolkata', 'Chennai', 'Hyderabad'];

  /// Nothing loads until a city is chosen.
  String? _city;
  String _text = '';

  @override
  Widget build(BuildContext context) {
    final InfoQuery? query = _city == null
        ? null
        : (path: '/v1/lookup/trains/local?city=$_city', ttl: CacheTtl.lookup);
    final data = query == null ? null : ref.watch(infoProvider(query));
    final text = _text.trim().toLowerCase();
    final trains = asMap(data?.value)
        .entries
        .where((e) => '${e.key} ${e.value}'.toLowerCase().contains(text))
        .toList();

    return FilterListPage(
      title: 'Local trains',
      top: [
        Wrap(
          spacing: 8,
          children: [
            for (final c in _cities)
              ChoiceChip(label: Text(c), selected: _city == c, onSelected: (_) => setState(() => _city = c)),
          ],
        ),
        const SizedBox(height: 12),
        TextFormField(
          initialValue: _text,
          onChanged: (v) => setState(() => _text = v),
          decoration: const InputDecoration(hintText: 'Filter by number or name', prefixIcon: Icon(Icons.search)),
        ),
        const SizedBox(height: 12),
        if (data == null) const EmptyState(icon: Icons.location_city, title: 'Choose a city'),
        if (data != null && data.isLoading) const Center(child: CircularProgressIndicator()),
        if (data != null && data.hasError) ...[
          EmptyState(icon: Icons.cloud_off, title: 'Not available', message: '${data.error}'),
          FilledButton(onPressed: () => ref.invalidate(infoProvider(query!)), child: const Text('Try again')),
        ],
      ],
      count: trains.length,
      itemBuilder: (context, i) => ListTile(
        title: Text('${trains[i].value}'),
        subtitle: Text(trains[i].key),
        onTap: () => context.push(Uri(pathSegments: ['', 'live', trains[i].key]).toString()),
      ),
    );
  }
}
