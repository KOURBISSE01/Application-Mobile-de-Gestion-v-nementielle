// ============================================================
// main.dart — Point d'entrée de l'application
// Club Attendance — Gestion d'événements & QR Code
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'firebase_options.dart';
import 'core/constants/app_theme.dart';
import 'presentation/screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Mode explicite réservé à la recette locale ; aucune configuration de
  // production ni donnée réelle n'est utilisée dans ce mode.
  const localDemo = bool.fromEnvironment('FIREBASE_EMULATORS');
  const sharedDemo = bool.fromEnvironment('FIREBASE_RECETTE');
  const emulatorHost = String.fromEnvironment('FIREBASE_EMULATOR_HOST',
      defaultValue: '127.0.0.1');
  await Firebase.initializeApp(
    options: localDemo
        ? const FirebaseOptions(
            apiKey: 'demo-cjm-attendance',
            appId: '1:123456789:web:demo',
            messagingSenderId: '123456789',
            projectId: 'demo-cjm-attendance',
            authDomain: 'demo-cjm-attendance.firebaseapp.com',
          )
        : sharedDemo
            ? const FirebaseOptions(
                apiKey: 'AIzaSyBtTvjAEA8gXSVCjVqDcLFKALG_guSg8WI',
                appId: '1:609390357624:web:8071c512266fcf4f68918d',
                messagingSenderId: '609390357624',
                projectId: 'cjm-recette-sprint1-20261229',
                authDomain: 'cjm-recette-sprint1-20261229.firebaseapp.com',
              )
            : DefaultFirebaseOptions.currentPlatform,
  );
  if (localDemo) {
    await FirebaseAuth.instance.useAuthEmulator(emulatorHost, 9098);
    FirebaseFirestore.instance.useFirestoreEmulator(emulatorHost, 8088);
    FirebaseFirestore.instance.settings =
        const Settings(persistenceEnabled: false);
  }

  // Forcer l'orientation portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Style de la barre système
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  runApp(
    // ProviderScope est nécessaire pour Riverpod
    const ProviderScope(
      child: ClubAttendanceApp(),
    ),
  );
}

class ClubAttendanceApp extends StatelessWidget {
  const ClubAttendanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CJM_SCANN',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      home: const SplashScreen(),
    );
  }
}
