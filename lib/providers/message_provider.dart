import 'package:flutter/material.dart';
import '../models/message_model.dart';
import '../models/user_model.dart';
import '../services/firestore_service.dart';
import '../services/auth_service.dart';

// ============================================================
// MESSAGE PROVIDER
// Manages state for messaging feature.
// Handles sending messages (teacher) and reading (parent).
// Also manages the list of parents for the teacher dropdown.
// ============================================================

enum MessageStatus { initial, loading, success, error }

class MessageProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  final AuthService _authService = AuthService();

  // STATE VARIABLES
  MessageStatus _status = MessageStatus.initial;
  String? _errorMessage;
  String? _successMessage;
  List<UserModel> _parents = [];
  bool _loadingParents = false;

  // GETTERS
  MessageStatus get status => _status;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  bool get isLoading => _status == MessageStatus.loading;
  List<UserModel> get parents => _parents;
  bool get loadingParents => _loadingParents;

  // ----------------------------------------------------------
  // GET MESSAGES FOR PARENT (Real-time stream)
  // Returns a stream — used directly in StreamBuilder widgets.
  // ----------------------------------------------------------
  Stream<List<MessageModel>> getMessagesForParent(String parentId) {
    return _firestoreService.getMessagesForParent(parentId);
  }

  // ----------------------------------------------------------
  // GET SENT MESSAGES BY TEACHER (Real-time stream)
  // ----------------------------------------------------------
  Stream<List<MessageModel>> getSentMessagesByTeacher(String teacherId) {
    return _firestoreService.getSentMessagesByTeacher(teacherId);
  }

  // ----------------------------------------------------------
  // GET UNREAD COUNT (Real-time stream)
  // Used for badge on bottom navigation bar.
  // ----------------------------------------------------------
  Stream<int> getUnreadCount(String parentId) {
    return _firestoreService.getUnreadMessageCount(parentId);
  }

  // ----------------------------------------------------------
  // SEND MESSAGE (Teacher)
  // Builds a MessageModel and saves it to Firestore.
  // ----------------------------------------------------------
  Future<bool> sendMessage({
    required String senderId,
    required String senderName,
    required String receiverId,
    required String receiverName,
    required String subject,
    required String content,
    required String notificationType,
  }) async {
    _setLoading();

    try {
      final message = MessageModel(
        id: '',
        senderId: senderId,
        senderName: senderName,
        receiverId: receiverId,
        receiverName: receiverName,
        subject: subject,
        content: content,
        notificationType: notificationType,
        timestamp: DateTime.now(),
      );

      await _firestoreService.sendMessage(message);
      _setSuccess('Message sent successfully');
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // ----------------------------------------------------------
  // MARK MESSAGE AS READ
  // Called when parent opens a message.
  // ----------------------------------------------------------
  Future<void> markAsRead(String messageId) async {
    await _firestoreService.markMessageAsRead(messageId);
  }

  // ----------------------------------------------------------
  // LOAD ALL PARENTS
  // Fetches the list of parents for teacher's recipient dropdown.
  // ----------------------------------------------------------
  Future<void> loadParents() async {
    _loadingParents = true;
    notifyListeners();

    try {
      _parents = await _authService.getAllParents();
    } catch (e) {
      _parents = [];
    } finally {
      _loadingParents = false;
      notifyListeners();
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
    _status = MessageStatus.loading;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  void _setSuccess(String message) {
    _status = MessageStatus.success;
    _successMessage = message;
    notifyListeners();
  }

  void _setError(String message) {
    _status = MessageStatus.error;
    _errorMessage = message.replaceFirst('Exception: ', '');
    notifyListeners();
  }
}