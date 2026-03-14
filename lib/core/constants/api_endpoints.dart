class ApiEndpoints {
  ApiEndpoints._();

  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3001/api/v1',
  );

  // Auth
  static const login = '/auth/login';
  static const verifyTotp = '/auth/admin/verify-totp';
  static const refresh = '/auth/refresh';
  static const logout = '/auth/logout';
  static const forgotPassword = '/auth/forgot-password';
  static const resetPassword = '/auth/reset-password';
  static const me = '/auth/me';

  // Profile
  static const profile = '/me/profile';
  static const profileUpdate = '/me/profile';
  static const password = '/me/password';
  static const userStats = '/me/stats';

  // Courts
  static const courts = '/courts/';
  static String court(String id) => '/courts/$id';

  // Admin Courts
  static const adminCourts = '/admin/courts';
  static String adminCourt(String id) => '/admin/courts/$id';
  static String adminCourtPricing(String courtId) =>
      '/admin/courts/$courtId/pricing';
  static String adminPricingRule(String id) => '/admin/pricing-rules/$id';
  static String adminPricingHistory(String courtId) =>
      '/admin/courts/$courtId/pricing/history';
  static const adminBlockSlots = '/admin/block-slots';
  static String adminCourtBlockSlots(String courtId) =>
      '/admin/courts/$courtId/block-slots';
  static String adminBlockSlot(String id) => '/admin/block-slots/$id';

  // Slots
  static const slotsAvailability = '/slots/availability';
  static const slotsLock = '/slots/lock';

  // Pricing
  static const pricingCalculate = '/pricing/calculate';

  // Bookings
  static const bookings = '/bookings';
  static String booking(String id) => '/bookings/$id';
  static String bookingCancel(String id) => '/bookings/$id/cancel';

  // Admin Bookings
  static const adminBookings = '/admin/bookings';
  static String adminBooking(String id) => '/admin/bookings/$id';
  static String adminBookingNotes(String id) => '/admin/bookings/$id/notes';

  // Payments
  static const myTransactions = '/me/transactions';
  static const adminPayments = '/admin/payments';
  static const adminPaymentsDailySummary = '/admin/payments/daily-summary';
  static String adminPaymentRefund(String paymentId) =>
      '/admin/payments/$paymentId/refund';
  static String paymentStatus(String paymentId) =>
      '/payments/$paymentId/status';

  // Notifications
  static const notifications = '/me/notifications';
  static const notificationsUnreadCount = '/me/notifications/unread-count';
  static String notificationRead(String id) => '/me/notifications/$id/read';
  static const notificationsReadAll = '/me/notifications/read-all';
  static const notificationPreferences = '/me/notifications/preferences';

  // Members (Admin)
  static const adminMembers = '/admin/members';
  static const adminMembersExport = '/admin/members/export';
  static String adminMember(String id) => '/admin/members/$id';
  static String adminMemberApprove(String id) => '/admin/members/$id/approve';
  static String adminMemberSuspend(String id) => '/admin/members/$id/suspend';
  static String adminMemberBlacklist(String id) =>
      '/admin/members/$id/blacklist';
  static String adminMemberRole(String id) => '/admin/members/$id/role';
  static String adminMemberResetPassword(String id) =>
      '/admin/members/$id/reset-password';

  // Reports (Admin)
  static const reportsRevenue = '/admin/reports/revenue';
  static const reportsBookings = '/admin/reports/bookings';
  static const reportsMembers = '/admin/reports/members';
  static const reportsCourts = '/admin/reports/courts';

  // Announcements
  static const announcements = '/announcements';
  static String announcement(String id) => '/announcements/$id';
  static const adminAnnouncements = '/admin/announcements';
  static String adminAnnouncement(String id) => '/admin/announcements/$id';
  static String adminAnnouncementSend(String id) =>
      '/admin/announcements/$id/send';

  // Settings (Admin)
  static const adminSettings = '/admin/settings';
  static String adminSetting(String key) => '/admin/settings/$key';
  static const adminSettingsBulk = '/admin/settings/bulk';

  // Audit Logs (Admin)
  static const adminAuditLogs = '/admin/audit-logs';
  static String adminAuditLog(String id) => '/admin/audit-logs/$id';

  // Admin Dashboard
  static const dashboardKpis = '/admin/dashboard/kpis';
  static const dashboardRevenueChart = '/admin/dashboard/revenue-chart';
  static const dashboardRecentBookings = '/admin/dashboard/recent-bookings';
  static const dashboardAlerts = '/admin/dashboard/alerts';

  // Credits / Wallet
  static const myCredits = '/me/credits';
  static const myCreditTransactions = '/me/credits/transactions';

  // Saved Players
  static const myPlayers = '/me/players';
  static String myPlayer(String id) => '/me/players/$id';
  static const myPlayersLookup = '/me/players/lookup';
  static String bookingPlayers(String bookingId) =>
      '/bookings/$bookingId/players';

  // Coaches
  static const coaches = '/coaches';
  static String coach(String id) => '/coaches/$id';
  static String coachSchedule(String id) => '/coaches/$id/schedule';
  static const coachSessionsPending = '/coach/sessions/pending';
  static String coachSessionAccept(String bookingId) =>
      '/coach/sessions/$bookingId/accept';
  static String coachSessionDecline(String bookingId) =>
      '/coach/sessions/$bookingId/decline';

  // WebSocket
  static const wsBaseUrl = 'ws://10.0.2.2:3001';
  static const wsSlots = '/ws/slots';
}
