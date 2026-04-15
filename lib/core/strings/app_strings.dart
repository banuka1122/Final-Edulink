import 'package:flutter/material.dart';

// ============================================================
// APP STRINGS
// All UI strings in English and Sinhala.
// Usage in any widget:
//   final s = AppStrings.of(context);
//   Text(s.navHome)
// ============================================================

class AppStrings {
  final String langCode;

  const AppStrings._(this.langCode);

  // Get strings based on current locale
  static AppStrings of(BuildContext context) {
    final locale = Localizations.localeOf(context);
    if (locale.languageCode == 'si') {
      return const AppStrings._('si');
    }
    return const AppStrings._('en');
  }

  // Helper
  bool get isSinhala => langCode == 'si';

  // ----------------------------------------------------------
  // NAVIGATION
  // ----------------------------------------------------------
  String get navHome => isSinhala ? 'මුල් පිටුව' : 'Home';
  String get navMessages => isSinhala ? 'පණිවිඩ' : 'Messages';
  String get navGrades => isSinhala ? 'ශ්‍රේණි' : 'Grades';
  String get navEvents => isSinhala ? 'සිදුවීම්' : 'Events';
  String get navProfile => isSinhala ? 'පැතිකඩ' : 'Profile';
  String get navReports => isSinhala ? 'වාර්තා' : 'Reports';

  // ----------------------------------------------------------
  // AUTH
  // ----------------------------------------------------------
  String get welcome => isSinhala ? 'නැවත සාදරයෙන් පිළිගනිමු' : 'Welcome back';
  String get signIn => isSinhala ? 'පිවිසෙන්න' : 'Sign in';
  String get signInSubtitle => isSinhala
      ? 'ඔබේ විස්තර ඇතුළු කරන්න'
      : 'Please enter your details to sign in';
  String get createAccount => isSinhala ? 'ගිණුම සාදන්න' : 'Create Account';
  String get joinEduLink => isSinhala ? 'EduLink හි සාමාජික වන්න' : 'Join EduLink';
  String get joinSubtitle => isSinhala
      ? 'සම්බන්ධ වීමට ඔබේ ගිණුම සාදන්න.'
      : 'Create your account to start connecting.';
  String get dontHaveAccount =>
      isSinhala ? 'ගිණුමක් නැද්ද?' : "Don't have an account?";
  String get alreadyHaveAccount =>
      isSinhala ? 'දැනටමත් ගිණුමක් තිබේද?' : 'Already have an account?';
  String get logIn => isSinhala ? 'පිවිසෙන්න' : 'Log in';
  String get logout => isSinhala ? 'පිටවෙන්න' : 'Logout';
  String get forgotPassword => isSinhala ? 'මුරපදය අමතකද?' : 'Forgot password?';
  String get teacher => isSinhala ? 'ගුරුවරයා' : 'Teacher';
  String get parent => isSinhala ? 'දෙමාපිය' : 'Parent';
  String get iAmA =>
      isSinhala ? 'ඔබ ගුරුවරයෙකු ද නැතිනම් දෙමාපියෙකු ද?' : 'Are you a teacher or a parent?';

  // ----------------------------------------------------------
  // DASHBOARD
  // ----------------------------------------------------------
  String get quickActions => isSinhala ? 'ඉක්මන් ක්‍රියා' : 'Quick Actions';
  String get quickAccess => isSinhala ? 'ඉක්මන් ප්‍රවේශය' : 'Quick Access';
  String get recentMessages => isSinhala ? 'මෑත පණිවිඩ' : 'Recent Messages';
  String get latestUpdates => isSinhala ? 'නවතම යාවත්කාලීන' : 'Latest Updates';
  String get schoolNotices => isSinhala ? 'පාසල් දැනුම්දීම්' : 'School Notices';
  String get seeAll => isSinhala ? 'සියල්ල බලන්න' : 'See All';
  String get allInbox => isSinhala ? 'සියලු inbox' : 'All Inbox';
  String get dashboardOverview =>
      isSinhala ? 'උපකරණ පුවරු දළ විශ්ලේෂණය' : 'DASHBOARD OVERVIEW';

