class PaginatedResponse<T> {
  final List<T> data;
  final int? pageNumber;
  final int? totalPages;
  final int? totalDataCount;

  const PaginatedResponse({
    required this.data,
    this.pageNumber,
    this.totalPages,
    this.totalDataCount,
  });

  factory PaginatedResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) factory,
  ) => PaginatedResponse(
    data: (json['data'] as List? ?? [])
        .map((item) => factory(item as Map<String, dynamic>))
        .toList(),
    pageNumber: (json['pageNumber'] as num?)?.toInt(),
    totalPages: (json['totalPages'] as num?)?.toInt(),
    totalDataCount: (json['totalDataCount'] as num?)?.toInt(),
  );
}
