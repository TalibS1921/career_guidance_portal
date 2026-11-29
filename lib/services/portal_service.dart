import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/portal_record.dart';

class PortalService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  String get uid => FirebaseAuth.instance.currentUser!.uid;

  Future<Map<String, dynamic>> getMyProfile() async {
    final snap = await _db.collection('users').doc(uid).get();
    return snap.data() ?? {};
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> profileStream() =>
      _db.collection('users').doc(uid).snapshots();

  Future<void> saveProfile(Map<String, dynamic> profile) async {
    await _db.collection('users').doc(uid).set(
        {...profile, 'updatedAt': FieldValue.serverTimestamp()},
        SetOptions(merge: true));
  }

  Stream<List<PortalRecord>> records(String type) => _db
      .collection(type)
      .snapshots()
      .map((s) => s.docs.map((d) => PortalRecord.fromDoc(type, d)).toList());

  Future<List<PortalRecord>> getRecords(String type) async {
    final snap = await _db.collection(type).get();
    return snap.docs.map((d) => PortalRecord.fromDoc(type, d)).toList();
  }

  Future<void> saveRecord(String type,
      {String? id, required Map<String, dynamic> data}) async {
    final collection = _db.collection(type);
    if (id == null || id.isEmpty) {
      await collection.add({
        ...data,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp()
      });
    } else {
      await collection.doc(id).set(
          {...data, 'updatedAt': FieldValue.serverTimestamp()},
          SetOptions(merge: true));
    }
  }

  Future<void> deleteRecord(String type, String id) =>
      _db.collection(type).doc(id).delete();

  Stream<List<Map<String, dynamic>>> favourites() => _db
      .collection('favourites')
      .where('userId', isEqualTo: uid)
      .snapshots()
      .map((s) => s.docs.map((d) => {'id': d.id, ...d.data()}).toList());

  Future<void> saveFavourite(
      {required String recordType,
      required String recordId,
      required String title}) async {
    final safeId = Uri.encodeComponent('$uid|$recordType|$recordId');
    await _db.collection('favourites').doc(safeId).set({
      'userId': uid,
      'recordType': recordType,
      'recordId': recordId,
      'title': title,
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> removeFavourite(String favouriteId) =>
      _db.collection('favourites').doc(favouriteId).delete();

  Stream<QuerySnapshot<Map<String, dynamic>>> careerPlanStream() =>
      _db.collection('careerPlans').where('userId', isEqualTo: uid).snapshots();

  Future<void> addCareerPlan(String title, List<String> steps) async {
    await _db.collection('careerPlans').add({
      'userId': uid,
      'title': title,
      'steps': steps.map((s) => {'title': s, 'done': false}).toList(),
      'createdAt': FieldValue.serverTimestamp()
    });
  }

  Future<void> updatePlanStep(
      String planId, List<Map<String, dynamic>> steps) async {
    await _db.collection('careerPlans').doc(planId).update({'steps': steps});
  }

  Future<void> deletePlan(String planId) =>
      _db.collection('careerPlans').doc(planId).delete();
}
