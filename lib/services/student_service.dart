import 'package:cloud_firestore/cloud_firestore.dart';

class StudentService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  Future<void> saveStudentProfile({
    required String userId,
    required String name,
    required String email,
    required String educationLevel,
    required double percentage,
    required List<String> interests,
    required List<String> skills,
    required String preferredLocation,
  }) async {
    await _firestore
        .collection('student_profiles')
        .doc(userId)
        .set({
      'userId': userId,
      'name': name.trim(),
      'email': email.trim(),
      'educationLevel': educationLevel,
      'percentage': percentage,
      'interests': interests,
      'skills': skills,
      'preferredLocation': preferredLocation,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<DocumentSnapshot<Map<String, dynamic>>>
      getStudentProfile(String userId) async {
    return await _firestore
        .collection('student_profiles')
        .doc(userId)
        .get();
  }
}