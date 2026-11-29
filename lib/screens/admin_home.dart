import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/portal_service.dart';
import '../services/portal_csv.dart';
import '../services/scholarship_csv.dart';
import '../services/sample_data.dart';

class AdminHome extends StatefulWidget {
  const AdminHome({super.key});
  @override
  State<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome> {
  final _service = PortalService();
  int _tab = 0;
  String _type = 'colleges';
  late final Map<String, Future<List<Map<String, dynamic>>>> _csvRecords = {
    for (final type in ['careers', 'colleges', 'courses', 'scholarships'])
      type: _loadCsvRecords(type),
  };
  final Map<String, String> _labels = const {
    'users': 'Students',
    'careers': 'Careers',
    'courses': 'Courses',
    'colleges': 'Colleges',
    'scholarships': 'Scholarships'
  };
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Admin Dashboard'), actions: [
          IconButton(
              tooltip: 'Sign out',
              onPressed: () => FirebaseAuth.instance.signOut(),
              icon: const Icon(Icons.logout))
        ]),
        body: _tab == 0 ? _overview() : _manager(),
        bottomNavigationBar: NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: (i) => setState(() => _tab = i),
            destinations: const [
              NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined), label: 'Overview'),
              NavigationDestination(
                  icon: Icon(Icons.edit_note), label: 'Manage records')
            ]),
      );

  Widget _overview() => ListView(padding: const EdgeInsets.all(16), children: [
        Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
                color: const Color(0xFF1769AA),
                borderRadius: BorderRadius.circular(18)),
            child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Welcome, Administrator',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 23,
                          fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Text(
                      'Maintain reliable career, course, college, and scholarship information for students.',
                      style: TextStyle(color: Colors.white))
                ])),
        const SizedBox(height: 12),
        GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            childAspectRatio: 1.5,
            children: _labels.entries
                .map((e) => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: FirebaseFirestore.instance
                        .collection(e.key)
                        .snapshots(),
                    builder: (context, snap) => Card(
                        child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(_icon(e.key),
                                      color: const Color(0xFF1769AA), size: 27),
                                  const SizedBox(height: 8),
                                  Text(e.value),
                                  Text(
                                      snap.hasData
                                          ? '${snap.data!.docs.length} records'
                                          : 'Loading...',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 19))
                                ])))))
                .toList()),
        const SizedBox(height: 12),
        const Text('Administrator checklist',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const ListTile(
            leading: Icon(Icons.verified_outlined),
            title: Text('Verify college and course information'),
            subtitle: Text(
                'Check official sources and update the verification status.')),
        const ListTile(
            leading: Icon(Icons.update),
            title: Text('Keep deadlines and fees current'),
            subtitle:
                Text('Add the date and source when information is checked.')),
        const ListTile(
            leading: Icon(Icons.security_outlined),
            title: Text('Protect student information'),
            subtitle:
                Text('Only access student data required for the service.'))
      ]);

  Widget _manager() => Column(children: [
        Padding(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              Expanded(
                  child: DropdownButtonFormField<String>(
                      initialValue: _type,
                      decoration: const InputDecoration(
                          labelText: 'Manage section',
                          border: OutlineInputBorder()),
                      items: _labels.entries
                          .map((e) => DropdownMenuItem(
                              value: e.key, child: Text(e.value)))
                          .toList(),
                      onChanged: (v) =>
                          setState(() => _type = v ?? 'colleges'))),
              if (_csvRecords.containsKey(_type)) ...[
                const SizedBox(width: 4),
                IconButton(
                    tooltip: 'Import ${_csvFilename(_type)} into Firestore',
                    onPressed: () => _importCsvRecords(_type),
                    icon: const Icon(Icons.file_upload_outlined))
              ],
              if (_type != 'users') ...[
                const SizedBox(width: 4),
                FilledButton.icon(
                    onPressed: () => _editRecord(),
                    icon: const Icon(Icons.add),
                    label: const Text('Add'))
              ]
            ])),
        Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream:
                    FirebaseFirestore.instance.collection(_type).snapshots(),
                builder: (context, snap) {
                  if (snap.hasError) {
                    return Center(
                        child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Text(
                                _type == 'users'
                                    ? 'Could not load student accounts. Publish firestore.rules for the connected Firebase project and verify your users document has role "admin".\n${snap.error}'
                                    : 'Could not load records. Check Firestore rules.\n${snap.error}')));
                  }
                  if (!snap.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final docs = snap.data!.docs;
                  final visibleDocs = _type == 'users'
                      ? docs.where((doc) {
                          final role = doc.data()['role']?.toString();
                          return role == null || role == 'student';
                        }).toList()
                      : docs;
                  if (_type == 'users') {
                    visibleDocs.sort((a, b) =>
                        (a.data()['name'] ?? a.data()['email'] ?? a.id)
                            .toString()
                            .toLowerCase()
                            .compareTo(
                                (b.data()['name'] ?? b.data()['email'] ?? b.id)
                                    .toString()
                                    .toLowerCase()));
                  }
                  if (visibleDocs.isEmpty &&
                      docs.isEmpty &&
                      _csvRecords.containsKey(_type)) {
                    return _csvFallback(_type);
                  }
                  if (visibleDocs.isEmpty) {
                    return Center(
                        child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.library_add_outlined,
                                      size: 42),
                                  const SizedBox(height: 10),
                                  Text(_type == 'users'
                                      ? 'No student accounts found.'
                                      : 'No ${_labels[_type]!.toLowerCase()} found.'),
                                  if (_type != 'users') ...[
                                    const SizedBox(height: 8),
                                    const Text(
                                        'Use Add to create your first database record. Sample records are shown to students as demo content until real records are added.',
                                        textAlign: TextAlign.center),
                                    const SizedBox(height: 12),
                                    FilledButton.icon(
                                        onPressed: () => _seedSamples(),
                                        icon: const Icon(Icons.auto_fix_high),
                                        label: const Text('Add sample records'))
                                  ]
                                ])));
                  }
                  return ListView(
                      padding: const EdgeInsets.all(8),
                      children: visibleDocs.map((doc) {
                        final d = doc.data();
                        final title = (d['name'] ??
                                d['title'] ??
                                d['careerName'] ??
                                d['courseName'] ??
                                d['email'] ??
                                'Student ${doc.id}')
                            .toString();
                        if (_type == 'users') {
                          final educationLevel =
                              (d['educationLevel'] ?? '').toString().trim();
                          final stream = (d['stream'] ?? '').toString().trim();
                          final percentage = d['percentage'];
                          final location =
                              (d['preferredLocation'] ?? '').toString().trim();
                          final profileSummary = [
                            if (educationLevel.isNotEmpty)
                              'Education: $educationLevel',
                            if (stream.isNotEmpty) 'Stream: $stream',
                            if (percentage != null) 'Marks: $percentage%',
                            if (location.isNotEmpty) 'Location: $location',
                            'Profile: ${d['profileComplete'] == true ? 'Complete' : 'Incomplete'}',
                          ].join(' • ');
                          return Card(
                              child: ListTile(
                            leading: const Icon(Icons.person_outline),
                            title: Text(title),
                            subtitle: Text([
                              'Email: ${d['email'] ?? 'Not provided'}',
                              profileSummary,
                            ].where((line) => line.isNotEmpty).join('\n')),
                          ));
                        }
                        return Card(
                            child: ListTile(
                                leading: Icon(_icon(_type)),
                                title: Text(title),
                                subtitle: Text(_subtitle(d)),
                                trailing: Wrap(spacing: 0, children: [
                                  IconButton(
                                      tooltip: 'Edit',
                                      onPressed: () =>
                                          _editRecord(id: doc.id, initial: d),
                                      icon: const Icon(Icons.edit_outlined)),
                                  IconButton(
                                      tooltip: 'Delete',
                                      onPressed: () =>
                                          _confirmDelete(doc.id, title),
                                      icon: const Icon(Icons.delete_outline))
                                ])));
                      }).toList());
                }))
      ]);

  Future<List<Map<String, dynamic>>> _loadCsvRecords(String type) => rootBundle
      .loadString(_csvFilename(type))
      .then((contents) => type == 'scholarships'
          ? parseScholarshipsCsv(contents)
          : parsePortalCsv(type, contents));

  String _csvFilename(String type) => const {
        'careers': 'career.csv',
        'colleges': 'college.csv',
        'courses': 'course.csv',
        'scholarships': 'scholarships.csv',
      }[type]!;

  Widget _csvFallback(String type) => FutureBuilder<List<Map<String, dynamic>>>(
        future: _csvRecords[type],
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
                child: Text(
                    'Could not load ${_csvFilename(type)}: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final records = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(8),
            children: [
              Card(
                child: ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: Text(
                      '${records.length} ${_labels[type]!.toLowerCase()} from ${_csvFilename(type)}'),
                  subtitle: const Text(
                      'Import them to Firestore to edit or manage these records.'),
                  trailing: IconButton(
                    tooltip: 'Import ${_csvFilename(type)} into Firestore',
                    onPressed: () => _importCsvRecords(type),
                    icon: const Icon(Icons.file_upload_outlined),
                  ),
                ),
              ),
              for (final data in records)
                Card(
                  child: ListTile(
                    leading: Icon(_icon(type)),
                    title: Text(data['name'].toString()),
                    subtitle: Text(_subtitle(data)),
                  ),
                ),
            ],
          );
        },
      );

  Future<void> _importCsvRecords(String type) async {
    try {
      final records = await _csvRecords[type]!;
      final filename = _csvFilename(type);
      final collection = FirebaseFirestore.instance.collection(type);
      final existing = await collection.get();
      final idsByName = <String, String>{};
      for (final doc in existing.docs) {
        final name = (doc.data()['name'] ?? '').toString().trim().toLowerCase();
        if (name.isNotEmpty) idsByName.putIfAbsent(name, () => doc.id);
      }

      final batch = FirebaseFirestore.instance.batch();
      for (final record in records) {
        final name = record['name'] as String;
        final id = portalCsvExistingDocumentId(name, idsByName);
        batch.set(
            collection.doc(id),
            {
              ...record,
              'importSource': filename,
              'importedAt': FieldValue.serverTimestamp(),
            },
            SetOptions(merge: true));
      }
      await batch.commit();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  'Imported ${records.length} ${_labels[type]!.toLowerCase()} into Firestore.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text('Could not import ${_labels[type]!.toLowerCase()}: $e')),
        );
      }
    }
  }

  Future<void> _seedSamples() async {
    final samples = switch (_type) {
      'careers' => sampleCareers,
      'courses' => sampleCourses,
      'colleges' => sampleColleges,
      _ => sampleScholarships
    };
    try {
      for (final sample in samples) {
        await _service.saveRecord(_type, data: {...sample, 'verified': false});
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(
                'Added ${samples.length} demo records. Please verify them before real use.')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Could not add records: $e')));
      }
    }
  }

  Future<void> _editRecord({String? id, Map<String, dynamic>? initial}) async {
    final fields = _fieldsFor(_type);
    final controllers = <String, TextEditingController>{};
    for (final f in fields) {
      final value = initial?[f];
      controllers[f] = TextEditingController(
          text: value is List ? value.join(', ') : (value ?? '').toString());
    }
    bool verified = initial?['verified'] == true;
    bool isActive = initial?['isActive'] != false;
    final formKey = GlobalKey<FormState>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: Text(id == null
              ? 'Add ${_labels[_type]!.substring(0, _labels[_type]!.length - 1)}'
              : 'Edit record'),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final f in fields)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: TextFormField(
                          controller: controllers[f],
                          maxLines: ['description', 'eligibility'].contains(f)
                              ? 3
                              : 1,
                          decoration: InputDecoration(
                              labelText: _pretty(f),
                              border: const OutlineInputBorder()),
                          validator: (v) {
                            if (['name', 'title', 'careerName', 'courseName']
                                    .contains(f) &&
                                (v == null || v.trim().isEmpty)) {
                              return 'This field is required';
                            }
                            if (f == 'amount' &&
                                v != null &&
                                v.trim().isNotEmpty &&
                                num.tryParse(v.trim()) == null) {
                              return 'Enter a valid amount';
                            }
                            return null;
                          },
                        ),
                      ),
                    CheckboxListTile(
                      value: verified,
                      onChanged: (v) => setD(() => verified = v ?? false),
                      title: const Text(
                          'Information verified against an official source?'),
                      contentPadding: EdgeInsets.zero,
                    ),
                    if (_type == 'scholarships')
                      CheckboxListTile(
                        value: isActive,
                        onChanged: (v) => setD(() => isActive = v ?? false),
                        title: const Text('Scholarship is active'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    const Text(
                        'For list fields, separate items with commas. Do not enter unverified fees or eligibility as confirmed facts.',
                        style: TextStyle(fontSize: 12, color: Colors.black54)),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel')),
            FilledButton(
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    Navigator.pop(ctx, true);
                  }
                },
                child: const Text('Save')),
          ],
        ),
      ),
    );
    if (ok == true) {
      final data = <String, dynamic>{};
      for (final f in fields) {
        final text = controllers[f]!.text.trim();
        if ([
          'courses',
          'interests',
          'hobbies',
          'skills',
          'subjects',
          'educationLevels',
          'streams'
        ].contains(f)) {
          data[f] = text
              .split(',')
              .map((e) => e.trim())
              .where((e) => e.isNotEmpty)
              .toList();
        } else if (f == 'amount') {
          data[f] = text.isEmpty ? null : num.tryParse(text);
        } else {
          data[f] = text;
        }
      }
      data['verified'] = verified;
      if (_type == 'scholarships') {
        data['isActive'] = isActive;
      }
      data['lastVerifiedAt'] = verified ? FieldValue.serverTimestamp() : null;
      await _service.saveRecord(_type, id: id, data: data);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Record saved.')));
      }
    }
    for (final c in controllers.values) {
      c.dispose();
    }
  }

  Future<void> _confirmDelete(String id, String title) async {
    final yes = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
                title: const Text('Delete record?'),
                content: Text('Delete "$title"? This action cannot be undone.'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Cancel')),
                  FilledButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Delete'))
                ]));
    if (yes == true) await _service.deleteRecord(_type, id);
  }

  List<String> _fieldsFor(String type) => switch (type) {
        'careers' => [
            'name',
            'provider',
            'category',
            'description',
            'educationLevels',
            'streams',
            'interests',
            'hobbies',
            'skills',
            'subjects',
            'courses',
            'eligibility',
            'website'
          ],
        'courses' => [
            'name',
            'provider',
            'educationLevel',
            'duration',
            'streams',
            'description',
            'eligibility',
            'fees',
            'careers',
            'website'
          ],
        'colleges' => [
            'name',
            'provider',
            'city',
            'address',
            'courses',
            'collegeType',
            'website',
            'description',
            'fees',
            'eligibility',
            'officialAdmissionUrl'
          ],
        'scholarships' => [
            'name',
            'provider',
            'description',
            'educationLevel',
            'eligibleClass',
            'stream',
            'amount',
            'eligibility',
            'deadline',
            'applicationUrl'
          ],
        _ => [
            'name',
            'provider',
            'eligibility',
            'deadline',
            'website',
            'description',
            'documents',
            'officialSource'
          ],
      };
  String _subtitle(Map<String, dynamic> d) {
    final metadata = [
      d['city'],
      d['address'],
      d['category'],
      d['provider'],
      d['educationLevel'],
      d['eligibleClass'],
      d['stream'],
      if (d['streams'] is Iterable) (d['streams'] as Iterable).join(', '),
      if (d['courses'] is Iterable) (d['courses'] as Iterable).join(', '),
      if ((d['website'] ?? '').toString().isNotEmpty)
        'Website: ${d['website']}',
      d['amount'] == null ? null : 'Amount: ${d['amount']}',
      d['isActive'] == null
          ? null
          : (d['isActive'] == true ? 'Active' : 'Inactive'),
      d['verified'] == true ? 'Verified' : 'Needs verification'
    ].where((e) => e != null && e.toString().isNotEmpty).join(' • ');
    return [
      if (metadata.isNotEmpty) metadata,
      if ((d['description'] ?? '').toString().isNotEmpty)
        d['description'].toString(),
      if ((d['eligibility'] ?? '').toString().isNotEmpty)
        'Eligibility: ${d['eligibility']}',
      if ((d['deadline'] ?? '').toString().isNotEmpty)
        'Deadline: ${d['deadline']}',
      if ((d['applicationUrl'] ?? '').toString().isNotEmpty)
        'Application: ${d['applicationUrl']}',
    ].where((line) => line.isNotEmpty).join('\n');
  }

  String _pretty(String s) => s
      .replaceAllMapped(RegExp(r'([A-Z])'), (m) => ' ${m[1]}')
      .replaceAll('_', ' ')
      .split(' ')
      .map((x) => x.isEmpty ? x : '${x[0].toUpperCase()}${x.substring(1)}')
      .join(' ');
  IconData _icon(String type) => switch (type) {
        'careers' => Icons.work_outline,
        'courses' => Icons.menu_book_outlined,
        'colleges' => Icons.location_city_outlined,
        _ => Icons.volunteer_activism_outlined
      };
}
