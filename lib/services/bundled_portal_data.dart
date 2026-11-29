import 'package:flutter/services.dart';

import '../models/portal_record.dart';
import 'portal_csv.dart';
import 'scholarship_csv.dart';

Future<List<PortalRecord>> loadBundledPortalRecords(String type) async {
  final filename = switch (type) {
    'careers' => 'career.csv',
    'colleges' => 'college.csv',
    'courses' => 'course.csv',
    'scholarships' => 'scholarships.csv',
    _ =>
      throw ArgumentError.value(type, 'type', 'Unsupported portal record type'),
  };
  final contents = await rootBundle.loadString(filename);
  final records = type == 'scholarships'
      ? parseScholarshipsCsv(contents)
      : parsePortalCsv(type, contents);

  return [
    for (final record in records)
      PortalRecord(
        id: type == 'scholarships'
            ? scholarshipCsvDocumentId(record['name'] as String)
            : portalCsvDocumentId(record['name'] as String),
        type: type,
        data: record,
      ),
  ];
}

List<PortalRecord> mergePortalRecordsWithBundled(
  List<PortalRecord> firestoreRecords,
  List<PortalRecord> bundledRecords,
) {
  final names = firestoreRecords
      .map((record) => record.title.trim().toLowerCase())
      .toSet();
  return [
    ...firestoreRecords,
    for (final record in bundledRecords)
      if (names.add(record.title.trim().toLowerCase())) record,
  ];
}
