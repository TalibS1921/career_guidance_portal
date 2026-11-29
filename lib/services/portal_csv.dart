import 'package:csv/csv.dart';

List<Map<String, dynamic>> parsePortalCsv(String type, String contents) {
  if (!const {'careers', 'colleges', 'courses'}.contains(type)) {
    throw ArgumentError.value(type, 'type', 'Unsupported portal CSV type');
  }

  final rows = csv.decode(contents);
  if (rows.isEmpty) return [];

  final headers = rows.first
      .map((value) => value.toString().trim())
      .toList(growable: false);
  if (!headers.contains('name')) {
    throw FormatException('${_label(type)} CSV must include a name column.');
  }

  return [
    for (final row in rows.skip(1))
      if (row.any((value) => value.toString().trim().isNotEmpty))
        _recordFromRow(type, headers, row),
  ];
}

Map<String, dynamic> _recordFromRow(
    String type, List<String> headers, List<dynamic> row) {
  final values = <String, String>{
    for (var index = 0; index < headers.length; index++)
      headers[index]: index < row.length ? row[index].toString().trim() : '',
  };
  final name = values['name'] ?? '';
  if (name.isEmpty) {
    throw FormatException('${_label(type)} CSV contains a row without a name.');
  }

  final educationLevel = values['educationLevel'] ?? '';
  final eligibleClass = values['eligibleClass'] ?? '';
  final streams = _splitList(values['stream'] ?? '');
  final description = values['description'] ?? '';
  final applicationUrl = values['applicationUrl'] ?? '';
  final common = <String, dynamic>{
    'name': name,
    'description': description,
    'eligibility': values['eligibility'] ?? '',
    'verified': false,
    'isActive': (values['isActive'] ?? '').toLowerCase() == 'true',
  };

  switch (type) {
    case 'careers':
      return {
        ...common,
        'category': values['stream'] ?? '',
        'educationLevels': _splitList('$educationLevel,$eligibleClass')
            .map((value) => value.toLowerCase())
            .toList(),
        'streams': _normalizedStreams(streams),
        'courses': <String>[],
        if (applicationUrl.isNotEmpty) 'website': applicationUrl,
        'provider': values['provider'] ?? '',
      };
    case 'courses':
      final duration = RegExp(r'Typical duration:\s*([^|]+)')
          .firstMatch(description)
          ?.group(1)
          ?.trim();
      return {
        ...common,
        'educationLevel':
            eligibleClass.isNotEmpty ? eligibleClass : educationLevel,
        'duration': duration ?? '',
        'streams': _normalizedStreams(streams),
        'fees': '',
        if (applicationUrl.isNotEmpty) 'website': applicationUrl,
        'provider': values['provider'] ?? '',
      };
    case 'colleges':
      final location = RegExp(r'Location:\s*([^|]+)')
          .firstMatch(description)
          ?.group(1)
          ?.trim();
      final region = RegExp(r'Region:\s*([^|]+)')
          .firstMatch(description)
          ?.group(1)
          ?.trim();
      return {
        ...common,
        'city': location ?? '',
        'address': region ?? '',
        'courses': streams,
        'provider': values['provider'] ?? '',
        'website': applicationUrl,
        'officialAdmissionUrl': applicationUrl,
      };
  }
  throw StateError('Unsupported portal CSV type: $type');
}

List<String> _splitList(String value) => value
    .split(RegExp(r'[,/]'))
    .map((item) => item.trim())
    .where((item) => item.isNotEmpty)
    .toList();

List<String> _normalizedStreams(List<String> streams) => streams
    .map((stream) =>
        stream.toLowerCase() == 'all' ? 'any' : stream.toLowerCase())
    .toList();

String _label(String type) => '${type[0].toUpperCase()}${type.substring(1)}';

String portalCsvDocumentId(String name) =>
    'csv_${Uri.encodeComponent(name.trim().toLowerCase())}';

String portalCsvExistingDocumentId(
    String name, Map<String, String> existingIdsByName) {
  final normalizedName = name.trim().toLowerCase();
  return existingIdsByName[normalizedName] ?? portalCsvDocumentId(name);
}
