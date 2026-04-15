import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/message_model.dart';
import '../models/progress_model.dart';
import '../models/event_model.dart';
import '../models/concern_model.dart';
import '../core/constants/app_constants.dart';

// ============================================================
// FIRESTORE SERVICE
// Handles ALL Firestore database operations for the app.
// This is the ONLY file that talks to Cloud Firestore directly.
//
// VIVA POINT: "I used a service layer pattern so all database
// logic is in one place. If I need to change the database,
// I only change this one file."
// ============================================================

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ==========================================================
  // MESSAGES
  // ==========================================================

  // ----------------------------------------------------------
  // SEND MESSAGE (Teacher -> Parent)
  // Saves a new message to Firestore messages collection.
  // ----------------------------------------------------------
  Future<void> sendMessage(MessageModel message) async {
    try {
      await _firestore
          .collection(AppConstants.colMessages)
          .add(message.toFirestore());
    } catch (e) {
      throw Exception(AppConstants.errGeneral);
    }
  }

  // ----------------------------------------------------------
  // GET MESSAGES FOR PARENT (Real-time stream)
  // Returns a live stream of messages for a specific parent.
  // StreamBuilder in the UI listens to this automatically.
  // ----------------------------------------------------------
  Stream<List<MessageModel>> getMessagesForParent(String parentId) {
    return _firestore
        .collection(AppConstants.colMessages)
        .where('receiverId', isEqualTo: parentId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MessageModel.fromFirestore(doc))
            .toList());
  }

  // ----------------------------------------------------------
  // GET SENT MESSAGES BY TEACHER (Real-time stream)
  // Returns messages sent by a specific teacher.
  // ----------------------------------------------------------
  Stream<List<MessageModel>> getSentMessagesByTeacher(String teacherId) {
    return _firestore
        .collection(AppConstants.colMessages)
        .where('senderId', isEqualTo: teacherId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MessageModel.fromFirestore(doc))
            .toList());
  }

  // ----------------------------------------------------------
  // MARK MESSAGE AS READ
  // Called when a parent opens a message.
  // ----------------------------------------------------------
  Future<void> markMessageAsRead(String messageId) async {
    await _firestore
        .collection(AppConstants.colMessages)
        .doc(messageId)
        .update({'isRead': true});
  }

  // ----------------------------------------------------------
  // GET UNREAD MESSAGE COUNT (Real-time stream)
  // Used to show badge on bottom navigation bar.
  // ----------------------------------------------------------
  Stream<int> getUnreadMessageCount(String parentId) {
    return _firestore
        .collection(AppConstants.colMessages)
        .where('receiverId', isEqualTo: parentId)
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  // ==========================================================
  // PROGRESS REPORTS
  // ==========================================================

  // ----------------------------------------------------------
  // POST PROGRESS REPORT (Teacher)
  // Teacher submits a new progress report for a student.
  // ----------------------------------------------------------
  Future<void> postProgressReport(ProgressModel report) async {
    try {
      await _firestore
          .collection(AppConstants.colProgress)
          .add(report.toFirestore());
    } catch (e) {
      throw Exception(AppConstants.errGeneral);
    }
  }

  // ----------------------------------------------------------
  // GET PROGRESS REPORTS FOR PARENT (Real-time stream)
  // Parent sees all reports posted for their child.
  // ----------------------------------------------------------
  Stream<List<ProgressModel>> getProgressReportsForParent(String parentId) {
    return _firestore
        .collection(AppConstants.colProgress)
        .where('parentId', isEqualTo: parentId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ProgressModel.fromFirestore(doc))
            .toList());
  }

  // ----------------------------------------------------------
  // GET PROGRESS REPORTS POSTED BY TEACHER (Real-time stream)
  // Teacher sees all reports they have posted.
  // ----------------------------------------------------------
  Stream<List<ProgressModel>> getProgressReportsByTeacher(String teacherId) {
    return _firestore
        .collection(AppConstants.colProgress)
        .where('teacherId', isEqualTo: teacherId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ProgressModel.fromFirestore(doc))
            .toList());
  }

  // ==========================================================
  // EVENTS
  // ==========================================================

  // ----------------------------------------------------------
  // CREATE EVENT (Teacher)
  // Teacher creates a new school event or meeting.
  // ----------------------------------------------------------
  Future<void> createEvent(EventModel event) async {
    try {
      await _firestore
          .collection(AppConstants.colEvents)
          .add(event.toFirestore());
    } catch (e) {
      throw Exception(AppConstants.errGeneral);
    }
  }

  // ----------------------------------------------------------
  // GET ALL EVENTS (Real-time stream)
  // All users see upcoming events ordered by date.
  // ----------------------------------------------------------
  Stream<List<EventModel>> getAllEvents() {
    return _firestore
        .collection(AppConstants.colEvents)
        .orderBy('eventDate', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => EventModel.fromFirestore(doc))
            .toList());
  }

  // ----------------------------------------------------------
  // CONFIRM EVENT ATTENDANCE (Parent)
  // Adds parent's UID to the confirmedParents list.
  // Uses Firestore arrayUnion so it never duplicates.
  // ----------------------------------------------------------
  Future<void> confirmEventAttendance({
    required String eventId,
    required String parentId,
  }) async {
    await _firestore
        .collection(AppConstants.colEvents)
        .doc(eventId)
        .update({
      'confirmedParents': FieldValue.arrayUnion([parentId]),
    });
  }

  // ----------------------------------------------------------
  // CANCEL EVENT ATTENDANCE (Parent)
  // Removes parent's UID from the confirmedParents list.
  // ----------------------------------------------------------
  Future<void> cancelEventAttendance({
    required String eventId,
    required String parentId,
  }) async {
    await _firestore
        .collection(AppConstants.colEvents)
        .doc(eventId)
        .update({
      'confirmedParents': FieldValue.arrayRemove([parentId]),
    });
  }

  // ==========================================================
  // ANONYMOUS CONCERNS
  // ==========================================================

  // ----------------------------------------------------------
  // SUBMIT CONCERN (Parent - Anonymous)
  // Saves concern WITHOUT any parent identification.
  // The toFirestore() method on ConcernModel intentionally
  // excludes all parent identifiers.
  // ----------------------------------------------------------
  Future<void> submitConcern(ConcernModel concern) async {
    try {
      await _firestore
          .collection(AppConstants.colConcerns)
          .add(concern.toFirestore());
    } catch (e) {
      throw Exception(AppConstants.errGeneral);
    }
  }

  // ----------------------------------------------------------
  // GET ALL CONCERNS (Teacher - Real-time stream)
  // Teacher sees all submitted concerns, newest first.
  // ----------------------------------------------------------
  Stream<List<ConcernModel>> getAllConcerns() {
    return _firestore
        .collection(AppConstants.colConcerns)
        .orderBy('submittedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ConcernModel.fromFirestore(doc))
            .toList());
  }

  // ----------------------------------------------------------
  // UPDATE CONCERN STATUS (Teacher)
  // Teacher marks a concern as reviewed or resolved,
  // and can add a note (posted publicly, not to specific parent).
  // ----------------------------------------------------------
  Future<void> updateConcernStatus({
    required String concernId,
    required String status,
    String teacherNote = '',
  }) async {
    await _firestore
        .collection(AppConstants.colConcerns)
        .doc(concernId)
        .update({
      'status': status,
      'teacherNote': teacherNote,
    });
  }
}