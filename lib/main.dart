import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:quiz_app/Screens/wrapper_screen.dart';

import 'Screens/forgot_password_screen.dart';
import 'Screens/home_Screen.dart';
import 'Screens/login_screen.dart';
import 'Screens/setting_screen.dart';
import 'Screens/signup_screen.dart';
import 'Screens/splash_screen.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      initialRoute: '/',
      routes: {
        '/' : (_) => const LoginScreen(),
        '/wrapper' : (_) => const WrapperScreen(),
        '/login' : (_) => const LoginScreen(),
        '/signup' : (_) => const SignupScreen(),
        '/home' : (_) =>  HomeScreen(),
        '/forgot' : (_) => const ForgotPasswordScreen(),
        '/setting' : (_) => const SettingScreen(),
      },
    );
  }
}

