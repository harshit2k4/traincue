import 'package:flutter/foundation.dart';

class Quota {
  const Quota({required this.remaining, required this.limit, required this.seenAt});

  final int remaining;
  final int limit;
  final DateTime seenAt;
}

/// Mirrors the server's rate limit headers. Null until the first response.
class QuotaTracker extends ValueNotifier<Quota?> {
  QuotaTracker() : super(null);

  void update({String? remaining, String? limit}) {
    final r = int.tryParse(remaining ?? '');
    final l = int.tryParse(limit ?? '');
    if (r == null || l == null) return;
    value = Quota(remaining: r, limit: l, seenAt: DateTime.now());
  }

  /// Blocks for an hour only, so a billing reset is picked up.
  bool get isExhausted {
    final q = value;
    return q != null &&
        q.remaining <= 0 &&
        DateTime.now().difference(q.seenAt) < const Duration(hours: 1);
  }
}