  String greeting() {
    final hour = DateTime.now().hour;
    if (isSinhala) {
      if (hour < 12) return 'සුබ උදෑසනක්';
      if (hour < 17) return 'සුබ දහවලක්';
      return 'සුබ සන්ධ්‍යාවක්';
    } else {
      if (hour < 12) return 'Good morning';
      if (hour < 17) return 'Good afternoon';
      return 'Good evening';
    }
  }

  // ----------------------------------------------------------
  // MESSAGES
  // ----------------------------------------------------------
  String get sendMessage => isSinhala ? 'පණිවිඩ යවන්න' : 'Send Message';
  String get newMessage => isSinhala ? 'නව පණිවිඩය' : 'New Message';
  String get messages => isSinhala ? 'පණිවිඩ' : 'Messages';
  String get recipient => isSinhala ? 'ලබන්නා' : 'Recipient';
  String get subject => isSinhala ? 'විෂය' : 'Subject';
  String get message => isSinhala ? 'පණිවිඩය' : 'Message';
  String get notificationPriority =>
      isSinhala ? 'දැනුම්දීම් ප්‍රමුඛතාවය' : 'Notification Priority';
  String get normalPriority => isSinhala ? 'සාමාන්‍ය' : 'Normal';
  String get urgentPriority => isSinhala ? 'හදිසි' : 'Urgent';
  String get reminderPriority => isSinhala ? 'මතක් කිරීම' : 'Reminder';
  String get sendMessageBtn => isSinhala ? 'පණිවිඩ යවන්න' : 'Send Message';
  String get noMessagesYet => isSinhala ? 'තවම පණිවිඩ නැත' : 'No messages yet';
  String get noMessagesDesc =>
      isSinhala ? 'ගුරුවරුන්ගෙන් පණිවිඩ මෙහි දිස්වේ' : 'Messages from teachers will appear here';
  String get close => isSinhala ? 'වසන්න' : 'Close';

  // ----------------------------------------------------------
  // PROGRESS
  // ----------------------------------------------------------
  String get postProgress => isSinhala ? 'ප්‍රගතිය පළ කරන්න' : 'Post Progress';
  String get postProgressReport =>
      isSinhala ? 'ප්‍රගති වාර්තාව පළ කරන්න' : 'Post Progress Report';
  String get studentProgress => isSinhala ? 'සිසු ප්‍රගතිය' : 'Student Progress';
  String get studentName => isSinhala ? 'සිසුවාගේ නම' : 'Student Name';
  String get subjectLabel => isSinhala ? 'විෂය' : 'Subject';
  String get term => isSinhala ? 'වාරය' : 'Term';
  String get grade => isSinhala ? 'ශ්‍රේණිය' : 'Grade';
  String get teacherComment => isSinhala ? 'ගුරු අදහස' : 'Teacher Comment';
  String get postReport =>
      isSinhala ? 'ප්‍රගති වාර්තාව පළ කරන්න' : 'Post Progress Report';
  String get teachersComment =>
      isSinhala ? 'ගුරුවරයාගේ අදහස' : "Teacher's Comment";
  String get noProgressYet =>
      isSinhala ? 'තවම ප්‍රගති වාර්තා නැත' : 'No progress reports yet';
  String get noProgressDesc => isSinhala
      ? 'ගුරුවරුන් පළ කළ ප්‍රගති වාර්තා මෙහි දිස්වේ'
      : 'Progress reports posted by teachers will appear here';

