import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/error/api_exception.dart';
import '../domain/search_result.dart';

enum SearchType { trains, stations }

/// Searches on submit only, so typing does not spend the quota.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  var _type = SearchType.trains;
  List<SearchResult>? _results;
  String? _error;
  bool _loading = false;
  int _requestId = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final query = _controller.text.trim();
    if (query.length < 2) return;
    final id = ++_requestId;
    setState(() {
      _loading = true;
      _error = null;
    });
    List<SearchResult>? results;
    String? error;
    try {
      final repo = ref.read(searchRepositoryProvider);
      results = _type == SearchType.trains
          ? await repo.trains(query)
          : await repo.stations(query);
    } on ApiException catch (e) {
      error = e.message;
    } catch (_) {
      error = 'Something went wrong.';
    }
    // Ignore replies to an older search.
    if (!mounted || id != _requestId) return;
    setState(() {
      _results = results;
      _error = error;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Search')),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _controller,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _search(),
                decoration: InputDecoration(
                  labelText: 'Number, code or name',
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.search),
                    onPressed: _search,
                  ),
                ),
              ),
            ),
            SegmentedButton<SearchType>(
              segments: const [
                ButtonSegment(value: SearchType.trains, label: Text('Trains')),
                ButtonSegment(value: SearchType.stations, label: Text('Stations')),
              ],
              selected: {_type},
              onSelectionChanged: (s) {
                setState(() {
                  _type = s.first;
                  _results = null;
                  _error = null;
                  _loading = false;
                  _requestId++;
                });
              },
            ),
            if (_loading) const LinearProgressIndicator(),
            Expanded(child: _body()),
          ],
        ),
      );

  Widget _body() {
    if (_error != null) return Center(child: Text(_error!));
    final results = _results;
    if (results == null) return const SizedBox.shrink();
    if (results.isEmpty) return const Center(child: Text('No matches'));
    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (_, i) {
        final r = results[i];
        return ListTile(
          title: Text('${r.code}  ${r.name}'),
          subtitle: switch (r) {
            StationResult(:final city) => city == null ? null : Text(city),
            TrainResult(:final from, :final to) =>
              Text('${from ?? '?'} → ${to ?? '?'}'),
          },
        );
      },
    );
  }
}
