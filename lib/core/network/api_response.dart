class ApiSuccess<T> {
  final T data;
  final PaginationMeta? meta;

  const ApiSuccess({required this.data, this.meta});

  factory ApiSuccess.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic) fromData,
  ) {
    return ApiSuccess(
      data: fromData(json['data']),
      meta: json['meta'] != null
          ? PaginationMeta.fromJson(json['meta'] as Map<String, dynamic>)
          : null,
    );
  }
}

class PaginationMeta {
  final int total;
  final int page;
  final int limit;
  final int totalPages;
  final bool hasNext;
  final bool hasPrev;

  const PaginationMeta({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
    required this.hasNext,
    required this.hasPrev,
  });

  factory PaginationMeta.fromJson(Map<String, dynamic> json) {
    final total = json['total'] as int;
    final page = json['page'] as int;
    final limit = json['limit'] as int;
    final totalPages = (json['total_pages'] as int?) ??
        (limit > 0 ? (total + limit - 1) ~/ limit : 1);
    return PaginationMeta(
      total: total,
      page: page,
      limit: limit,
      totalPages: totalPages,
      hasNext: json['has_next'] as bool? ?? page < totalPages,
      hasPrev: json['has_prev'] as bool? ?? page > 1,
    );
  }
}

class ApiRequestException implements Exception {
  final String code;
  final String message;
  final int status;
  final dynamic details;

  const ApiRequestException({
    required this.code,
    required this.message,
    required this.status,
    this.details,
  });

  @override
  String toString() => 'ApiRequestException($code): $message';

  String get userMessage {
    switch (code) {
      case 'INVALID_CREDENTIALS':
        return 'Invalid email or password';
      case 'ACCOUNT_SUSPENDED':
        return 'Your account has been suspended';
      case 'ACCOUNT_PENDING':
        return 'Your account is pending approval';
      case 'RATE_LIMIT_EXCEEDED':
        return 'Too many attempts. Please try again later.';
      case 'TOTP_INVALID':
        return 'Invalid verification code';
      default:
        return message;
    }
  }
}
