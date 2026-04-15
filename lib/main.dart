import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'providers/auth_provider.dart';
import 'providers/message_provider.dart';
import 'providers/progress_provider.dart';
import 'providers/event_provider.dart';
import 'providers/concern_provider.dart';
import 'providers/language_provider.dart';
import 'services/notification_service.dart';
import 'features/splash/splash_screen.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/register_screen.dart';
import 'features/teacher/teacher_dashboard.dart';
import 'features/parent/parent_dashboard.dart';

// ============================================================
// MAIN — Updated with LanguageProvider
// ============================================================

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final notificationService = NotificationService();
  await notificationService.initialize();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  // Load saved language before running app
  final languageProvider = LanguageProvider();
  await languageProvider.loadSavedLanguage();

  runApp(EduLinkApp(languageProvider: languageProvider));
}

class EduLinkApp extends StatelessWidget {
  final LanguageProvider languageProvider;

  const EduLinkApp({super.key, required this.languageProvider});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => MessageProvider()),
        ChangeNotifierProvider(create: (_) => ProgressProvider()),
        ChangeNotifierProvider(create: (_) => EventProvider()),
        ChangeNotifierProvider(create: (_) => ConcernProvider()),
        // Language provider pre-loaded with saved preference
        ChangeNotifierProvider.value(value: languageProvider),
      ],
      child: Consumer<LanguageProvider>(
        // Rebuild MaterialApp when locale changes
        builder: (context, langProvider, _) {
          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,

            // Active locale from LanguageProvider
            locale: langProvider.locale,

            // Multi-language support
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('en', ''),
              Locale('si', ''),
            ],

            home: const SplashScreen(),
            routes: {
              AppConstants.routeLogin: (context) =>
                  const LoginScreen(),
              AppConstants.routeRegister: (context) =>
                  const RegisterScreen(),
              AppConstants.routeTeacherDashboard: (context) =>
                  const TeacherDashboard(),
              AppConstants.routeParentDashboard: (context) =>
                  const ParentDashboard(),
            },
          );
        },
      ),
    );
  }
}