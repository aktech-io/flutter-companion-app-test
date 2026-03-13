/// KPI court summary from the dashboard endpoint.
class DashboardCourt {
  final String id;
  final String name;
  final String displayName;
  final String status;
  final int bookingsToday;
  final double occupancyPercent;

  const DashboardCourt({
    required this.id,
    required this.name,
    required this.displayName,
    required this.status,
    required this.bookingsToday,
    required this.occupancyPercent,
  });

  factory DashboardCourt.fromJson(Map<String, dynamic> json) {
    return DashboardCourt(
      id: json['id'] as String,
      name: json['name'] as String,
      displayName: json['display_name'] as String,
      status: json['status'] as String,
      bookingsToday: json['bookings_today'] as int,
      occupancyPercent: (json['occupancy_percent'] as num).toDouble(),
    );
  }
}

/// Member counts nested inside KPIs.
class MemberStats {
  final int total;
  final int active;
  final int pending;
  final int newThisWeek;

  const MemberStats({
    required this.total,
    required this.active,
    required this.pending,
    required this.newThisWeek,
  });

  factory MemberStats.fromJson(Map<String, dynamic> json) {
    return MemberStats(
      total: json['total'] as int,
      active: json['active'] as int,
      pending: json['pending'] as int,
      newThisWeek: json['new_this_week'] as int,
    );
  }
}

/// Top-level KPI response.
class DashboardKpis {
  final int todayBookings;
  final String todayRevenue;
  final double occupancyPercent;
  final MemberStats members;
  final List<DashboardCourt> courts;

  const DashboardKpis({
    required this.todayBookings,
    required this.todayRevenue,
    required this.occupancyPercent,
    required this.members,
    required this.courts,
  });

  factory DashboardKpis.fromJson(Map<String, dynamic> json) {
    return DashboardKpis(
      todayBookings: json['today_bookings'] as int,
      todayRevenue: json['today_revenue'] as String,
      occupancyPercent: (json['occupancy_percent'] as num).toDouble(),
      members:
          MemberStats.fromJson(json['members'] as Map<String, dynamic>),
      courts: (json['courts'] as List<dynamic>)
          .map((e) => DashboardCourt.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

/// Revenue chart data.
class RevenueChart {
  final List<String> labels;
  final List<String> values;
  final String period;

  const RevenueChart({
    required this.labels,
    required this.values,
    required this.period,
  });

  factory RevenueChart.fromJson(Map<String, dynamic> json) {
    return RevenueChart(
      labels:
          (json['labels'] as List<dynamic>).map((e) => e as String).toList(),
      values:
          (json['values'] as List<dynamic>).map((e) => e as String).toList(),
      period: json['period'] as String,
    );
  }
}

/// A recent booking from the dashboard endpoint.
class RecentBooking {
  final String id;
  final String bookingRef;
  final String userName;
  final String courtName;
  final String date;
  final String startTime;
  final String status;
  final String amount;
  final String createdAt;

  const RecentBooking({
    required this.id,
    required this.bookingRef,
    required this.userName,
    required this.courtName,
    required this.date,
    required this.startTime,
    required this.status,
    required this.amount,
    required this.createdAt,
  });

  factory RecentBooking.fromJson(Map<String, dynamic> json) {
    return RecentBooking(
      id: json['id'] as String,
      bookingRef: json['booking_ref'] as String,
      userName: json['user_name'] as String,
      courtName: json['court_name'] as String,
      date: json['date'] as String,
      startTime: json['start_time'] as String,
      status: json['status'] as String,
      amount: json['amount'] as String,
      createdAt: json['created_at'] as String,
    );
  }
}

/// Dashboard alerts response.
class DashboardAlerts {
  final List<DashboardAlert> alerts;

  const DashboardAlerts({required this.alerts});

  factory DashboardAlerts.fromJson(Map<String, dynamic> json) {
    return DashboardAlerts(
      alerts: (json['alerts'] as List<dynamic>)
          .map((e) => DashboardAlert.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

/// A single alert.
class DashboardAlert {
  final String type;
  final String message;
  final String? severity;

  const DashboardAlert({
    required this.type,
    required this.message,
    this.severity,
  });

  factory DashboardAlert.fromJson(Map<String, dynamic> json) {
    return DashboardAlert(
      type: json['type'] as String,
      message: json['message'] as String,
      severity: json['severity'] as String?,
    );
  }
}
