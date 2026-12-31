import 'package:flutter/material.dart';

import '../../domain/search_result.dart';

class ResultCard extends StatelessWidget {
  const ResultCard({super.key, required this.result, required this.onTap});

  final VoidCallback onTap;

  final SearchResult result;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (icon, detail) = switch (result) {
      StationResult(:final city) => (Icons.location_on, city),
      TrainResult(:final from, :final to, :final runDays) => (
          Icons.train,
          [
            '${from ?? '?'} → ${to ?? '?'}',
            if (runDays.length == 7) 'Daily' else if (runDays.isNotEmpty) runDays.join(' '),
          ].join('  •  '),
        ),
    };
    return Card(
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.primaryContainer,
          child: Icon(icon, color: theme.colorScheme.onPrimaryContainer),
        ),
        title: Text(result.name, style: theme.textTheme.titleMedium),
        subtitle: detail == null ? null : Text(detail),
        trailing: Text(result.code, style: theme.textTheme.labelLarge),
      ),
    );
  }
}
