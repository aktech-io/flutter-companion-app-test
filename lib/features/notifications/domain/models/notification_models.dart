class NotificationResponse {
  final String id;
  final String type;
  final String title;
  final String body;
  final bool read;
  final String? readAt;
  final String createdAt;

  const NotificationResponse({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.read,
    this.readAt,
    required this.createdAt,
  });

  bool get isRead => read || readAt != null;

  factory NotificationResponse.fromJson(Map<String, dynamic> json) {
    return NotificationResponse(
      id: json['id'] as String,
      type: json['type'] as String? ?? '',
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      read: json['read'] as bool? ?? false,
      readAt: json['read_at'] as String?,
      createdAt: json['created_at'] as String,
    );
  }

  NotificationResponse copyWith({
    String? id,
    String? type,
    String? title,
    String? body,
    bool? read,
    String? readAt,
    String? createdAt,
  }) {
    return NotificationResponse(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      body: body ?? this.body,
      read: read ?? this.read,
      readAt: readAt ?? this.readAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class NotificationPreferences {
  final bool pushEnabled;
  final bool smsEnabled;
  final bool emailEnabled;
  final bool bookingConfirm;
  final bool reminder24hr;
  final bool reminder1hr;
  final bool reminder15min;
  final bool cancellationAlert;
  final bool paymentReceipt;
  final bool refundAlert;
  final bool clubAnnouncements;
  final bool courtStatusAlerts;

  const NotificationPreferences({
    this.pushEnabled = true,
    this.smsEnabled = true,
    this.emailEnabled = true,
    this.bookingConfirm = true,
    this.reminder24hr = true,
    this.reminder1hr = true,
    this.reminder15min = false,
    this.cancellationAlert = true,
    this.paymentReceipt = true,
    this.refundAlert = true,
    this.clubAnnouncements = true,
    this.courtStatusAlerts = true,
  });

  factory NotificationPreferences.fromJson(Map<String, dynamic> json) {
    return NotificationPreferences(
      pushEnabled: json['push_enabled'] as bool? ?? true,
      smsEnabled: json['sms_enabled'] as bool? ?? true,
      emailEnabled: json['email_enabled'] as bool? ?? true,
      bookingConfirm: json['booking_confirm'] as bool? ?? true,
      reminder24hr: json['reminder_24hr'] as bool? ?? true,
      reminder1hr: json['reminder_1hr'] as bool? ?? true,
      reminder15min: json['reminder_15min'] as bool? ?? false,
      cancellationAlert: json['cancellation_alert'] as bool? ?? true,
      paymentReceipt: json['payment_receipt'] as bool? ?? true,
      refundAlert: json['refund_alert'] as bool? ?? true,
      clubAnnouncements: json['club_announcements'] as bool? ?? true,
      courtStatusAlerts: json['court_status_alerts'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'push_enabled': pushEnabled,
        'sms_enabled': smsEnabled,
        'email_enabled': emailEnabled,
        'booking_confirm': bookingConfirm,
        'reminder_24hr': reminder24hr,
        'reminder_1hr': reminder1hr,
        'reminder_15min': reminder15min,
        'cancellation_alert': cancellationAlert,
        'payment_receipt': paymentReceipt,
        'refund_alert': refundAlert,
        'club_announcements': clubAnnouncements,
        'court_status_alerts': courtStatusAlerts,
      };

  NotificationPreferences copyWith({
    bool? pushEnabled,
    bool? smsEnabled,
    bool? emailEnabled,
    bool? bookingConfirm,
    bool? reminder24hr,
    bool? reminder1hr,
    bool? reminder15min,
    bool? cancellationAlert,
    bool? paymentReceipt,
    bool? refundAlert,
    bool? clubAnnouncements,
    bool? courtStatusAlerts,
  }) {
    return NotificationPreferences(
      pushEnabled: pushEnabled ?? this.pushEnabled,
      smsEnabled: smsEnabled ?? this.smsEnabled,
      emailEnabled: emailEnabled ?? this.emailEnabled,
      bookingConfirm: bookingConfirm ?? this.bookingConfirm,
      reminder24hr: reminder24hr ?? this.reminder24hr,
      reminder1hr: reminder1hr ?? this.reminder1hr,
      reminder15min: reminder15min ?? this.reminder15min,
      cancellationAlert: cancellationAlert ?? this.cancellationAlert,
      paymentReceipt: paymentReceipt ?? this.paymentReceipt,
      refundAlert: refundAlert ?? this.refundAlert,
      clubAnnouncements: clubAnnouncements ?? this.clubAnnouncements,
      courtStatusAlerts: courtStatusAlerts ?? this.courtStatusAlerts,
    );
  }
}
