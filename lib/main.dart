import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:hack4delhi/features/auth/viewmodels/auth_view_model.dart';
import 'package:hack4delhi/features/auth/views/login_view.dart';
import 'package:hack4delhi/features/dashboard/viewmodels/dashboard_view_model.dart';
import 'package:hack4delhi/features/map/viewmodels/pollution_map_viewmodel.dart';
import 'package:hack4delhi/features/recommendations/viewmodels/ai_view_model.dart';
import 'package:hack4delhi/firebase_options.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => DashboardViewModel()),
        ChangeNotifierProvider(create: (_) => GeminiAIViewModel()),
        ChangeNotifierProvider(create: (_) => PollutionMapViewModel()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hack4Delhi - Air Quality Monitor',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const LoginView(),
    );
  }
}