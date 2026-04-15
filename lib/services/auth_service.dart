import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../core/constants/app_constants.dart';

// ============================================================
// AUTH SERVICE
// Handles all Firebase Authentication operations.
// This is the ONLY file in the app that talks to FirebaseAuth.
// All screens go through this service — never call FirebaseAuth
// directly from a screen or provider.
//
// VIVA POINT: "I separated authentication logic into a service
// class so it can be tested independently and reused anywhere."
// ============================================================

class AuthService {
  // Firebase instances
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ----------------------------------------------------------
  // CURRENT USER
  // Returns the currently logged-in Firebase user.
  // Returns null if no user is logged in.
  // ----------------------------------------------------------
  User? get currentUser => _auth.currentUser;

  // Stream that listens for auth state changes (login/logout)
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ----------------------------------------------------------
  // REGISTER
  // Creates a new Firebase Auth account and saves user profile
  // data to Firestore users collection.
  // ----------------------------------------------------------
  Future<UserModel> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String role,
  }) async {
    try {
      // Step 1: Create account in Firebase Auth
      final UserCredential credential =
          await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      final String uid = credential.user!.uid;

      // Step 2: Build user model
      final UserModel newUser = UserModel(
        uid: uid,
        name: name.trim(),
        email: email.trim(),
        phone: phone.trim(),
        role: role,
        language: AppConstants.langEnglish,
        createdAt: DateTime.now(),
      );

      // Step 3: Save user profile to Firestore
      await _firestore
          .collection(AppConstants.colUsers)
          .doc(uid)
          .set(newUser.toFirestore());

      return newUser;
    } on FirebaseAuthException catch (e) {
      // Convert Firebase error codes to readable messages
      throw _handleAuthException(e);
    }
  }

  // ----------------------------------------------------------
  // LOGIN
  // Signs in with email and password, then fetches the user
  // profile from Firestore to get role and other details.
  // ----------------------------------------------------------
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      // Step 1: Sign in with Firebase Auth
      final UserCredential credential =
          await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      // Step 2: Fetch user profile from Firestore
      final UserModel user =
          await getUserById(credential.user!.uid);

      return user;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // ----------------------------------------------------------
  // LOGOUT
  // Signs out the current user from Firebase Auth.
  // ----------------------------------------------------------
  Future<void> logout() async {
    await _auth.signOut();
  }

  // ----------------------------------------------------------
  // GET USER BY ID
  // Fetches a user profile from Firestore by their UID.
  // Used after login and on app startup.
  // ----------------------------------------------------------
  Future<UserModel> getUserById(String uid) async {
    try {
      final DocumentSnapshot doc = await _firestore
          .collection(AppConstants.colUsers)
          .doc(uid)
          .get();

      if (!doc.exists) {
        throw Exception(AppConstants.errUserNotFound);
      }

      return UserModel.fromFirestore(doc);
    } catch (e) {
      throw Exception(AppConstants.errGeneral);
    }
  }

  // ----------------------------------------------------------
  // UPDATE LANGUAGE PREFERENCE
  // Saves the user's selected language (en or si) to Firestore.
  // ----------------------------------------------------------
  Future<void> updateLanguage(String uid, String language) async {
    await _firestore
        .collection(AppConstants.colUsers)
        .doc(uid)
        .update({'language': language});
  }

  // ----------------------------------------------------------
  // GET ALL PARENTS
  // Used by teacher when selecting recipient for a message
  // or progress report.
  // ----------------------------------------------------------
  Future<List<UserModel>> getAllParents() async {
    try {
      final QuerySnapshot snapshot = await _firestore
          .collection(AppConstants.colUsers)
          .where('role', isEqualTo: AppConstants.roleParent)
          .get();

      return snapshot.docs
          .map((doc) => UserModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception(AppConstants.errGeneral);
    }
  }

  // ----------------------------------------------------------
  // PRIVATE: HANDLE AUTH EXCEPTION
  // Converts FirebaseAuthException error codes into
  // human-readable error messages from AppConstants.
  // ----------------------------------------------------------
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return AppConstants.errUserNotFound;
      case 'wrong-password':
      case 'invalid-credential':
        return AppConstants.errWrongPassword;
      case 'email-already-in-use':
        return AppConstants.errEmailInUse;
      case 'weak-password':
        return AppConstants.errWeakPassword;
      case 'invalid-email':
        return AppConstants.errInvalidEmail;
      default:
        return AppConstants.errGeneral;
    }
  }
}