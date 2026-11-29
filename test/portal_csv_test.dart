import 'package:career_guidance_portal/services/portal_csv.dart';
import 'package:career_guidance_portal/services/bundled_portal_data.dart';
import 'package:career_guidance_portal/models/portal_record.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('bundled career, college, and course CSVs parse into portal records',
      () async {
    final careers =
        parsePortalCsv('careers', await rootBundle.loadString('career.csv'));
    final colleges =
        parsePortalCsv('colleges', await rootBundle.loadString('college.csv'));
    final courses =
        parsePortalCsv('courses', await rootBundle.loadString('course.csv'));

    expect(careers, hasLength(23));
    expect(colleges, hasLength(135));
    expect(courses, hasLength(93));
    expect(careers.first['educationLevels'], contains('after 10th'));
    expect(careers.first['streams'], contains('science'));
    expect(colleges.first['city'], 'Fort');
    expect(colleges.first['address'], 'Mumbai City');
    expect(colleges.first['courses'], contains('Science'));
    expect(courses.first['educationLevel'], 'After 12th');
    expect(courses.first['duration'], '3 or 4 years');
  });

  test('parses CSV quoting, row values, and required names', () {
    final records = parsePortalCsv(
      'courses',
      'name,description,educationLevel,eligibleClass,stream,isActive\n'
          '"Course, with comma","Typical duration: 4 years | More info",HSC,After 12th,"Arts, Science",true\n',
    );

    expect(records.single['name'], 'Course, with comma');
    expect(records.single['duration'], '4 years');
    expect(records.single['streams'], ['arts', 'science']);
    expect(records.single['isActive'], isTrue);
    expect(
      () => parsePortalCsv('careers', 'description\nNo name\n'),
      throwsFormatException,
    );
    expect(
      () => parsePortalCsv('courses', 'name\n\n'),
      returnsNormally,
    );
  });

  test('uses stable ids and reuses existing records by normalized name', () {
    expect(portalCsvDocumentId('Career Name'), 'csv_career%20name');
    expect(
      portalCsvExistingDocumentId(
        'Career Name ',
        {'career name': 'existing-record'},
      ),
      'existing-record',
    );
    expect(
      portalCsvExistingDocumentId('Career Name', {}),
      portalCsvDocumentId('Career Name'),
    );
  });

  test('loads bundled records and merges without duplicating Firestore names',
      () async {
    final bundled = await loadBundledPortalRecords('colleges');
    final existing = PortalRecord(
      id: 'firestore-college',
      type: 'colleges',
      data: {'name': bundled.first.title.toUpperCase()},
    );

    final merged = mergePortalRecordsWithBundled([existing], bundled);
    final uniqueBundledCount =
        mergePortalRecordsWithBundled([], bundled).length;

    expect(merged, hasLength(uniqueBundledCount));
    expect(merged.first.id, 'firestore-college');
    expect(
      merged.where(
        (record) => record.title.toLowerCase() == existing.title.toLowerCase(),
      ),
      hasLength(1),
    );
  });
}
