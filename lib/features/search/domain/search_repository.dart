import 'search_result.dart';

abstract interface class SearchRepository {
  Future<List<StationResult>> stations(String query);
  Future<List<TrainResult>> trains(String query);
}
