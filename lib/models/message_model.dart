import 'package:cloud_firestore/cloud_firestore.dart';

// ============================================================
// MESSAGE MODEL
// Represents a message sent from a teacher to a parent.
// notificationType is our unique Smart Notification feature:
//   - 'urgent'   = red badge, top priority
//   - 'normal'   = blue badge, standard message
//   - 'reminder' = amber badge, follow-up reminder
// ============================================================

class MessageModel {
  final String id;
  final String senderId;
  final String senderName;
  final String receiverId;
  final String receiverName;
  final String subject;
  final String content;
  final String notificationType; // urgent / normal / reminder
  final bool isRead;
  final DateTime timestamp;

  const MessageModel({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.receiverId,
    required this.receiverName,
    required this.subject,
    required this.content,
    this.notificationType = 'normal',
    this.isRead = false,
    required this.timestamp,
  });

  // Convert Firestore document to MessageModel
  factory MessageModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MessageModel(
      id: doc.id,
      senderId: data['senderId'] ?? '',
      senderName: data['senderName'] ?? '',
      receiverId: data['receiverId'] ?? '',
      receiverName: data['receiverName'] ?? '',
      subject: data['subject'] ?? '',
      content: data['content'] ?? '',
      notificationType: data['notificationType'] ?? 'normal',
      isRead: data['isRead'] ?? false,
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // Convert MessageModel to Map for saving to Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'senderId': senderId,
      'senderName': senderName,
      'receiverId': receiverId,
      'receiverName': receiverName,
      'subject': subject,
      'content': content,
      'notificationType': notificationType,
      'isRead': false,
      'timestamp': FieldValue.serverTimestamp(),
    };
  }

  // Create copy with isRead updated (used when parent opens message)
  MessageModel copyWith({bool? isRead}) {
    return MessageModel(
      id: id,
      senderId: senderId,
      senderName: senderName,
      receiverId: receiverId,
      receiverName: receiverName,
      subject: subject,
      content: content,
      notificationType: notificationType,
      isRead: isRead ?? this.isRead,
      timestamp: timestamp,
    );
  }
}