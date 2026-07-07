// lib/main.dart

import 'package:firebase_auth/firebase_auth.dart'; 
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
// 🟢 IMEREKEBISHWA: Jina sahihi lisilo na typo
import 'package:flutter_localizations/flutter_localizations.dart'; 

import 'core/theme/app_theme.dart';
import 'firebase_options.dart';
import 'screens/auth/welcome_screen.dart'; 
import 'screens/home/home_screen.dart'; 

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  runApp(const MussaCakeApp());
}

class MussaCakeApp extends StatelessWidget {
  const MussaCakeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mussa Cake',
      theme: AppTheme.lightTheme,
      
      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'), 
        Locale('sw'), 
      ],
      locale: const Locale('en'), 
      
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(), 
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            );
          }
          
          if (snapshot.hasData && snapshot.data != null) {
            return const HomeScreen(); 
          }
          
          return const WelcomeScreen();
        },
      ), 
    );
  }
}