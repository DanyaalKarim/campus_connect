import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/announcement_model.dart';
import '../../models/event_model.dart';
import '../../services/firestore_service.dart';
import '../models/admin_user.dart';

/// Firestore operations used exclusively by the admin web dashboard.
/// Reuses the existing collections and the existing event read service.
class AdminService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirestoreService _firestoreService = FirestoreService();

  // ==================== READS ====================

  Stream<List<EventModel>> watchAllEvents() => _firestoreService.getAllEvents();

  Stream<List<AdminUser>> watchUsers() {
    return _firestore.collection('users').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => AdminUser.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  Stream<List<AnnouncementModel>> watchAnnouncements() {
    return _firestore.collection('announcements').snapshots().map((snapshot) {
      final list = snapshot.docs
          .map((doc) => AnnouncementModel.fromMap(doc.data(), doc.id))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Stream<int> watchRegistrationsCount() {
    return _firestore
        .collection('registrations')
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  Stream<List<Map<String, dynamic>>> watchAttendance() {
    return _firestore.collection('attendance').snapshots().map(
          (snapshot) => snapshot.docs.map((doc) => doc.data()).toList(),
        );
  }

  // ==================== EVENT MODERATION ====================

  Future<String?> approveEvent({
    required String eventId,
    required String adminId,
  }) async {
    return _safeWrite(() => _firestore.collection('events').doc(eventId).update({
          'status': 'approved',
          'approvedBy': adminId,
          'approvedAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        }));
  }

  Future<String?> rejectEvent({
    required String eventId,
    required String reason,
  }) async {
    return _safeWrite(() => _firestore.collection('events').doc(eventId).update({
          'status': 'rejected',
          'rejectionReason': reason.trim(),
          'updatedAt': FieldValue.serverTimestamp(),
        }));
  }

  // ==================== USER MANAGEMENT ====================

  /// Updates only the existing `isActive` field. This does NOT disable the
  /// Firebase Auth account: that requires an Admin SDK / Cloud Function and
  /// updated Firestore rules (documented in the admin users screen).
  Future<String?> setUserActive({
    required String uid,
    required bool isActive,
  }) async {
    return _safeWrite(() => _firestore.collection('users').doc(uid).update({
          'isActive': isActive,
          'updatedAt': FieldValue.serverTimestamp(),
        }));
  }

  Future<String?> setUserRole({
    required String uid,
    required String role,
  }) async {
    return _safeWrite(() => _firestore.collection('users').doc(uid).update({
          'role': role,
          'updatedAt': FieldValue.serverTimestamp(),
        }));
  }

  // ==================== ANNOUNCEMENTS ====================

  Future<String?> createAnnouncement({
    required AnnouncementModel announcement,
  }) async {
    return _safeWrite(
      () => _firestore.collection('announcements').add(announcement.toMap()),
    );
  }

  Future<String?> updateAnnouncement({
    required String announcementId,
    required Map<String, dynamic> data,
  }) async {
    return _safeWrite(
      () => _firestore
          .collection('announcements')
          .doc(announcementId)
          .update(data),
    );
  }

  Future<String?> deleteAnnouncement({
    required String announcementId,
  }) async {
    return _safeWrite(
      () => _firestore.collection('announcements').doc(announcementId).delete(),
    );
  }

  // ==================== HELPERS ====================

  Future<String?> _safeWrite<T>(Future<T> Function() operation) async {
    try {
      await operation();
      return null;
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        return 'Permission denied. Your Firebase rules must grant this admin '
            'account access to this operation.';
      }
      return e.message ?? 'Firebase error: ${e.code}';
    } catch (e) {
      return 'Unable to complete the request. Please try again. ($e)';
    }
  }
}
