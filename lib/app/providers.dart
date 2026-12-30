import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/cache/cache_store.dart';
import '../core/cache/cached_fetcher.dart';
import '../core/network/api_client.dart';
import '../core/quota/quota_tracker.dart';
import '../core/security/api_key_store.dart';
import '../features/search/data/search_repository_impl.dart';
import '../features/search/domain/search_repository.dart';

final cacheStoreProvider = Provider<CacheStore>(
  (ref) => throw UnimplementedError('Overridden in main.dart'),
);
final apiKeyStoreProvider = Provider<ApiKeyStore>((ref) => SecureApiKeyStore());
final quotaProvider = Provider<QuotaTracker>((ref) => QuotaTracker());
final fetcherProvider =
    Provider<CachedFetcher>((ref) => CachedFetcher(ref.watch(cacheStoreProvider)));
final apiClientProvider = Provider<ApiClient>((ref) => ApiClient(
      keys: ref.watch(apiKeyStoreProvider),
      quota: ref.watch(quotaProvider),
    ));
final searchRepositoryProvider = Provider<SearchRepository>((ref) =>
    SearchRepositoryImpl(ref.watch(apiClientProvider), ref.watch(fetcherProvider)));
