import '../../../core/cache/cached_fetcher.dart';
import '../../../core/config/cache_ttl.dart';
import '../../../core/network/api_client.dart';
import '../domain/search_repository.dart';
import '../domain/search_result.dart';
import 'search_parsers.dart';

class SearchRepositoryImpl implements SearchRepository {
  SearchRepositoryImpl(this._api, this._fetcher);

  final ApiClient _api;
  final CachedFetcher _fetcher;

  @override
  Future<List<StationResult>> stations(String query) async =>
      parseStations(await _search('stations', query));

  @override
  Future<List<TrainResult>> trains(String query) async =>
      parseTrains(await _search('trains', query));

  Future<Object?> _search(String type, String query) async {
    final q = query.trim().toLowerCase();
    final result = await _fetcher.fetch(
      'search/$type?q=$q',
      ttl: CacheTtl.lookup,
      load: () => _api.get('/v1/lookup/search/$type', {'q': q, 'limit': 20}),
    );
    return result.data;
  }
}
