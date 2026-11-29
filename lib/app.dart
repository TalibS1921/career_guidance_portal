import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'screens/auth_screen.dart';
import 'screens/student_home.dart';
import 'screens/admin_home.dart';

class CareerGuidanceApp extends StatelessWidget {
  const CareerGuidanceApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Career Guidance Portal',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1769AA)), useMaterial3: true, scaffoldBackgroundColor: const Color(0xFFF6F8FC)),
    home: const SessionGate(),
  );
}

class SessionGate extends StatelessWidget {
  const SessionGate({super.key});
  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
    stream: FirebaseAuth.instance.authStateChanges(),
    builder: (context, auth) {
      if (auth.connectionState == ConnectionState.waiting) return const _LoadingScreen();
      final user = auth.data;
      if (user == null) return const AuthScreen();
      return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots(),
        builder: (context, profile) {
          if (profile.connectionState == ConnectionState.waiting || (profile.hasData && !profile.data!.exists)) return const _LoadingScreen();
          if (profile.hasError || !profile.hasData) {
            return _MissingProfileScreen(message: 'We could not load your profile. Please check your connection and sign in again.');
          }
          final role = profile.data!.data()?['role'] ?? 'student';
          if (role == 'admin') return const AdminHome();
          return const StudentHome();
        },
      );
    },
  );
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: CircularProgressIndicator()));
}
class _MissingProfileScreen extends StatelessWidget {
  final String message;
  const _MissingProfileScreen({required this.message});
  @override
  Widget build(BuildContext context) => Scaffold(body: Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [Text(message, textAlign: TextAlign.center), const SizedBox(height: 12), FilledButton(onPressed: () => FirebaseAuth.instance.signOut(), child: const Text('Sign out'))]))));
}