  // ----------------------------------------------------------
  // EVENTS
  // ----------------------------------------------------------
  String get createEvent => isSinhala ? 'සිදුවීමක් සාදන්න' : 'Create Event';
  String get events => isSinhala ? 'සිදුවීම්' : 'Events';
  String get upcomingEvents => isSinhala ? 'ඉදිරි සිදුවීම්' : 'Upcoming Events';
  String get pastEvents => isSinhala ? 'පසු සිදුවීම්' : 'Past Events';
  String get eventTitle => isSinhala ? 'සිදුවීමේ මාතෘකාව' : 'Event Title';
  String get description => isSinhala ? 'විස්තරය' : 'Description';
  String get location => isSinhala ? 'ස්ථානය' : 'Location';
  String get dateAndTime => isSinhala ? 'දිනය සහ වේලාව' : 'Date & Time';
  String get selectDate => isSinhala ? 'දිනය තෝරන්න' : 'Select date';
  String get selectTime => isSinhala ? 'වේලාව තෝරන්න' : 'Select time';
  String get createEventBtn => isSinhala ? 'සිදුවීම සාදන්න' : 'Create Event';
  String get confirmAttendance =>
      isSinhala ? 'පැමිණීම තහවුරු කරන්න' : 'Confirm Attendance';
  String get confirmed => isSinhala ? 'තහවුරු කළා' : 'Confirmed';
  String get ended => isSinhala ? 'අවසන් විය' : 'Ended';
  String get noEventsYet => isSinhala ? 'ඉදිරි සිදුවීම් නැත' : 'No upcoming events';
  String get noEventsDesc =>
      isSinhala ? 'පාසල් සිදුවීම් සහ රැස්වීම් මෙහි දිස්වේ' : 'School events and meetings will appear here';

  // ----------------------------------------------------------
  // CONCERNS
  // ----------------------------------------------------------
  String get submitConcern =>
      isSinhala ? 'පැමිණිල්ලක් ඉදිරිපත් කරන්න' : 'Submit A Concern';
  String get anonymousConcerns =>
      isSinhala ? 'නාමරහිත පැමිණිලි' : 'Anonymous Concerns';
  String get yourVoiceMatters =>
      isSinhala ? 'ඔබේ හඬ වැදගත්' : 'Your voice matters';
  String get concernPrivacyText => isSinhala
      ? 'EduLink නාමරහිතව සැලකිලිමත් බව බෙදාගැනීමට ආරක්ෂිත පරිසරයක් සපයයි. ඔබේ අනන්‍යතාව සම්පූර්ණයෙන් රහස්‍ය වේ.'
      : 'EduLink provides a secure environment to share concerns anonymously. Your identity remains strictly confidential.';
  String get concernDetails =>
      isSinhala ? 'පැමිණිල්ලේ විස්තර' : 'CONCERN DETAILS';
  String get submitReport =>
      isSinhala ? 'වාර්තාව ඉදිරිපත් කරන්න' : 'Submit Report';
  String get noConcernsYet =>
      isSinhala ? 'පැමිණිලි ඉදිරිපත් නොකළා' : 'No concerns submitted';
  String get noConcernsDesc => isSinhala
      ? 'දෙමාපියන්ගේ නාමරහිත පැමිණිලි මෙහි දිස්වේ'
      : 'Anonymous concerns from parents will appear here';
  String get anonymous => isSinhala ? 'නාමරහිත' : 'Anonymous';
  String get markReviewed => isSinhala ? 'සමාලෝචනය කළා' : 'Reviewed';
  String get markResolved => isSinhala ? 'විසඳා ගත්තා' : 'Resolved';
  String get cancel => isSinhala ? 'අවලංගු කරන්න' : 'Cancel';
  String get updateStatus =>
      isSinhala ? 'පැමිණිල්ලේ තත්ත්වය යාවත්කාලීන කරන්න' : 'Update Concern Status';

  // ----------------------------------------------------------
  // PROFILE
  // ----------------------------------------------------------
  String get profile => isSinhala ? 'පැතිකඩ' : 'Profile';
  String get language => isSinhala ? 'භාෂාව' : 'Language';
  String get selectLanguage => isSinhala ? 'භාෂාව තෝරන්න' : 'Select Language';
  String get english => isSinhala ? 'ඉංග්‍රීසි' : 'English';
  String get sinhala => isSinhala ? 'සිංහල' : 'Sinhala';
  String get submitAnonymousConcern => isSinhala
      ? 'නාමරහිත පැමිණිල්ලක් ඉදිරිපත් කරන්න'
      : 'Submit Anonymous Concern';

  // ----------------------------------------------------------
  // CONNECTING TAGLINE
  // ----------------------------------------------------------
  String get connecting =>
      isSinhala ? 'සම්බන්ධ වන්න. සහභාගි වන්න. ඉගෙන ගන්න.' : 'CONNECT. ENGAGE. LEARN.';
}