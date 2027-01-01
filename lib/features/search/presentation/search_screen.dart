import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/error/api_exception.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/page_body.dart';
import '../../settings/presentation/preferences_controller.dart';
import '../domain/search_result.dart';
import 'widgets/result_card.dart';

enum SearchType { trains, stations }

/// Searches on submit only, so typing does not spend the quota.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key, this.pickStation = false});

  /// Returns the tapped station to the caller.
  final bool pickStation;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  late var _type = widget.pickStation ? SearchType.stations : SearchType.trains;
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
        appBar: AppBar(
          title: Text(widget.pickStation ? 'Choose station' : 'Stations and trains'),
          automaticallyImplyLeading: widget.pickStation,
        ),
        body: PageBody(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: TextField(
                  controller: _controller,
                  autofocus: widget.pickStation,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _search(),
                  decoration: InputDecoration(
                    hintText: 'Number, code or name',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      tooltip: 'Search',
                      icon: const Icon(Icons.arrow_forward),
                      onPressed: _search,
                    ),
                  ),
                ),
              ),
              if (!widget.pickStation) SegmentedButton<SearchType>(
                segments: const [
                  ButtonSegment(
                      value: SearchType.trains,
                      icon: Icon(Icons.train),
                      label: Text('Trains')),
                  ButtonSegment(
                      value: SearchType.stations,
                      icon: Icon(Icons.location_on),
                      label: Text('Stations')),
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
              const SizedBox(height: 8),
              if (_loading) const LinearProgressIndicator(),
              Expanded(child: _body()),
            ],
          ),
        ),
      );

  Future<void> _open(SearchResult result) async {
    if (result is TrainResult) {
      context.push('/live/${result.code}');
    } else if (result is StationResult) {
      if (widget.pickStation) {
        context.pop(result);
        return;
      }
      final choice = await showModalBottomSheet<String>(
        context: context,
        useRootNavigator: true,
        builder: (sheet) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(title: const Text('View station board'), onTap: () => Navigator.pop(sheet, 'board')),
              ListTile(title: const Text('Use as From'), onTap: () => Navigator.pop(sheet, 'from')),
              ListTile(title: const Text('Use as To'), onTap: () => Navigator.pop(sheet, 'to')),
            ],
          ),
        ),
      );
      if (choice == null || !mounted) return;
      if (choice == 'board') {
        context.push(Uri(path: '/station/${result.code}', queryParameters: {'name': result.name}).toString());
        return;
      }
      final isFrom = choice == 'from';
      final prefs = ref.read(preferencesProvider);
      await ref.read(preferencesProvider.notifier).change(isFrom
          ? prefs.copyWith(fromCode: result.code, fromName: result.name)
          : prefs.copyWith(toCode: result.code, toName: result.name));
      if (mounted) context.go('/');
    }
  }

  Widget _body() {
    if (_error != null) {
      return EmptyState(
          icon: Icons.cloud_off, title: 'Search failed', message: _error);
    }
    final results = _results;
    if (results == null) {
      return const EmptyState(
          icon: Icons.travel_explore,
          title: 'Find a train or station',
          message: 'Type at least 2 characters and press search.');
    }
    if (results.isEmpty) {
      return const EmptyState(icon: Icons.search_off, title: 'No matches');
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: results.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, i) => ResultCard(result: results[i], onTap: () => _open(results[i])),
    );
  }
}
