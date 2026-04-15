import 'package:flutter/material.dart';
import '../models/event_model.dart';
import '../services/firestore_service.dart';

// ============================================================
// EVENT PROVIDER
// Manages state for the Event & Meeting Scheduler feature.
// Teachers create events, all parents can view and confirm.
// ============================================================

enum EventStatus { initial, loading, success, error }

class EventProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  // ----------------------------------------------------------
  // STATE VARIABLES
  // ----------------------------------------------------------
  EventStatus _status = EventStatus.initial;
  String? _errorMessage;
  String? _successMessage;

  // ----------------------------------------------------------
  // GETTERS
  // ----------------------------------------------------------
  EventStatus get status => _status;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  bool get isLoading => _status == EventStatus.loading;

  // ----------------------------------------------------------
  // GET ALL EVENTS (Real-time stream)
  // ----------------------------------------------------------
  Stream<List<EventModel>> getAllEvents() {
    return _firestoreService.getAllEvents();
  }

  // ----------------------------------------------------------
  // CREATE EVENT (Teacher)
  // reminderDate is automatically set to 1 day before event.
  // ----------------------------------------------------------
  Future<bool> createEvent({
    required String teacherId,
    required String teacherName,
    required String title,
    required String description,
    required String location,
    required DateTime eventDate,
    required String eventType,
  }) async {
    _setLoading();

    try {
      // Reminder is automatically 1 day before the event
      final DateTime reminderDate =
          eventDate.subtract(const Duration(days: 1));

      final event = EventModel(
        id: '',
        teacherId: teacherId,
        teacherName: teacherName,
        title: title,
        description: description,
        location: location,
        eventDate: eventDate,
        reminderDate: reminderDate,
        eventType: eventType,
        createdAt: DateTime.now(),
      );

      await _firestoreService.createEvent(event);
      _setSuccess('Event created successfully');
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // ----------------------------------------------------------
  // CONFIRM ATTENDANCE (Parent)
  // ----------------------------------------------------------
  Future<void> confirmAttendance({
    required String eventId,
    required String parentId,
  }) async {
    try {
      await _firestoreService.confirmEventAttendance(
        eventId: eventId,
        parentId: parentId,
      );
    } catch (e) {
      _setError(e.toString());
    }
  }

  // ----------------------------------------------------------
  // CANCEL ATTENDANCE (Parent)
  // ----------------------------------------------------------
  Future<void> cancelAttendance({
    required String eventId,
    required String parentId,
  }) async {
    try {
      await _firestoreService.cancelEventAttendance(
        eventId: eventId,
        parentId: parentId,
      );
    } catch (e) {
      _setError(e.toString());
    }
  }

  // ----------------------------------------------------------
  // CLEAR MESSAGES
  // ----------------------------------------------------------
  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  // ----------------------------------------------------------
  // PRIVATE HELPERS
  // ----------------------------------------------------------
  void _setLoading() {
    _status = EventStatus.loading;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  void _setSuccess(String message) {
    _status = EventStatus.success;
    _successMessage = message;
    notifyListeners();
  }

  void _setError(String message) {
    _status = EventStatus.error;
    _errorMessage = message.replaceFirst('Exception: ', '');
    notifyListeners();
  }
}