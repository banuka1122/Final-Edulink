import 'package:cloud_firestore/cloud_firestore.dart';

// ============================================================
// EVENT MODEL
// Represents a school event or meeting created by a teacher.
// This is our unique Event & Meeting Scheduler feature.
// Teachers create events, all parents can see and confirm.
// ============================================================

class EventModel {
  final String id;
  final String teacherId;
  final String teacherName;
  final String title;
  final String description;
  final String location;
  final DateTime eventDate;     // Date and time of the event
  final DateTime reminderDate;  // When to send FCM reminder (usually 1 day before)
  final String eventType;       // 'meeting', 'exam', 'holiday', 'activity'
  final List<String> confirmedParents; // UIDs of parents who confirmed attendance
  final DateTime createdAt;

  const EventModel({
    required this.id,
    required this.teacherId,
    required this.teacherName,
    required this.title,
    required this.description,
    required this.location,
    required this.eventDate,
    required this.reminderDate,
    this.eventType = 'activity',
    this.confirmedParents = const [],
    required this.createdAt,
  });

  // Check if a parent has confirmed attendance
  bool isConfirmedBy(String parentId) => confirmedParents.contains(parentId);

  // Convert Firestore document to EventModel
  factory EventModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return EventModel(
      id: doc.id,
      teacherId: data['teacherId'] ?? '',
      teacherName: data['teacherName'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      location: data['location'] ?? '',
      eventDate: (data['eventDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      reminderDate: (data['reminderDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      eventType: data['eventType'] ?? 'activity',
      confirmedParents: List<String>.from(data['confirmedParents'] ?? []),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // Convert EventModel to Map for saving to Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'teacherId': teacherId,
      'teacherName': teacherName,
      'title': title,
      'description': description,
      'location': location,
      'eventDate': Timestamp.fromDate(eventDate),
      'reminderDate': Timestamp.fromDate(reminderDate),
      'eventType': eventType,
      'confirmedParents': confirmedParents,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}