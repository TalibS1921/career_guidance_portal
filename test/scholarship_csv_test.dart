import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:career_guidance_portal/services/scholarship_csv.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('bundled scholarships.csv contains all 18 source records', () async {
    final contents = await rootBundle.loadString('scholarships.csv');
    final scholarships = parseScholarshipsCsv(contents);

    expect(scholarships, hasLength(18));
    expect(
      scholarships.first['name'],
      'Maharashtra Post-Matric Scholarship Schemes',
    );
    expect(scholarships.last['name'], 'National Scholarship Portal Schemes');
  });

  test('parses scholarship CSV fields and numeric amounts', () {
    final scholarships = parseScholarshipsCsv(
      'name,provider,amount,isActive,applicationUrl\n'
      '"Merit, Award",Council,1250,true,https://example.org/apply\n',
    );

    expect(scholarships, hasLength(1));
    expect(scholarships.single['name'], 'Merit, Award');
    expect(scholarships.single['amount'], 1250);
    expect(scholarships.single['isActive'], isTrue);
    expect(scholarships.single['applicationUrl'], 'https://example.org/apply');
    expect(scholarships.single['verified'], isFalse);
  });

  test('rejects rows with invalid amounts and missing names', () {
    expect(
      () => parseScholarshipsCsv('name,amount\nGrant,unknown\n'),
      throwsFormatException,
    );
    expect(
      () => parseScholarshipsCsv('provider\nCouncil\n'),
      throwsFormatException,
    );
  });

  test('builds stable, case-insensitive Firestore document ids', () {
    expect(scholarshipCsvDocumentId('Merit Award'), 'csv_merit%20award');
    expect(
      scholarshipCsvDocumentId('Merit Award'),
      scholarshipCsvDocumentId('merit award'),
    );
  });
}
