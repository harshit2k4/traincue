import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/format.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/page_body.dart';
import '../../../shared/widgets/page_header.dart';
import '../domain/board_train.dart';
import 'board_card.dart';
import 'station_providers.dart';

class StationScreen extends ConsumerStatefulWidget {
  const StationScreen({super.key, required this.code, required this.name});

  final String code, name;

  @override
  ConsumerState<StationScreen> createState() => _StationScreenState();
}

class _StationScreenState extends ConsumerState<StationScreen> {
  bool _live = true;
  int _hours = 4;
  bool _todayOnly = true;
  String _filter = '';

  BoardQuery get _query => (code: widget.code, hours: _live ? _hours : 0);

  Future<void> _refresh() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(boardRefreshProvider)(_query);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Could not refresh: $e')));
    }
  }

  List<BoardTrain> _visible(List<BoardTrain> all) {
    if (_live) return all;
    final text = _filter.trim().toLowerCase();
    final today = DateTime.now();
    return all
        .where((t) => !_todayOnly || t.runsOn(today))
        .where((t) => text.isEmpty || '${t.number} ${t.name}'.toLowerCase().contains(text))
        .toList()
      ..sort((a, b) => _time(a).compareTo(_time(b)));
  }

  String _time(BoardTrain t) => t.departure.isEmpty ? t.arrival : t.departure;

  @override
  Widget build(BuildContext context) {
    final board = ref.watch(boardProvider(_query));
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final data = board.value;
    final trains = data == null ? const <BoardTrain>[] : _visible(data.trains);

    final top = [
      PageHeader(
        title: 'Station',
        action: SquareButton(icon: Icons.refresh, tooltip: 'Refresh', onTap: _refresh),
      ),
      Text(widget.code, style: TextStyle(fontSize: 12, color: muted)),
      Text(widget.name, style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w800)),
      if (data != null)
        Text('${data.warning == null ? '' : '${data.warning} '}${ago(data.savedAt)}',
            style: TextStyle(fontSize: 12, color: muted)),
      const SizedBox(height: 14),
      SegmentedButton<bool>(
        segments: const [
          ButtonSegment(value: true, label: Text('Live board')),
          ButtonSegment(value: false, label: Text('Timetable')),
        ],
        selected: {_live},
        onSelectionChanged: (s) => setState(() => _live = s.first),
      ),
      const SizedBox(height: 12),
      if (_live)
        Wrap(
          spacing: 8,
          children: [
            for (final h in const [2, 4, 6, 8])
              ChoiceChip(
                label: Text('$h hours'),
                selected: _hours == h,
                onSelected: (_) => setState(() => _hours = h),
              ),
          ],
        )
      else ...[
        TextFormField(
          initialValue: _filter,
          onChanged: (v) => setState(() => _filter = v),
          decoration: const InputDecoration(hintText: 'Filter by number or name', prefixIcon: Icon(Icons.search)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Running today only'),
          value: _todayOnly,
          onChanged: (v) => setState(() => _todayOnly = v),
        ),
      ],
      const SizedBox(height: 12),
      ...board.when(
        skipLoadingOnReload: true,
        loading: () => const [Center(child: CircularProgressIndicator())],
        error: (e, _) => [
          EmptyState(icon: Icons.cloud_off, title: 'Could not load station', message: '$e'),
          FilledButton(onPressed: _refresh, child: const Text('Try again')),
        ],
        data: (_) => [
          if (trains.isEmpty) const EmptyState(icon: Icons.train_outlined, title: 'No trains to show'),
        ],
      ),
    ];

    return Scaffold(
      body: PageBody(
        child: RefreshIndicator(
          onRefresh: _refresh,
          // Built lazily: a busy station has hundreds of trains.
          child: ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: top.length + trains.length,
            itemBuilder: (context, i) {
              if (i < top.length) return top[i];
              final train = trains[i - top.length];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: BoardCard(train: train, onTap: () => context.push('/live/${train.number}')),
              );
            },
          ),
        ),
      ),
    );
  }
}
