import '../error/api_exception.dart';
import 'cache_store.dart';

class Fetched {
  const Fetched(this.data, this.savedAt, {this.staleReason});

  final Object? data;
  final DateTime savedAt;

  /// Set when old data is shown because the request failed.
  final ApiException? staleReason;
}

/// Serves fresh cache first, merges duplicate calls, falls back to old data.
class CachedFetcher {
  CachedFetcher(this._store);

  final CacheStore _store;
  final _inFlight = <String, Future<Fetched>>{};

  Future<Fetched> fetch(
    String key, {
    required Duration ttl,
    required Future<Object?> Function() load,
    bool forceRefresh = false,
  }) {
    return _inFlight[key] ??= _fetch(key, ttl, load, forceRefresh)
        .whenComplete(() {
      _inFlight.remove(key);
    });
  }

  Future<Fetched> _fetch(String key, Duration ttl,
      Future<Object?> Function() load, bool forceRefresh) async {
    final cached = await _store.read(key);
    if (!forceRefresh &&
        cached != null &&
        DateTime.now().difference(cached.savedAt) < ttl) {
      return Fetched(cached.data, cached.savedAt);
    }
    try {
      final data = await load();
      await _store.write(key, data);
      return Fetched(data, DateTime.now());
    } on ApiException catch (e) {
      if (cached == null || !e.allowsStale) rethrow;
      return Fetched(cached.data, cached.savedAt, staleReason: e);
    }
  }
}
