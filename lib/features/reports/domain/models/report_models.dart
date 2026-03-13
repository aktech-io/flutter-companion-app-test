class RevenueReportRow {
  final String date;
  final int bookingCount;
  final String revenue;

  const RevenueReportRow({
    required this.date,
    required this.bookingCount,
    required this.revenue,
  });

  factory RevenueReportRow.fromJson(Map<String, dynamic> json) {
    return RevenueReportRow(
      date: json['date'] as String? ?? '',
      bookingCount: (json['booking_count'] as num?)?.toInt() ?? 0,
      revenue: json['revenue']?.toString() ?? '0.00',
    );
  }

  double get revenueAsDouble => double.tryParse(revenue) ?? 0.0;
}

class RevenueSummary {
  final String totalRevenue;
  final int totalBookings;

  const RevenueSummary({
    required this.totalRevenue,
    required this.totalBookings,
  });

  factory RevenueSummary.fromJson(Map<String, dynamic> json) {
    return RevenueSummary(
      totalRevenue: json['total_revenue']?.toString() ?? '0.00',
      totalBookings: (json['total_bookings'] as num?)?.toInt() ?? 0,
    );
  }

  double get totalRevenueAsDouble =>
      double.tryParse(totalRevenue) ?? 0.0;
}

class RevenueReportResponse {
  final List<RevenueReportRow> rows;
  final RevenueSummary? summary;

  const RevenueReportResponse({
    required this.rows,
    this.summary,
  });

  factory RevenueReportResponse.fromJson(Map<String, dynamic> json) {
    return RevenueReportResponse(
      rows: (json['rows'] as List? ?? [])
          .map((e) => RevenueReportRow.fromJson(e as Map<String, dynamic>))
          .toList(),
      summary: json['summary'] != null
          ? RevenueSummary.fromJson(json['summary'] as Map<String, dynamic>)
          : null,
    );
  }

  double get totalRevenue =>
      summary?.totalRevenueAsDouble ??
      rows.fold(0.0, (sum, r) => sum + r.revenueAsDouble);

  int get totalBookings =>
      summary?.totalBookings ??
      rows.fold(0, (sum, r) => sum + r.bookingCount);
}

class BookingStatsRow {
  final String status;
  final String courtName;
  final int count;

  const BookingStatsRow({
    required this.status,
    required this.courtName,
    required this.count,
  });

  factory BookingStatsRow.fromJson(Map<String, dynamic> json) {
    return BookingStatsRow(
      status: json['status'] as String? ?? '',
      courtName: json['court_name'] as String? ?? '',
      count: (json['count'] as num?)?.toInt() ?? 0,
    );
  }
}

class BookingStatsResponse {
  final List<BookingStatsRow> rows;
  final Map<String, dynamic>? summary;

  const BookingStatsResponse({
    required this.rows,
    this.summary,
  });

  factory BookingStatsResponse.fromJson(Map<String, dynamic> json) {
    return BookingStatsResponse(
      rows: (json['rows'] as List? ?? [])
          .map((e) => BookingStatsRow.fromJson(e as Map<String, dynamic>))
          .toList(),
      summary: json['summary'] as Map<String, dynamic>?,
    );
  }

  int get totalCount => rows.fold(0, (sum, r) => sum + r.count);

  /// Aggregate counts by status.
  Map<String, int> get countByStatus {
    final map = <String, int>{};
    for (final row in rows) {
      map[row.status] = (map[row.status] ?? 0) + row.count;
    }
    return map;
  }

  /// Aggregate counts by court.
  Map<String, int> get countByCourt {
    final map = <String, int>{};
    for (final row in rows) {
      map[row.courtName] = (map[row.courtName] ?? 0) + row.count;
    }
    return map;
  }
}

class MemberGrowthRow {
  final String date;
  final int newMembers;

  const MemberGrowthRow({
    required this.date,
    required this.newMembers,
  });

  factory MemberGrowthRow.fromJson(Map<String, dynamic> json) {
    return MemberGrowthRow(
      date: json['date'] as String? ?? '',
      newMembers: (json['new_members'] as num?)?.toInt() ?? 0,
    );
  }
}

class MemberGrowthResponse {
  final List<MemberGrowthRow> rows;
  final Map<String, dynamic>? summary;

  const MemberGrowthResponse({
    required this.rows,
    this.summary,
  });

  factory MemberGrowthResponse.fromJson(Map<String, dynamic> json) {
    return MemberGrowthResponse(
      rows: (json['rows'] as List? ?? [])
          .map((e) => MemberGrowthRow.fromJson(e as Map<String, dynamic>))
          .toList(),
      summary: json['summary'] as Map<String, dynamic>?,
    );
  }

  int get totalNewMembers =>
      rows.fold(0, (sum, r) => sum + r.newMembers);
}

class CourtUtilizationRow {
  final String courtId;
  final String courtName;
  final int totalBookings;
  final String totalRevenue;
  final double avgOccupancy;

  const CourtUtilizationRow({
    required this.courtId,
    required this.courtName,
    required this.totalBookings,
    required this.totalRevenue,
    required this.avgOccupancy,
  });

  factory CourtUtilizationRow.fromJson(Map<String, dynamic> json) {
    return CourtUtilizationRow(
      courtId: json['court_id'] as String? ?? '',
      courtName: json['court_name'] as String? ?? '',
      totalBookings: (json['total_bookings'] as num?)?.toInt() ?? 0,
      totalRevenue: json['total_revenue']?.toString() ?? '0.00',
      avgOccupancy: (json['avg_occupancy'] as num?)?.toDouble() ?? 0.0,
    );
  }

  double get totalRevenueAsDouble =>
      double.tryParse(totalRevenue) ?? 0.0;
}

class CourtUtilizationResponse {
  final List<CourtUtilizationRow> rows;

  const CourtUtilizationResponse({
    required this.rows,
  });

  factory CourtUtilizationResponse.fromJson(Map<String, dynamic> json) {
    return CourtUtilizationResponse(
      rows: (json['rows'] as List? ?? [])
          .map((e) =>
              CourtUtilizationRow.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  double get avgOccupancy {
    if (rows.isEmpty) return 0;
    return rows.fold(0.0, (sum, r) => sum + r.avgOccupancy) /
        rows.length;
  }

  double get totalRevenue =>
      rows.fold(0.0, (sum, r) => sum + r.totalRevenueAsDouble);
}
