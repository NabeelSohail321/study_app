import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:study_app/providers/app_providers.dart';
import 'package:study_app/services/appTheme.dart';
import 'package:study_app/views/SplashScreen.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // await FilePicker.platform.clearTemporaryFiles();

  // ✅ Prevent Firebase from initializing twice (e.g. hot restart or web reload)
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    print('🔥 Firebase already initialized: $e');
  }


  runApp(
    MultiProvider(
      providers: appProviders,
      child:  MyApp(),
    ),
  );
}


class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
     return MaterialApp(
       debugShowCheckedModeBanner: false,
      title: 'Usama Patente Education',
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: ThemeMode.system, // This makes it follow system theme
      home: SplashScreen(),
    );
  }
}

