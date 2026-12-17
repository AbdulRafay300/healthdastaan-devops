import 'package:flutter/foundation.dart';

/// Pagination metadata returned in backend PHR envelope responses.
@immutable
class PhrMeta {
  const PhrMeta({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  factory PhrMeta.fromJson(Map<String, dynamic> json) {
    return PhrMeta(
      page: (json['page'] as num?)?.toInt() ?? 1,
      limit: (json['limit'] as num?)?.toInt() ?? 20,
      total: (json['total'] as num?)?.toInt() ?? 0,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 1,
    );
  }

  final int page;
  final int limit;
  final int total;
  final int totalPages;

  bool get hasNextPage => page < totalPages;

  Map<String, dynamic> toJson() => {
        'page': page,
        'limit': limit,
        'total': total,
        'totalPages': totalPages,
      };
}

/// Generic container for paginated PHR lists with metadata envelope.
@immutable
class PhrPaginatedList<T> {
  const PhrPaginatedList({
    required this.items,
    required this.meta,
  });

  final List<T> items;
  final PhrMeta meta;
}
