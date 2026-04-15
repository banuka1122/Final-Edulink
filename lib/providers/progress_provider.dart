import 'package:flutter/material.dart';
import '../models/progress_model.dart';
import '../services/firestore_service.dart';

// ============================================================
// PROGRESS PROVIDER
// Manages state for the Progress Tracker Dashboard feature.
// Teachers post reports, parents view them in real time.
// ============================================================

enum ProgressStatus { initial, loading, success, error }

class ProgressProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  // ----------------------------------------------------------
  // STATE VARIABLES
  // ----------------------------------------------------------
  ProgressStatus _status = ProgressStatus.initial;
  String? _errorMessage;
  String? _successMessage;

  // ----------------------------------------------------------
  // GETTERS
  // ----------------------------------------------------------
  ProgressStatus get status => _status;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  bool get isLoading => _status == ProgressStatus.loading;

  // ----------------------------------------------------------
  // GET PROGRESS REPORTS FOR PARENT (Real-time stream)
  // ----------------------------------------------------------
  Stream<List<ProgressModel>> getReportsForParent(String parentId) {
    return _firestoreService.getProgressReportsForParent(parentId);
  }

  // ----------------------------------------------------------
  // GET PROGRESS REPORTS BY TEACHER (Real-time stream)
  // ----------------------------------------------------------
  Stream<List<ProgressModel>> getReportsByTeacher(String teacherId) {
    return _firestoreService.getProgressReportsByTeacher(teacherId);
  }

  // ----------------------------------------------------------
  // POST PROGRESS REPORT (Teacher)
  // Builds a ProgressModel and saves to Firestore.
  // ----------------------------------------------------------
  Future<bool> postReport({
    required String teacherId,
    required String teacherName,
    required String parentId,
    required String studentName,
    required String subject,
    required String grade,
    required String comment,
    required String term,
  }) async {
    _setLoading();

    try {
      final report = ProgressModel(
        id: '',
        teacherId: teacherId,
        teacherName: teacherName,
        parentId: parentId,
        studentName: studentName,
        subject: subject,
        grade: grade,
        comment: comment,
        term: term,
        createdAt: DateTime.now(),
      );

      await _firestoreService.postProgressReport(report);
      _setSuccess('Progress report posted successfully');
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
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
    _status = ProgressStatus.loading;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  void _setSuccess(String message) {
    _status = ProgressStatus.success;
    _successMessage = message;
    notifyListeners();
  }

  void _setError(String message) {
    _status = ProgressStatus.error;
    _errorMessage = message.replaceFirst('Exception: ', '');
    notifyListeners();
  }
}