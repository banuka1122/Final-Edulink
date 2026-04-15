import 'package:cloud_firestore/cloud_firestore.dart';

// ============================================================
// CONCERN MODEL
// Represents an anonymous concern submitted by a parent.
// This is our unique Anonymous Concern Reporting feature.
//
// IMPORTANT: parentId is intentionally NOT stored in Firestore.
// Only the content and a generated anonymous ID are saved.
// This guarantees true anonymity — even the database cannot
// trace a concern back to a specific parent.
// ============================================================

class ConcernModel {
  final String id;
  final String content;         // The concern text
  final String category;        // 'academic', 'behaviour', 'facility', 'other'
  final String status;          // 'pending', 'reviewed', 'resolved'
  final String teacherNote;     // Teacher's response (if any)
  final DateTime submittedAt;

  const ConcernModel({
    required this.id,
    required this.content,
    this.category = 'other',
    this.status = 'pending',
    this.teacherNote = '',
    required this.submittedAt,
  });

  // Status helpers
  bool get isPending => status == 'pending';
  bool get isReviewed => status == 'reviewed';
  bool get isResolved => status == 'resolved';

  // Convert Firestore document to ConcernModel
  factory ConcernModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ConcernModel(
      id: doc.id,
      content: data['content'] ?? '',
      category: data['category'] ?? 'other',
      status: data['status'] ?? 'pending',
      teacherNote: data['teacherNote'] ?? '',
      submittedAt: (data['submittedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // Convert ConcernModel to Map for saving to Firestore
  // Notice: NO parentId, NO name, NO email — fully anonymous
  Map<String, dynamic> toFirestore() {
    return {
      'content': content,
      'category': category,
      'status': 'pending',
      'teacherNote': '',
      'submittedAt': FieldValue.serverTimestamp(),
    };
  }

  // Copy with updated status or teacher note
  ConcernModel copyWith({
    String? status,
    String? teacherNote,
  }) {
    return ConcernModel(
      id: id,
      content: content,
      category: category,
      status: status ?? this.status,
      teacherNote: teacherNote ?? this.teacherNote,
      submittedAt: submittedAt,
    );
  }
}