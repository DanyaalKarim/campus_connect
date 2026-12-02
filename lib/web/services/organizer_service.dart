import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/event_model.dart';
import '../../services/firestore_service.dart';

/// Firestore operations used by the organizer web console.
/// Reuses the existing `events` collection and [EventModel] mapping.
class OrganizerService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Live stream of the events created by one organizer.
  Stream<List<EventModel>> watchEventsFor(String organizerId) {
    return _firestore
        .collection(FirestoreService.eventsCollection)
        .where('organizerId', isEqualTo: organizerId)
        .snapshots()
        .map((snapshot) {
      final events = snapshot.docs
          .map((doc) => EventModel.fromMap(doc.data(), doc.id))
          .toList();

      events.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return events;
    });
  }

  /// Creates an event in `pending` state so an administrator reviews it.
  Future<String?> createEvent(EventModel event) async {
    try {
      await _firestore
          .collection(FirestoreService.eventsCollection)
          .add(event.toMap());
      return null;
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        return 'Permission denied. Your Firestore rules must allow organizers '
            'to create events.';
      }
      return e.message ?? 'Firebase error: ${e.code}';
    } catch (e) {
      return 'Unable to create the event. Please try again. ($e)';
    }
  }
}
