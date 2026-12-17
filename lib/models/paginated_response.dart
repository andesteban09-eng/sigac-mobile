class PaginatedResponse<T> {
  final List<T> data;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;

  const PaginatedResponse({
    required this.data,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
  });

  factory PaginatedResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final meta = json['meta'] as Map<String, dynamic>;

    return PaginatedResponse<T>(
      data: List<T>.unmodifiable(
        (json['data'] as List).map(
          (item) => fromJson(item as Map<String, dynamic>),
        ),
      ),
      currentPage: int.parse(meta['current_page'].toString()),
      lastPage: int.parse(meta['last_page'].toString()),
      perPage: int.parse(meta['per_page'].toString()),
      total: int.parse(meta['total'].toString()),
    );
  }

  bool get hasNextPage => currentPage < lastPage;

  bool get hasPreviousPage => currentPage > 1;

  bool get isEmpty => data.isEmpty;
}
