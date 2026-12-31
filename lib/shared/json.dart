/// Tolerant readers: a missing or odd field never crashes a screen.
Map<String, dynamic> asMap(Object? v) =>
    v is Map ? v.map((k, val) => MapEntry(k.toString(), val)) : const {};

List<Map<String, dynamic>> asMaps(Object? v) =>
    v is List ? v.whereType<Map>().map(asMap).toList() : const [];

String asText(Object? v) => v?.toString().trim() ?? '';

num? asNum(Object? v) => v is num ? v : num.tryParse(asText(v));
