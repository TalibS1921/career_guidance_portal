import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> registerStudent({required String name, required String email, required String password}) async {
    final credential = await _auth.createUserWithEmailAndPassword(email: email.trim(), password: password);
    await credential.user!.updateDisplayName(name.trim());
    await _db.collection('users').doc(credential.user!.uid).set({
      'name': name.trim(), 'email': email.trim(), 'role': 'student',
      'educationLevel': '', 'percentage': null, 'stream': '', 'subjects': <String>[],
      'interests': <String>[], 'hobbies': <String>[], 'skills': <String>[],
      'preferredLocation': 'Mumbai', 'profileComplete': false,
      'createdAt': FieldValue.serverTimestamp(), 'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<String> login({required String email, required String password, required String expectedRole}) async {
    final credential = await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
    final snap = await _db.collection('users').doc(credential.user!.uid).get();
    if (!snap.exists) {
      await _auth.signOut();
      throw FirebaseAuthException(code: 'profile-missing', message: 'Account profile is missing. Please contact support.');
    }
    final role = snap.data()?['role'] ?? 'student';
    if (role != expectedRole) {
      await _auth.signOut();
      throw FirebaseAuthException(code: 'wrong-role', message: expectedRole == 'admin' ? 'This account is not authorized as an administrator.' : 'Please use the Admin Login page for this account.');
    }
    return role.toString();
  }

  Future<void> resetPassword(String email) => _auth.sendPasswordResetEmail(email: email.trim());
  Future<void> signOut() => _auth.signOut();
}
