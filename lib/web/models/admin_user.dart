import 'package:cloud_firestore/cloud_firestore.dart';

/// Lightweight read model for the `users` collection used by the admin web
/// dashboard. It deliberately uses the existing Firestore field names.
class AdminUser {
  final String uid;
  final String name;
  final String email;
  final String role;
  final String studentId;
  final String department;
  final bool isActive;
  final DateTime? createdAt;

  const AdminUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    required this.studentId,
    required this.department,
    required this.isActive,
    required this.createdAt,
  });

  factory AdminUser.fromMap(Map<String, dynamic> map, String documentId) {
    return AdminUser(
      uid: (map['uid'] as String?) ?? documentId,
      name: (map['name'] as String?) ?? '',
      email: (map['email'] as String?) ?? '',
      role: (map['role'] as String?) ?? 'student',
      studentId: (map['studentId'] as String?) ?? '',
      department: (map['department'] as String?) ?? '',
      isActive: map['isActive'] is bool ? map['isActive'] as bool : true,
      createdAt: _parseDate(map['createdAt']),
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  bool get isStudent => role == 'student';
  bool get isOrganizer => role == 'organizer';
  bool get isAdmin => role == 'admin';

  String get displayRole {
    if (role.isEmpty) return 'Unknown';
    return role[0].toUpperCase() + role.substring(1);
  }

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String get formattedCreatedAt {
    final date = createdAt;
    if (date == null) return '—';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
