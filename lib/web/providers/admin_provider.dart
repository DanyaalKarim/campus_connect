import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../models/announcement_model.dart';
import '../../models/event_model.dart';
import '../../providers/auth_provider.dart';
import '../models/admin_stats.dart';
import '../models/admin_user.dart';
import '../services/admin_service.dart';

/// Single source of truth for all admin dashboard screens.
/// Every number is derived from live Firestore snapshots.
class AdminProvider extends ChangeNotifier {
  AdminProvider({required AuthProvider authProvider}) : _auth = authProvider;

  final AuthProvider _auth;
  final AdminService _service = AdminService();

  final List<StreamSubscription<dynamic>> _subscriptions = [];
  bool _started = false;

  List<AdminUser> _users = [];
  List<EventModel> _events = [];
  List<AnnouncementModel> _announcements = [];
  int _registrationCount = 0;
  int _attendanceTotal = 0;
  int _attendancePresent = 0;

  bool _isLoading = true;
  bool _isActing = false;
  String? _errorMessage;

  // ==================== GETTERS ====================

  List<AdminUser> get users => List.unmodifiable(_users);
  List<EventModel> get events => List.unmodifiable(_events);
  List<AnnouncementModel> get announcements => List.unmodifiable(_announcements);
  bool get isLoading => _isLoading;
  bool get isActing => _isActing;
  String? get errorMessage => _errorMessage;

  AdminStats get stats {
    int countWhere(bool Function(AdminUser) test) => _users.where(test).length;

    final categoryCounts = <String, int>{};
    for (final event in _events) {
      final category = event.category.isEmpty ? 'Other' : event.category;
      categoryCounts[category] = (categoryCounts[category] ?? 0) + 1;
    }

    return AdminStats(
      totalUsers: _users.length,
      activeUsers: countWhere((user) => user.isActive),
      blockedUsers: countWhere((user) => !user.isActive),
      students: countWhere((user) => user.isStudent),
      organizers: countWhere((user) => user.isOrganizer),
      admins: countWhere((user) => user.isAdmin),
      totalEvents: _events.length,
      pendingEvents: _events.where((e) => e.status == 'pending').length,
      approvedEvents: _events.where((e) => e.status == 'approved').length,
      rejectedEvents: _events.where((e) => e.status == 'rejected').length,
      otherEvents: _events
          .where((e) =>
              e.status != 'pending' &&
              e.status != 'approved' &&
              e.status != 'rejected')
          .length,
      totalRegistrations: _registrationCount,
      totalAttendance: _attendanceTotal,
      presentAttendance: _attendancePresent,
      eventsByCategory: categoryCounts,
    );
  }

  List<EventModel> eventsByStatus(String status) {
    if (status == 'all') return List.unmodifiable(_events);
    final list = _events.where((e) => e.status == status).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  /// University-wide announcements are the ones with the global category and
  /// no event target. Society / event announcements remain untouched.
  List<AnnouncementModel> get globalAnnouncements => _announcements
      .where((a) => a.category == 'University' && a.targetEventId.isEmpty)
      .toList();

  List<EventModel> get pendingEvents => eventsByStatus('pending');

  // ==================== STREAM SETUP ====================

  void start() {
    if (_started) return;
    _started = true;

    _listen<List<AdminUser>>(
      _service.watchUsers(),
      (value) => _users = value,
    );
    _listen<List<EventModel>>(
      _service.watchAllEvents(),
      (value) => _events = value,
    );
    _listen<List<AnnouncementModel>>(
      _service.watchAnnouncements(),
      (value) => _announcements = value,
    );
    _listen<int>(
      _service.watchRegistrationsCount(),
      (value) => _registrationCount = value,
    );
    _listen<List<Map<String, dynamic>>>(
      _service.watchAttendance(),
      (value) {
        _attendanceTotal = value.length;
        _attendancePresent = value
            .where((record) => record['status'] == 'present')
            .length;
      },
    );
  }

  void _listen<T>(Stream<T> stream, void Function(T) onData) {
    _subscriptions.add(
      stream.listen(
        (value) {
          onData(value);
          _isLoading = false;
          _errorMessage = null;
          notifyListeners();
        },
        onError: (Object error) {
          _isLoading = false;
          _errorMessage = 'Failed to load dashboard data: $error';
          notifyListeners();
        },
      ),
    );
  }

  Future<void> refresh() async {
    stop();
    _started = false;
    _isLoading = true;
    notifyListeners();
    start();
  }

  void stop() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    _subscriptions.clear();
  }

