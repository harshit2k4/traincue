import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../shared/widgets/page_body.dart';
import '../../../shared/widgets/quota_label.dart';
import 'widgets/api_key_card.dart';
import 'widgets/personalise_card.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
        appBar: AppBar(title: const Text('Settings'), automaticallyImplyLeading: false),
        body: PageBody(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const PersonaliseCard(),
              const SizedBox(height: 16),
              const ApiKeyCard(),
              const SizedBox(height: 16),
              const QuotaLabel(),
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.delete_sweep_outlined),
                  title: const Text('Clear cache'),
                  subtitle: const Text('Fresh data will use new requests'),
                  onTap: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    await ref.read(cacheStoreProvider).clear();
                    messenger.showSnackBar(
                        const SnackBar(content: Text('Cache cleared')));
                  },
                ),
              ),
            ],
          ),
        ),
      );
}
