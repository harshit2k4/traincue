import 'package:flutter_test/flutter_test.dart';
import 'package:traincue/core/cache/cache_store.dart';
import 'package:traincue/core/cache/cached_fetcher.dart';
import 'package:traincue/core/error/api_exception.dart';

class MemoryStore implements CacheStore {
  final map = <String, CacheEntry>{};

  @override
  Future<CacheEntry?> read(String key) async => map[key];

  @override
  Future<void> write(String key, Object? data) async =>
      map[key] = CacheEntry(data, DateTime.now());

  @override
  Future<void> clear() async => map.clear();
}

void main() {
  const ttl = Duration(minutes: 3);
  late MemoryStore store;
  late CachedFetcher fetcher;

  setUp(() {
    store = MemoryStore();
    fetcher = CachedFetcher(store);
  });

  test('duplicate and repeat calls load once', () async {
    var calls = 0;
    Future<Object?> load() async => ++calls;

    await Future.wait([
      fetcher.fetch('a', ttl: ttl, load: load),
      fetcher.fetch('a', ttl: ttl, load: load),
    ]);
    await fetcher.fetch('a', ttl: ttl, load: load);

    expect(calls, 1);
  });

  test('returns old data on a network failure', () async {
    store.map['a'] = CacheEntry('old', DateTime(2020));

    final result = await fetcher.fetch('a',
        ttl: ttl,
        load: () async => throw const ApiException(ApiErrorKind.network, 'x'));

    expect(result.data, 'old');
    expect(result.staleReason?.kind, ApiErrorKind.network);
  });

  test('does not hide an auth failure behind old data', () async {
    store.map['a'] = CacheEntry('old', DateTime(2020));

    expect(
      fetcher.fetch('a',
          ttl: ttl,
          load: () async => throw const ApiException(ApiErrorKind.auth, 'x')),
      throwsA(isA<ApiException>()),
    );
  });
}
