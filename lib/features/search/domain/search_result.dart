sealed class SearchResult {
  const SearchResult(this.code, this.name);

  final String code;
  final String name;
}

class StationResult extends SearchResult {
  const StationResult(super.code, super.name, {this.city});

  final String? city;
}

class TrainResult extends SearchResult {
  const TrainResult(super.code, super.name,
      {this.from, this.to, this.runDays = const []});

  final String? from;
  final String? to;
  final List<String> runDays;
}
