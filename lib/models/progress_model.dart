import 'package:cloud_firestore/cloud_firestore.dart';

// ============================================================
// PROGRESS REPORT MODEL
// Represents a student progress report posted by a teacher.
// This is our unique Progress Tracker Dashboard feature.
// Teachers post reports, parents view them in real time.
// ============================================================

class ProgressModel {
  final String id;
  final String teacherId;
  final String teacherName;
  final String parentId;        // Which parent this report is for
  final String studentName;     // Name of the student
  final String subject;         // e.g. Mathematics, Science
  final String grade;           // e.g. A, B+, 85%
  final String comment;         // Teacher's written comment
  final String term;            // e.g. Term 1, Mid-term
  final DateTime createdAt;

  const ProgressModel({
    required this.id,
    required this.teacherId,
    required this.teacherName,
    required this.parentId,
    required this.studentName,
    required this.subject,
    required this.grade,
    required this.comment,
    required this.term,
    required this.createdAt,
  });

  // Convert Firestore document to ProgressModel
  factory ProgressModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ProgressModel(
      id: doc.id,
      teacherId: data['teacherId'] ?? '',
      teacherName: data['teacherName'] ?? '',
      parentId: data['parentId'] ?? '',
      studentName: data['studentName'] ?? '',
      subject: data['subject'] ?? '',
      grade: data['grade'] ?? '',
      comment: data['comment'] ?? '',
      term: data['term'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // Convert ProgressModel to Map for saving to Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'teacherId': teacherId,
      'teacherName': teacherName,
      'parentId': parentId,
      'studentName': studentName,
      'subject': subject,
      'grade': grade,
      'comment': comment,
      'term': term,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}