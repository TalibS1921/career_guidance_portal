import 'package:cloud_firestore/cloud_firestore.dart';

class PortalRecord {
  final String id;
  final String type;
  final Map<String, dynamic> data;
  const PortalRecord({required this.id, required this.type, required this.data});
  String get title => (data['name'] ?? data['title'] ?? data['careerName'] ?? data['courseName'] ?? 'Untitled').toString();
  factory PortalRecord.fromDoc(String type, QueryDocumentSnapshot<Map<String, dynamic>> doc) => PortalRecord(id: doc.id, type: type, data: doc.data());
}
