import 'package:flutter/material.dart';

// ============================================================
// APP CONSTANTS
// All fixed strings, route names, Firestore collection names,
// and notification types live here.
// During viva: "All my constants are centralised in one file
// so nothing is hardcoded across the app."
// ============================================================

class AppConstants {
  AppConstants._();

  // ----------------------------------------------------------
  // APP INFO
  // ----------------------------------------------------------
  static const String appName = 'EduLink';
  static const String appTagline = 'Unified School Communication';
  static const String appVersion = '1.0.0';

  // ----------------------------------------------------------
  // NAMED ROUTES
  // All navigation routes defined here.
  // Usage: Navigator.pushNamed(context, AppRoutes.login)
  // ----------------------------------------------------------
  static const String routeSplash = '/';
  static const String routeLogin = '/login';
  static const String routeRegister = '/register';
  static const String routeTeacherDashboard = '/teacher-dashboard';
  static const String routeParentDashboard = '/parent-dashboard';
  static const String routeSendMessage = '/send-message';
  static const String routePostProgress = '/post-progress';
  static const String routeCreateEvent = '/create-event';
  static const String routeViewConcerns = '/view-concerns';
  static const String routeViewMessages = '/view-messages';
  static const String routeViewProgress = '/view-progress';
  static const String routeViewEvents = '/view-events';
  static const String routeSubmitConcern = '/submit-concern';

  // ----------------------------------------------------------
  // FIRESTORE COLLECTION NAMES
  // ----------------------------------------------------------
  static const String colUsers = 'users';
  static const String colMessages = 'messages';
  static const String colProgress = 'progress_reports';
  static const String colEvents = 'events';
  static const String colConcerns = 'concerns';

  // ----------------------------------------------------------
  // USER ROLES
  // ----------------------------------------------------------
  static const String roleTeacher = 'teacher';
  static const String roleParent = 'parent';

  // ----------------------------------------------------------
  // NOTIFICATION TYPES (Smart Notification System)
  // These are the 3 categories for our unique feature.
  // ----------------------------------------------------------
  static const String notifUrgent = 'urgent';
  static const String notifNormal = 'normal';
  static const String notifReminder = 'reminder';

  // ----------------------------------------------------------
  // NOTIFICATION TYPE DISPLAY LABELS
  // ----------------------------------------------------------
  static const Map<String, String> notifLabels = {
    notifUrgent: 'Urgent',
    notifNormal: 'Message',
    notifReminder: 'Reminder',
  };

  // ----------------------------------------------------------
  // NOTIFICATION TYPE COLORS
  // ----------------------------------------------------------
  static const Map<String, Color> notifColors = {
    notifUrgent: Color(0xFFEF4444),
    notifNormal: Color(0xFF4F46E5),
    notifReminder: Color(0xFFF59E0B),
  };

  // ----------------------------------------------------------
  // SUPPORTED LANGUAGES
  // ----------------------------------------------------------
  static const String langEnglish = 'en';
  static const String langSinhala = 'si';

  // ----------------------------------------------------------
  // SHARED PREFERENCES KEYS
  // ----------------------------------------------------------
  static const String prefLanguage = 'selected_language';
  static const String prefOnboarded = 'onboarded';

  // ----------------------------------------------------------
  // VALIDATION MESSAGES
  // ----------------------------------------------------------
  static const String validRequired = 'This field is required';
  static const String validEmail = 'Please enter a valid email address';
  static const String validPasswordMin = 'Password must be at least 6 characters';
  static const String validPasswordMatch = 'Passwords do not match';
  static const String validName = 'Please enter your full name';
  static const String validPhone = 'Please enter your phone number';
  static const String validSelectParent = 'Please select a recipient';
  static const String validMessageEmpty = 'Message cannot be empty';
  static const String validConcernEmpty = 'Please describe your concern';
  static const String validEventTitle = 'Please enter an event title';
  static const String validEventDate = 'Please select a date and time';

  // ----------------------------------------------------------
  // ERROR MESSAGES
  // ----------------------------------------------------------
  static const String errGeneral = 'Something went wrong. Please try again.';
  static const String errNetwork = 'Connection error. Check your internet.';
  static const String errUserNotFound = 'No account found with this email';
  static const String errWrongPassword = 'Incorrect password';
  static const String errEmailInUse = 'This email is already registered';
  static const String errWeakPassword = 'Password is too weak';
  static const String errInvalidEmail = 'Invalid email format';

  // ----------------------------------------------------------
  // SUCCESS MESSAGES
  // ----------------------------------------------------------
  static const String successLogin = 'Welcome back!';
  static const String successRegister = 'Account created successfully';
  static const String successMessageSent = 'Message sent successfully';
  static const String successProgressPosted = 'Progress report posted';
  static const String successEventCreated = 'Event created successfully';
  static const String successConcernSubmitted = 'Concern submitted anonymously';

  // ----------------------------------------------------------
  // EMPTY STATE MESSAGES
  // ----------------------------------------------------------
  static const String emptyMessages = 'No messages yet';
  static const String emptyMessagesDesc = 'Messages from teachers will appear here';
  static const String emptyProgress = 'No progress reports yet';
  static const String emptyProgressDesc = 'Progress reports posted by teachers will appear here';
  static const String emptyEvents = 'No upcoming events';
  static const String emptyEventsDesc = 'School events and meetings will appear here';
  static const String emptyConcerns = 'No concerns submitted';
  static const String emptyConcernsDesc = 'Anonymous concerns from parents will appear here';
}