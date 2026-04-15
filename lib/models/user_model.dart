import 'package:cloud_firestore/cloud_firestore.dart';

// ============================================================
// USER MODEL
// Represents a teacher or parent in the system.
// role field determines which dashboard they see after login.
// ============================================================

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String role; // 'teacher' or 'parent'
  final String language; // 'en' or 'si'
  final DateTime createdAt;

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    this.language = 'en',
    required this.createdAt,
  });

  // Check role helpers — used throughout the app
  bool get isTeacher => role == 'teacher';
  bool get isParent => role == 'parent';

  // Convert Firestore document to UserModel
  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      role: data['role'] ?? 'parent',
      language: data['language'] ?? 'en',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // Convert UserModel to Map for saving to Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'language': language,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  // Create a copy with updated fields
  UserModel copyWith({
    String? name,
    String? phone,
    String? language,
  }) {
    return UserModel(
      uid: uid,
      name: name ?? this.name,
      email: email,
      phone: phone ?? this.phone,
      role: role,
      language: language ?? this.language,
      createdAt: createdAt,
    );
  }
}