  // ==================== ADMIN GUARD ====================

  String? _guard({bool requireActiveAdmin = true}) {
    final uid = _auth.user?.uid;
    if (uid == null || _auth.userRole != 'admin') {
      return 'Only authorized administrators can perform this action.';
    }
    if (requireActiveAdmin && _users.any((u) => u.uid == uid && !u.isActive)) {
      return 'Your admin account is currently inactive.';
    }
    return null;
  }

  String? _userGuard(String targetUid) {
    final guard = _guard();
    if (guard != null) return guard;
    if (targetUid == _auth.user?.uid) {
      return 'You cannot change your own account status or role.';
    }
    return null;
  }

  // ==================== EVENT ACTIONS ====================

  Future<String?> approveEvent(String eventId) async {
    final guard = _guard();
    if (guard != null) return guard;

    return _runAction(() => _service.approveEvent(
          eventId: eventId,
          adminId: _auth.user!.uid,
        ));
  }

  Future<String?> rejectEvent(String eventId, String reason) async {
    final guard = _guard();
    if (guard != null) return guard;
    if (reason.trim().isEmpty) return 'Please provide a rejection reason.';

    return _runAction(() => _service.rejectEvent(
          eventId: eventId,
          reason: reason,
        ));
  }

  // ==================== USER ACTIONS ====================

  Future<String?> setUserActive(String uid, bool isActive) async {
    final guard = _userGuard(uid);
    if (guard != null) return guard;

    return _runAction(() => _service.setUserActive(
          uid: uid,
          isActive: isActive,
        ));
  }

  Future<String?> setUserRole(String uid, String role) async {
    final guard = _userGuard(uid);
    if (guard != null) return guard;
    if (!{'student', 'organizer', 'admin'}.contains(role)) {
      return 'Unsupported role.';
    }

    return _runAction(() => _service.setUserRole(
          uid: uid,
          role: role,
        ));
  }

  // ==================== ANNOUNCEMENT ACTIONS ====================

  Future<String?> publishAnnouncement({
    required String title,
    required String description,
    required String priority,
  }) async {
    final guard = _guard();
    if (guard != null) return guard;
    if (title.trim().isEmpty || description.trim().isEmpty) {
      return 'Title and description are required.';
    }

    final admin = _users.firstWhere(
      (u) => u.uid == _auth.user?.uid,
      orElse: () => AdminUser(
        uid: _auth.user!.uid,
        name: _auth.getUserName(),
        email: _auth.user?.email ?? '',
        role: 'admin',
        studentId: '',
        department: '',
        isActive: true,
        createdAt: null,
      ),
    );

    final announcement = AnnouncementModel(
      announcementId: '',
      title: title.trim(),
      description: description.trim(),
      category: 'University',
      priority: priority,
      createdBy: admin.uid,
      createdByName: admin.name.isEmpty ? _auth.getUserName() : admin.name,
      targetEventId: '',
      createdAt: DateTime.now(),
    );

    return _runAction(
      () => _service.createAnnouncement(announcement: announcement),
    );
  }

  Future<String?> updateAnnouncement(
    AnnouncementModel announcement, {
    required String title,
    required String description,
    required String priority,
  }) async {
    final guard = _guard();
    if (guard != null) return guard;

    return _runAction(() => _service.updateAnnouncement(
          announcementId: announcement.announcementId,
          data: {
            'title': title.trim(),
            'description': description.trim(),
            'priority': priority,
            'category': 'University',
            'targetEventId': '',
            'updatedAt': FieldValue.serverTimestamp(),
          },
        ));
  }

  Future<String?> deleteAnnouncement(String announcementId) async {
    final guard = _guard();
    if (guard != null) return guard;

    return _runAction(
      () => _service.deleteAnnouncement(announcementId: announcementId),
    );
  }

  // ==================== HELPERS ====================

  Future<String?> _runAction(Future<String?> Function() action) async {
    _isActing = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final error = await action();
      if (error != null) _errorMessage = error;
      return error;
    } catch (e) {
      _errorMessage = 'Unable to complete the request: $e';
      return _errorMessage;
    } finally {
      _isActing = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }
}
