import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'services/auth_service.dart';
import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  // Try to restore JWT session in the background.
  unawaited(AuthService().tryRestoreSession());

  runApp(const EduSpaceApp());
}

class EduSpaceApp extends StatefulWidget {
  const EduSpaceApp({super.key});

  static final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);

  @override
  State<EduSpaceApp> createState() => _EduSpaceAppState();
}

class _EduSpaceAppState extends State<EduSpaceApp> {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: EduSpaceApp.themeNotifier,
      builder: (context, themeMode, _) {
        return MaterialApp(
          title: 'EduSpace',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeMode,
          home: const SplashScreen(),
        );
      },
    );
  }
}
