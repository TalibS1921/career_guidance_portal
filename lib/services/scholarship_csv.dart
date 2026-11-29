import 'package:csv/csv.dart';

List<Map<String, dynamic>> parseScholarshipsCsv(String contents) {
  final rows = csv.decode(contents);
  if (rows.isEmpty) return [];

  final headers = rows.first
      .map((value) => value.toString().trim())
      .toList(growable: false);
  if (!headers.contains('name')) {
    throw const FormatException('Scholarship CSV must include a name column.');
  }

  return [
    for (final row in rows.skip(1))
      if (row.any((value) => value.toString().trim().isNotEmpty))
        _scholarshipFromRow(headers, row),
  ];
}

Map<String, dynamic> _scholarshipFromRow(
    List<String> headers, List<dynamic> row) {
  final values = <String, String>{
    for (var index = 0; index < headers.length; index++)
      headers[index]: index < row.length ? row[index].toString().trim() : '',
  };
  final name = values['name'] ?? '';
  if (name.isEmpty) {
    throw const FormatException(
        'Scholarship CSV contains a row without a name.');
  }

  final amountValue = values['amount'] ?? '';
  final amount = amountValue.isEmpty ? null : num.tryParse(amountValue);
  if (amountValue.isNotEmpty && amount == null) {
    throw FormatException('Invalid scholarship amount for "$name".');
  }

  return {
    'name': name,
    'provider': values['provider'] ?? '',
    'description': values['description'] ?? '',
    'educationLevel': values['educationLevel'] ?? '',
    'eligibleClass': values['eligibleClass'] ?? '',
    'stream': (values['stream'] ?? '').isEmpty ? 'All' : values['stream'],
    'amount': amount,
    'eligibility': values['eligibility'] ?? '',
    'deadline': values['deadline'] ?? '',
    'applicationUrl': values['applicationUrl'] ?? '',
    'isActive': (values['isActive'] ?? '').toLowerCase() == 'true',
    'verified': false,
  };
}

String scholarshipCsvDocumentId(String name) =>
    'csv_${Uri.encodeComponent(name.trim().toLowerCase())}';
