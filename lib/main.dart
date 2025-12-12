// ignore_for_file: equal_keys_in_map

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:furniture/firebase_options.dart';
import 'package:furniture/screens/cart_screen.dart';
import 'package:furniture/screens/payment_screen.dart';
import 'package:furniture/screens/profile_screen.dart';
import 'app_routes.dart';
import 'screens/home_screen.dart';
import 'authenticate/login_screen.dart';
import 'authenticate/signup_screen.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    // Initialize Firebase
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    // Enable Firestore offline persistence to improve performance
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
    );
    // Note: Firestore debug logging suppression (setLoggingEnabled) is not available in cloud_firestore.
    // To reduce @firebase/firestore: logs, filter them in your IDE/console (e.g., exclude 'firestore' in VS Code).
    // Use .distinct() in StreamBuilder (CartScreen) to minimize unnecessary Firestore updates.
    print('Firebase initialized successfully');
  } catch (e) {
    print('Failed to initialize Firebase: $e');
    rethrow;
  }
  runApp(const FurnitureApp());
}

class FurnitureApp extends StatelessWidget {
  const FurnitureApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Furniture Store',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Scaffold(
              body: Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppTheme.lightTheme.primaryColor,
                  ),
                ),
              ),
            );
          }
          if (snapshot.hasError) {
            return Scaffold(
              body: Center(
                child: Text(
                  'Error: ${snapshot.error}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            );
          }
          return snapshot.hasData ? HomeScreen() : const LoginScreen();
        },
      ),
      routes: {
        AppRoutes.login: (context) => const LoginScreen(),
        AppRoutes.signup: (context) => const SignupScreen(),
        AppRoutes.home: (context) => HomeScreen(),
        AppRoutes.cart: (context) => const CartScreen(),
        AppRoutes.profile: (context) => const ProfileScreen(),
        AppRoutes.payment: (context) => const PaymentScreen(),
      },
    );
  }
}
