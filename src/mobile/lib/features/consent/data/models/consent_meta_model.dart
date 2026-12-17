import 'package:flutter/foundation.dart';

/// Metadata for consent paginated list responses.
@immutable
class ConsentMeta {
  const ConsentMeta({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  factory ConsentMeta.fromJson(Map<String, dynamic> json) {
    return ConsentMeta(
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

/// Generic container for paginated consent responses.
@immutable
class ConsentPaginatedList<T> {
  const ConsentPaginatedList({
    required this.items,
    required this.meta,
  });

  final List<T> items;
  final ConsentMeta meta;
}
