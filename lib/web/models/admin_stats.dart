/// Aggregated platform statistics calculated from live Firestore records.
/// No values are hardcoded here; every field is supplied by AdminProvider.
class AdminStats {
  final int totalUsers;
  final int activeUsers;
  final int blockedUsers;
  final int students;
  final int organizers;
  final int admins;
  final int totalEvents;
  final int pendingEvents;
  final int approvedEvents;
  final int rejectedEvents;
  final int otherEvents;
  final int totalRegistrations;
  final int totalAttendance;
  final int presentAttendance;
  final Map<String, int> eventsByCategory;

  const AdminStats({
    required this.totalUsers,
    required this.activeUsers,
    required this.blockedUsers,
    required this.students,
    required this.organizers,
    required this.admins,
    required this.totalEvents,
    required this.pendingEvents,
    required this.approvedEvents,
    required this.rejectedEvents,
    required this.otherEvents,
    required this.totalRegistrations,
    required this.totalAttendance,
    required this.presentAttendance,
    required this.eventsByCategory,
  });

  double get attendanceRate {
    if (totalRegistrations == 0) return 0;
    return (presentAttendance / totalRegistrations).clamp(0.0, 1.0);
  }

  String get formattedAttendanceRate =>
      '${(attendanceRate * 100).toStringAsFixed(1)}%';
}
