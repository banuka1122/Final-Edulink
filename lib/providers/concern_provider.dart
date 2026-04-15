import 'package:flutter/material.dart';
import '../models/concern_model.dart';
import '../services/firestore_service.dart';

// ============================================================
// CONCERN PROVIDER
// Manages state for the Anonymous Concern Reporting feature.
// Parents submit concerns anonymously, teachers view and
// respond to them without knowing who submitted them.
// ============================================================

enum ConcernStatus { initial, loading, success, error }

class ConcernProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  // ----------------------------------------------------------
  // STATE VARIABLES
  // ----------------------------------------------------------
  ConcernStatus _status = ConcernStatus.initial;
  String? _errorMessage;
  String? _successMessage;

  // ----------------------------------------------------------
  // GETTERS
  // ----------------------------------------------------------
  ConcernStatus get status => _status;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  bool get isLoading => _status == ConcernStatus.loading;

  // ----------------------------------------------------------
  // GET ALL CONCERNS (Teacher - Real-time stream)
  // ----------------------------------------------------------
  Stream<List<ConcernModel>> getAllConcerns() {
    return _firestoreService.getAllConcerns();
  }

  // ----------------------------------------------------------
  // SUBMIT CONCERN (Parent - Anonymous)
  // No parent ID or identifying info is passed or stored.
  // ----------------------------------------------------------
  Future<bool> submitConcern({
    required String content,
    required String category,
  }) async {
    _setLoading();

    try {
      final concern = ConcernModel(
        id: '',
        content: content,
        category: category,
        submittedAt: DateTime.now(),
      );

      // toFirestore() excludes all parent identification
      await _firestoreService.submitConcern(concern);
      _setSuccess('Concern submitted anonymously');
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // ----------------------------------------------------------
  // UPDATE CONCERN STATUS (Teacher)
  // Teacher can mark as reviewed or resolved and add a note.
  // ----------------------------------------------------------
  Future<void> updateStatus({
    required String concernId,
    required String status,
    String teacherNote = '',
  }) async {
    try {
      await _firestoreService.updateConcernStatus(
        concernId: concernId,
        status: status,
        teacherNote: teacherNote,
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
    _status = ConcernStatus.loading;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  void _setSuccess(String message) {
    _status = ConcernStatus.success;
    _successMessage = message;
    notifyListeners();
  }

  void _setError(String message) {
    _status = ConcernStatus.error;
    _errorMessage = message.replaceFirst('Exception: ', '');
    notifyListeners();
  }
}