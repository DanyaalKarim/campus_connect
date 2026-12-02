import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../models/event_model.dart';
import '../../providers/auth_provider.dart';
import '../services/organizer_service.dart';

/// Single source of truth for the organizer web console.
/// Every number is derived from the organizer's own live event records.
class OrganizerProvider extends ChangeNotifier {
  OrganizerProvider({required AuthProvider authProvider}) : _auth = authProvider;

  final AuthProvider _auth;
  final OrganizerService _service = OrganizerService();

  StreamSubscription<List<EventModel>>? _eventsSubscription;

  List<EventModel> _events = [];
  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;

  // ==================== GETTERS ====================

  List<EventModel> get events => List.unmodifiable(_events);
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;

  int get totalEvents => _events.length;
  int get pendingEvents => _events.where((e) => e.status == 'pending').length;
  int get approvedEvents => _events.where((e) => e.status == 'approved').length;
  int get rejectedEvents => _events.where((e) => e.status == 'rejected').length;
  int get totalRegistrations =>
      _events.fold<int>(0, (sum, event) => sum + event.registeredCount);

  List<EventModel> eventsByStatus(String status) {
    final list = status == 'all'
        ? _events
        : _events.where((e) => e.status == status).toList();
    return List.unmodifiable(list);
  }

  // ==================== STREAM SETUP ====================

  void start() {
    final uid = _auth.user?.uid;
    if (uid == null) {
      _isLoading = false;
      return;
    }

    _eventsSubscription ??= _service.watchEventsFor(uid).listen(
      (value) {
        _events = value;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (Object error) {
        _isLoading = false;
        _errorMessage = 'Failed to load your events: $error';
        notifyListeners();
      },
    );
  }

  Future<void> refresh() async {
    _eventsSubscription?.cancel();
    _eventsSubscription = null;
    _isLoading = true;
    notifyListeners();
    start();
  }

  // ==================== ACTIONS ====================

  Future<String?> createEvent({
    required String title,
    required String description,
    required String category,
    required DateTime date,
    required String time,
    required String venue,
    required int capacity,
    required DateTime registrationDeadline,
    String speaker = '',
    String posterUrl = '',
  }) async {
    final uid = _auth.user?.uid;
    final role = _auth.userRole;
    if (uid == null || (role != 'organizer' && role != 'admin')) {
      return 'Only organizers can create events.';
    }
    if (title.trim().isEmpty) return 'Please enter an event title.';
    if (venue.trim().isEmpty) return 'Please enter a venue.';
    if (capacity <= 0) return 'Capacity must be greater than zero.';
    if (registrationDeadline.isAfter(date)) {
      return 'The registration deadline must be on or before the event date.';
    }

    final event = EventModel(
      eventId: '',
      title: title.trim(),
      description: description.trim(),
      category: category,
      date: date,
      time: time.trim(),
      venue: venue.trim(),
      capacity: capacity,
      registeredCount: 0,
      organizerId: uid,
      organizerName: _auth.getUserName(),
      posterUrl: posterUrl.trim(),
      speaker: speaker.trim(),
      registrationDeadline: registrationDeadline,
      status: 'pending',
      createdAt: DateTime.now(),
    );

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final error = await _service.createEvent(event);
      if (error != null) _errorMessage = error;
      return error;
    } catch (e) {
      _errorMessage = 'Unable to create the event: $e';
      return _errorMessage;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _eventsSubscription?.cancel();
    super.dispose();
  }
}
