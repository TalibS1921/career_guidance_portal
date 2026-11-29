import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/portal_record.dart';
import '../services/bundled_portal_data.dart';
import '../services/portal_service.dart';
import '../services/recommendation_service.dart';
import '../services/sample_data.dart';

class StudentHome extends StatefulWidget {
  const StudentHome({super.key});
  @override
  State<StudentHome> createState() => _StudentHomeState();
}

class _StudentHomeState extends State<StudentHome> {
  final _service = PortalService();
  int _tab = 0;
  String _exploreType = 'colleges';
  @override
  Widget build(BuildContext context) {
    final pages = [
      _dashboard(),
      _recommendations(),
      _explore(),
      _saved(),
      _plans(),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Career Guidance Portal'), actions: [
        IconButton(
            tooltip: 'My profile',
            onPressed: _editProfile,
            icon: const Icon(Icons.account_circle_outlined)),
        IconButton(
            tooltip: 'Logout',
            onPressed: () => FirebaseAuth.instance.signOut(),
            icon: const Icon(Icons.logout))
      ]),
      body: pages[_tab],
      bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (i) => setState(() => _tab = i),
          destinations: const [
            NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Home'),
            NavigationDestination(
                icon: Icon(Icons.auto_awesome_outlined),
                selectedIcon: Icon(Icons.auto_awesome),
                label: 'Careers'),
            NavigationDestination(icon: Icon(Icons.search), label: 'Explore'),
            NavigationDestination(
                icon: Icon(Icons.bookmark_border),
                selectedIcon: Icon(Icons.bookmark),
                label: 'Saved'),
            NavigationDestination(
                icon: Icon(Icons.route_outlined),
                selectedIcon: Icon(Icons.route),
                label: 'My Plan')
          ]),
    );
  }

  Widget _dashboard() => StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: _service.profileStream(),
        builder: (context, snap) {
          if (!snap.hasData)
            return const Center(child: CircularProgressIndicator());
          final p = snap.data!.data() ?? {};
          final name = (p['name'] ??
                  FirebaseAuth.instance.currentUser?.displayName ??
                  'Student')
              .toString();
          final complete = p['profileComplete'] == true;
          final level = (p['educationLevel'] ?? '').toString();
          return ListView(padding: const EdgeInsets.all(16), children: [
            Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [Color(0xFF1769AA), Color(0xFF32A6A0)]),
                    borderRadius: BorderRadius.circular(22)),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Hello, $name!',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 25,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      const Text(
                          'Discover options, compare courses, and plan your next step.',
                          style: TextStyle(color: Colors.white)),
                      const SizedBox(height: 18),
                      FilledButton.tonalIcon(
                          onPressed: _editProfile,
                          icon: const Icon(Icons.person_outline),
                          label: Text(complete
                              ? 'Update my profile'
                              : 'Complete my profile'))
                    ])),
            const SizedBox(height: 12),
            Card(
                child: ListTile(
                    leading:
                        const CircleAvatar(child: Icon(Icons.school_outlined)),
                    title: Text(complete
                        ? 'Profile ready for recommendations'
                        : 'Complete your education profile'),
                    subtitle: Text(complete
                        ? 'Education level: $level'
                        : 'Add your marks, interests, hobbies, and skills.'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: _editProfile)),
            const SizedBox(height: 8),
            const Text('What would you like to do?',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
            GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                childAspectRatio: 1.25,
                children: [
                  _homeTile(Icons.auto_awesome, 'Career matches',
                      'Personalized pathways', () => setState(() => _tab = 1)),
                  _homeTile(Icons.menu_book_outlined, 'Explore courses',
                      'Compare study options', () {
                    setState(() {
                      _exploreType = 'courses';
                      _tab = 2;
                    });
                  }),
                  _homeTile(Icons.location_city_outlined, 'Find colleges',
                      'Search Mumbai and beyond', () {
                    setState(() {
                      _exploreType = 'colleges';
                      _tab = 2;
                    });
                  }),
                  _homeTile(Icons.volunteer_activism_outlined, 'Scholarships',
                      'Explore financial aid', () {
                    setState(() {
                      _exploreType = 'scholarships';
                      _tab = 2;
                    });
                  }),
                  _homeTile(Icons.work_outline, 'Career library',
                      'Explore different fields', () {
                    setState(() {
                      _exploreType = 'careers';
                      _tab = 2;
                    });
                  }),
                  _homeTile(Icons.route_outlined, 'My career plan',
                      'Track your next steps', () => setState(() => _tab = 4)),
                  _homeTile(Icons.quiz_outlined, 'Aptitude quiz',
                      'Explore your preferences', _aptitudeQuiz),
                  _homeTile(Icons.feedback_outlined, 'Feedback',
                      'Help us improve', _sendFeedback),
                ]),
            const Padding(
                padding: EdgeInsets.all(8),
                child: Text(
                    'Guidance is informational. Always verify current admission, fee, and scholarship requirements with official sources.',
                    style: TextStyle(color: Colors.black54, fontSize: 12))),
          ]);
        },
      );

  Future<void> _aptitudeQuiz() async {
    final questions = <Map<String, dynamic>>[
      {
        'q': 'Which activity sounds most interesting?',
        'options': [
          'Solving computer problems',
          'Managing money or a business',
          'Creating designs or videos',
          'Helping people learn or stay healthy'
        ],
        'tags': ['Technology', 'Business', 'Design', 'Healthcare']
      },
      {
        'q': 'Which task would you enjoy most?',
        'options': [
          'Finding a logical solution',
          'Planning a project or budget',
          'Making something creative',
          'Explaining something to others'
        ],
        'tags': [
          'Problem-solving',
          'Analytical thinking',
          'Creativity',
          'Communication'
        ]
      },
      {
        'q': 'Which school activity do you prefer?',
        'options': [
          'Computers and technology',
          'Business and numbers',
          'Art, writing, or media',
          'Science or community activities'
        ],
        'tags': ['Technology', 'Finance', 'Media', 'Science']
      },
      {
        'q': 'What kind of project would you choose?',
        'options': [
          'Build an app or website',
          'Plan a small business',
          'Design a poster or video',
          'Organise a learning or helping activity'
        ],
        'tags': ['Technology', 'Business', 'Design', 'Teaching']
      },
      {
        'q': 'Which strength sounds most like you?',
        'options': [
          'Logical thinking',
          'Organisation and leadership',
          'Imagination and visual ideas',
          'Listening and supporting people'
        ],
        'tags': ['Problem-solving', 'Leadership', 'Creativity', 'Communication']
      },
    ];
    final answers = List<int>.filled(questions.length, -1);
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: const Text('Career preference quiz'),
          content: SizedBox(
            width: 540,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                      'Choose the option that sounds most interesting to you. This is a reflection activity, not a scientific or diagnostic test.'),
                  const SizedBox(height: 12),
                  ...questions.asMap().entries.map((entry) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${entry.key + 1}. ${entry.value['q']}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                          RadioGroup<int>(
                            groupValue: answers[entry.key],
                            onChanged: (v) =>
                                setD(() => answers[entry.key] = v ?? 0),
                            child: Column(
                              children:
                                  List<String>.from(entry.value['options'])
                                      .asMap()
                                      .entries
                                      .map((opt) => RadioListTile<int>(
                                            dense: true,
                                            contentPadding: EdgeInsets.zero,
                                            value: opt.key,
                                            title: Text(opt.value),
                                          ))
                                      .toList(),
                            ),
                          ),
                          const Divider(),
                        ],
                      )),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel')),
            FilledButton(
                onPressed: answers.contains(-1)
                    ? null
                    : () => Navigator.pop(ctx, true),
                child: const Text('Show results')),
          ],
        ),
      ),
    );
    if (result != true) return;
    final profile = await _service.getMyProfile();
    final interests = Set<String>.from(
        (profile['interests'] as List? ?? []).map((e) => e.toString()));
    final skills = Set<String>.from(
        (profile['skills'] as List? ?? []).map((e) => e.toString()));
    for (var i = 0; i < answers.length; i++) {
      final tag = List<String>.from(questions[i]['tags'])[answers[i]];
      if ([
        'Technology',
        'Business',
        'Design',
        'Healthcare',
        'Finance',
        'Media',
        'Science',
        'Teaching'
      ].contains(tag)) interests.add(tag);
      if ([
        'Problem-solving',
        'Analytical thinking',
        'Creativity',
        'Communication',
        'Leadership'
      ].contains(tag)) skills.add(tag);
    }
    await _service.saveProfile({
      'interests': interests.toList(),
      'skills': skills.toList(),
      'aptitudeQuizCompleted': true
    });
    if (mounted)
      showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
                  title: const Text('Your preferences were saved'),
                  content: Text(
                      'Your selected preferences have been added to your profile. Explore the Careers tab to see updated suggestions. Your answers do not determine your future or guarantee a particular career outcome.'),
                  actions: [
                    FilledButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          setState(() => _tab = 1);
                        },
                        child: const Text('View career matches'))
                  ]));
  }

  Future<void> _sendFeedback() async {
    final controller = TextEditingController();
    int rating = 4;
    final sent = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: const Text('Feedback'),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('How useful is this portal?'),
                DropdownButtonFormField<int>(
                  initialValue: rating,
                  items: const [1, 2, 3, 4, 5]
                      .map((n) =>
                          DropdownMenuItem(value: n, child: Text('$n / 5')))
                      .toList(),
                  onChanged: (v) => setD(() => rating = v ?? 4),
                ),
                const SizedBox(height: 12),
                TextField(
                    controller: controller,
                    maxLines: 4,
                    decoration: const InputDecoration(
                        labelText: 'Comments (optional)',
                        border: OutlineInputBorder())),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel')),
            FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Send')),
          ],
        ),
      ),
    );
    if (sent == true) {
      await FirebaseFirestore.instance.collection('feedback').add({
        'userId': FirebaseAuth.instance.currentUser!.uid,
        'rating': rating,
        'comments': controller.text.trim(),
        'createdAt': FieldValue.serverTimestamp()
      });
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Thank you for your feedback.')));
    }
    controller.dispose();
  }

  Widget _homeTile(
          IconData icon, String title, String subtitle, VoidCallback onTap) =>
      Card(
          child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onTap,
              child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(icon, size: 28, color: const Color(0xFF1769AA)),
                        const SizedBox(height: 8),
                        Text(title,
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(subtitle,
                            style: const TextStyle(
                                fontSize: 12, color: Colors.black54))
                      ]))));

  Widget _recommendations() => FutureBuilder<List<dynamic>>(
        future: _loadRecommendationData(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting)
            return const Center(child: CircularProgressIndicator());
          if (snap.hasError) return _error(snap.error.toString());
          final profile = snap.data![0] as Map<String, dynamic>;
          final records = snap.data![1] as List<PortalRecord>;
          final source = records.map((r) => {'id': r.id, ...r.data}).toList();
          final matches = RecommendationService.recommend(
              profile: profile, careers: source);
          if (profile['profileComplete'] != true)
            return _emptyPrompt(
                'Complete your profile first',
                'Add your education level, marks, interests, hobbies, and skills to generate personalized matches.',
                _editProfile);
          if (matches.isEmpty)
            return _emptyPrompt(
                'No matches yet',
                'Explore all careers or update your interests and skills.',
                () => setState(() {
                      _exploreType = 'careers';
                      _tab = 2;
                    }));
          return ListView(padding: const EdgeInsets.all(12), children: [
            const Text('Recommended for you',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            const Text(
                'These rule-based matches are suggestions, not admission or employment guarantees.'),
            const SizedBox(height: 12),
            ...matches.take(5).map((m) => _recordCard(
                'careers',
                PortalRecord(
                    id: (m['id'] ?? '').toString(), type: 'careers', data: m),
                score: m['matchScore'] as int?,
                reason: m['matchReason']?.toString())),
            OutlinedButton.icon(
                onPressed: () => setState(() {
                      _exploreType = 'careers';
                      _tab = 2;
                    }),
                icon: const Icon(Icons.explore_outlined),
                label: const Text('Explore all career options'))
          ]);
        },
      );

  Future<List<dynamic>> _loadRecommendationData() async {
    final results = await Future.wait<dynamic>([
      _service.getMyProfile(),
      _getRecommendationCareers(),
    ]);
    return results;
  }

  Future<List<PortalRecord>> _getRecommendationCareers() async {
    final firestoreRecords = await _service.getRecords('careers');
    final bundledCareers = sampleCareers
        .map((data) => PortalRecord(
              id: (data['name'] ?? '').toString(),
              type: 'careers',
              data: data,
            ))
        .toList();
    return mergePortalRecordsWithBundled(firestoreRecords, bundledCareers);
  }

  Future<List<PortalRecord>> _getRecordsWithBundledData(String type) async {
    final results = await Future.wait<List<PortalRecord>>([
      _service.getRecords(type),
      loadBundledPortalRecords(type),
    ]);
    return mergePortalRecordsWithBundled(
      results[0],
      results[1],
    );
  }

  Widget _explore() => Column(children: [
        Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: DropdownButtonFormField<String>(
                initialValue: _exploreType,
                decoration: const InputDecoration(
                    labelText: 'Explore', border: OutlineInputBorder()),
                items: const [
                  DropdownMenuItem(value: 'careers', child: Text('Careers')),
                  DropdownMenuItem(value: 'courses', child: Text('Courses')),
                  DropdownMenuItem(value: 'colleges', child: Text('Colleges')),
                  DropdownMenuItem(
                      value: 'scholarships', child: Text('Scholarships'))
                ],
                onChanged: (v) =>
                    setState(() => _exploreType = v ?? 'colleges'))),
        if (_exploreType == 'courses')
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Align(
                  alignment: Alignment.centerRight,
                  child: OutlinedButton.icon(
                      onPressed: _compareCourses,
                      icon: const Icon(Icons.compare_arrows),
                      label: const Text('Compare courses')))),
        Expanded(
            child: _RecordList(
                type: _exploreType,
                service: _service,
                cardBuilder: _recordCard))
      ]);

  Future<void> _compareCourses() async {
    final courses = await _getRecordsWithBundledData('courses');
    if (!mounted) return;
    if (courses.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Add at least two course records to compare.')));
      return;
    }
    String first = courses.first.id;
    String second = courses[1].id;
    await showDialog<void>(
        context: context,
        builder: (ctx) => StatefulBuilder(builder: (ctx, setD) {
              final a = courses.firstWhere((c) => c.id == first,
                  orElse: () => courses.first);
              final b = courses.firstWhere((c) => c.id == second,
                  orElse: () => courses[1]);
              return AlertDialog(
                  title: const Text('Compare courses'),
                  content: SizedBox(
                      width: 600,
                      child: SingleChildScrollView(
                          child: Column(children: [
                        DropdownButtonFormField<String>(
                            initialValue: first,
                            decoration:
                                const InputDecoration(labelText: 'Course A'),
                            items: courses
                                .map((c) => DropdownMenuItem(
                                    value: c.id,
                                    child: Text(c.title,
                                        overflow: TextOverflow.ellipsis)))
                                .toList(),
                            onChanged: (v) => setD(() => first = v ?? first)),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<String>(
                            initialValue: second,
                            decoration:
                                const InputDecoration(labelText: 'Course B'),
                            items: courses
                                .map((c) => DropdownMenuItem(
                                    value: c.id,
                                    child: Text(c.title,
                                        overflow: TextOverflow.ellipsis)))
                                .toList(),
                            onChanged: (v) => setD(() => second = v ?? second)),
                        const Divider(height: 24),
                        for (final key in [
                          'educationLevel',
                          'duration',
                          'streams',
                          'eligibility',
                          'fees',
                          'description'
                        ])
                          Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                        child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                          Text(_pretty(key),
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.bold)),
                                          Text(_display(a.data[key]))
                                        ])),
                                    const SizedBox(width: 12),
                                    Expanded(
                                        child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                          Text(_pretty(key),
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.bold)),
                                          Text(_display(b.data[key]))
                                        ]))
                                  ]))
                      ]))),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Close'))
                  ]);
            }));
  }

  Widget _saved() => StreamBuilder<List<Map<String, dynamic>>>(
        stream: _service.favourites(),
        builder: (context, snap) {
          if (snap.hasError) {
            return _streamFailure(
              'Could not load saved items',
              snap.error,
            );
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final list = snap.data!;
          if (list.isEmpty) {
            return _emptyPrompt(
              'No saved items yet',
              'Save careers, courses, colleges, or scholarships to find them here.',
              () => setState(() => _tab = 2),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              const Text('My saved items',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              ...list.map((item) => Card(
                    child: ListTile(
                      leading: const Icon(Icons.bookmark),
                      title: Text((item['title'] ?? 'Saved item').toString()),
                      subtitle: Text((item['recordType'] ?? '').toString()),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () =>
                            _removeFavourite((item['id'] ?? '').toString()),
                      ),
                    ),
                  )),
            ],
          );
        },
      );

  Widget _plans() => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _service.careerPlanStream(),
        builder: (context, snap) {
          if (snap.hasError) {
            return _streamFailure(
              'Could not load your career plans',
              snap.error,
            );
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final plans = snap.data!.docs;
          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Row(children: [
                const Expanded(
                    child: Text('My career plan',
                        style: TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold))),
                FilledButton.icon(
                    onPressed: _newPlan,
                    icon: const Icon(Icons.add),
                    label: const Text('Create plan')),
              ]),
              const SizedBox(height: 8),
              if (plans.isEmpty)
                const Text(
                    'Create a plan for a career you want to explore. You can track each step as you complete it.'),
              ...plans.map((doc) {
                final data = doc.data();
                final steps = List<Map<String, dynamic>>.from(
                    (data['steps'] ?? [])
                        .map((e) => Map<String, dynamic>.from(e)));
                final done = steps.where((s) => s['done'] == true).length;
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Expanded(
                              child: Text(
                                  (data['title'] ?? 'Career plan').toString(),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 17))),
                          IconButton(
                              onPressed: () => _deletePlan(doc.id),
                              icon: const Icon(Icons.delete_outline)),
                        ]),
                        LinearProgressIndicator(
                            value: steps.isEmpty ? 0 : done / steps.length),
                        Text('$done of ${steps.length} steps complete'),
                        ...steps.asMap().entries.map((entry) =>
                            CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              value: entry.value['done'] == true,
                              title:
                                  Text((entry.value['title'] ?? '').toString()),
                              onChanged: (v) {
                                final updated = steps
                                    .map((e) => Map<String, dynamic>.from(e))
                                    .toList();
                                updated[entry.key]['done'] = v ?? false;
                                _updatePlanSteps(doc.id, updated);
                              },
                            )),
                      ],
                    ),
                  ),
                );
              }),
            ],
          );
        },
      );

  Future<void> _newPlan() async {
    final title = TextEditingController();
    final steps = TextEditingController(
        text:
            'Explore career options\nCompare courses\nShortlist colleges\nCheck eligibility and fees\nReview admission requirements');
    final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
                title: const Text('Create career plan'),
                content: SizedBox(
                    width: 420,
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      TextField(
                          controller: title,
                          decoration: const InputDecoration(
                              labelText: 'Career / plan title')),
                      const SizedBox(height: 12),
                      TextField(
                          controller: steps,
                          maxLines: 6,
                          decoration: const InputDecoration(
                              labelText: 'Steps (one per line)'))
                    ])),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Cancel')),
                  FilledButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Create'))
                ]));
    if (ok == true && title.text.trim().isNotEmpty) {
      try {
        await _service.addCareerPlan(
            title.text.trim(),
            steps.text
                .split('\n')
                .map((e) => e.trim())
                .where((e) => e.isNotEmpty)
                .toList());
      } catch (error) {
        _showActionError('Could not save your career plan', error);
      }
    }
    title.dispose();
    steps.dispose();
  }

  Future<void> _saveFavourite({
    required String recordType,
    required String recordId,
    required String title,
  }) async {
    try {
      await _service.saveFavourite(
        recordType: recordType,
        recordId: recordId,
        title: title,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Saved to your list.')),
        );
      }
    } catch (error) {
      _showActionError('Could not save this item', error);
    }
  }

  Future<void> _removeFavourite(String favouriteId) async {
    try {
      await _service.removeFavourite(favouriteId);
    } catch (error) {
      _showActionError('Could not remove this saved item', error);
    }
  }

  Future<void> _updatePlanSteps(
      String planId, List<Map<String, dynamic>> steps) async {
    try {
      await _service.updatePlanStep(planId, steps);
    } catch (error) {
      _showActionError('Could not update your career plan', error);
    }
  }

  Future<void> _deletePlan(String planId) async {
    try {
      await _service.deletePlan(planId);
    } catch (error) {
      _showActionError('Could not delete your career plan', error);
    }
  }

  Widget _streamFailure(String title, Object? error) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_outlined, size: 42),
              const SizedBox(height: 12),
              Text(title,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text(
                'Check your connection and Firebase sign-in permissions, then retry.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              SelectableText(error.toString(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12)),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => setState(() {}),
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );

  void _showActionError(String message, Object error) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$message: $error')),
    );
  }

  Future<void> _editProfile() async {
    final profile = await _service.getMyProfile();
    if (!mounted) return;
    final name =
        TextEditingController(text: (profile['name'] ?? '').toString());
    final marks =
        TextEditingController(text: profile['percentage']?.toString() ?? '');
    final location = TextEditingController(
        text: (profile['preferredLocation'] ?? 'Mumbai').toString());
    String level = (profile['educationLevel'] ?? 'SSC').toString();
    if (!['SSC', 'HSC'].contains(level)) level = 'SSC';
    String stream = (profile['stream'] ?? 'Commerce').toString();
    if (!['Science', 'Commerce', 'Arts', 'Other'].contains(stream))
      stream = 'Commerce';
    final interests = Set<String>.from(
        (profile['interests'] as List? ?? []).map((e) => e.toString()));
    final hobbies = Set<String>.from(
        (profile['hobbies'] as List? ?? []).map((e) => e.toString()));
    final skills = Set<String>.from(
        (profile['skills'] as List? ?? []).map((e) => e.toString()));
    final subjects = TextEditingController(
        text: ((profile['subjects'] as List? ?? []).join(', ')));
    const allInterests = [
      'Technology',
      'Business',
      'Finance',
      'Media',
      'Design',
      'Science',
      'Healthcare',
      'Teaching',
      'Law',
      'Creative arts',
      'Social work',
      'Marketing',
      'Communication',
      'Environment'
    ];
    const allHobbies = [
      'Reading',
      'Drawing',
      'Photography',
      'Gaming',
      'Writing',
      'Creating videos',
      'Working with computers',
      'Volunteering',
      'Organising'
    ];
    const allSkills = [
      'Communication',
      'Problem-solving',
      'Creativity',
      'Mathematics',
      'Analytical thinking',
      'Leadership',
      'Computer skills',
      'Research',
      'Attention to detail'
    ];
    final formKey = GlobalKey<FormState>();
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: const Text('Student profile'),
          content: SizedBox(
            width: 560,
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: name,
                      decoration: const InputDecoration(labelText: 'Full name'),
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'Enter your name'
                          : null,
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: level,
                      decoration:
                          const InputDecoration(labelText: 'Education level'),
                      items: const [
                        DropdownMenuItem(
                            value: 'SSC', child: Text('SSC Pass — after 10th')),
                        DropdownMenuItem(
                            value: 'HSC', child: Text('HSC Pass — after 12th')),
                      ],
                      onChanged: (v) => setD(() => level = v ?? 'SSC'),
                    ),
                    if (level == 'HSC')
                      DropdownButtonFormField<String>(
                        initialValue: stream,
                        decoration:
                            const InputDecoration(labelText: 'HSC stream'),
                        items: const [
                          DropdownMenuItem(
                              value: 'Science', child: Text('Science')),
                          DropdownMenuItem(
                              value: 'Commerce', child: Text('Commerce')),
                          DropdownMenuItem(
                              value: 'Arts', child: Text('Arts / Humanities')),
                          DropdownMenuItem(
                              value: 'Other', child: Text('Other')),
                        ],
                        onChanged: (v) => setD(() => stream = v ?? 'Commerce'),
                      ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: marks,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                          labelText: 'Percentage / marks percentage'),
                      validator: (v) {
                        final n = double.tryParse(v ?? '');
                        return n == null || n < 0 || n > 100
                            ? 'Enter a percentage from 0 to 100'
                            : null;
                      },
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                        controller: subjects,
                        decoration: const InputDecoration(
                            labelText: 'Subjects (comma separated)')),
                    const SizedBox(height: 12),
                    const Text('Interests',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    Wrap(
                      spacing: 4,
                      children: allInterests
                          .map((x) => FilterChip(
                                label: Text(x),
                                selected: interests.contains(x),
                                onSelected: (v) => setD(() =>
                                    v ? interests.add(x) : interests.remove(x)),
                              ))
                          .toList(),
                    ),
                    const SizedBox(height: 8),
                    const Text('Hobbies',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    Wrap(
                      spacing: 4,
                      children: allHobbies
                          .map((x) => FilterChip(
                                label: Text(x),
                                selected: hobbies.contains(x),
                                onSelected: (v) => setD(() =>
                                    v ? hobbies.add(x) : hobbies.remove(x)),
                              ))
                          .toList(),
                    ),
                    const SizedBox(height: 8),
                    const Text('Skills',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    Wrap(
                      spacing: 4,
                      children: allSkills
                          .map((x) => FilterChip(
                                label: Text(x),
                                selected: skills.contains(x),
                                onSelected: (v) => setD(
                                    () => v ? skills.add(x) : skills.remove(x)),
                              ))
                          .toList(),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                        controller: location,
                        decoration: const InputDecoration(
                            labelText: 'Preferred location')),
                    const SizedBox(height: 8),
                    const Text(
                        'Your profile is used to personalize suggestions. Recommendations are guidance only.',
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
                if (formKey.currentState!.validate()) Navigator.pop(ctx, true);
              },
              child: const Text('Save profile'),
            ),
          ],
        ),
      ),
    );
    if (saved == true) {
      await _service.saveProfile({
        'name': name.text.trim(),
        'educationLevel': level,
        'stream': level == 'HSC' ? stream : '',
        'percentage': double.parse(marks.text),
        'subjects': subjects.text
            .split(',')
            .map((e) => e.trim().toLowerCase())
            .where((e) => e.isNotEmpty)
            .toList(),
        'interests': interests.toList(),
        'hobbies': hobbies.toList(),
        'skills': skills.toList(),
        'preferredLocation': location.text.trim(),
        'profileComplete':
            interests.isNotEmpty && skills.isNotEmpty && hobbies.isNotEmpty
      });
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text(
                'Profile saved. Your recommendations are ready to review.')));
    }
  }

  Widget _recordCard(String type, PortalRecord r,
      {int? score, String? reason}) {
    return Card(
      child: InkWell(
        onTap: () => _showDetails(type, r),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(child: Icon(_iconFor(type))),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(r.title,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                        if (r.data['city'] != null)
                          Text(r.data['city'].toString(),
                              style: const TextStyle(color: Colors.black54)),
                        if (score != null)
                          Text('Match score: $score/100',
                              style: const TextStyle(
                                  color: Color(0xFF1769AA),
                                  fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Save item',
                    onPressed: () => _saveFavourite(
                      recordType: type,
                      recordId: r.id.isEmpty ? r.title : r.id,
                      title: r.title,
                    ),
                    icon: const Icon(Icons.bookmark_add_outlined),
                  ),
                ],
              ),
              if ((r.data['description'] ?? '').toString().isNotEmpty)
                Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(r.data['description'].toString(),
                        maxLines: 3, overflow: TextOverflow.ellipsis)),
              if (reason != null)
                Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(reason,
                        style: const TextStyle(
                            fontSize: 12, color: Colors.black54))),
              const Align(
                  alignment: Alignment.centerRight,
                  child: Text('View details →',
                      style: TextStyle(color: Color(0xFF1769AA)))),
            ],
          ),
        ),
      ),
    );
  }

  void _showDetails(String type, PortalRecord r) {
    final fields = <String, String>{
      'careers': 'Career details',
      'courses': 'Course details',
      'colleges': 'College details',
      'scholarships': 'Scholarship details',
    };
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(r.title,
                  style: const TextStyle(
                      fontSize: 23, fontWeight: FontWeight.bold)),
              Text(fields[type] ?? 'Details',
                  style: const TextStyle(color: Colors.black54)),
              const SizedBox(height: 12),
              ...r.data.entries
                  .where((e) => ![
                        'createdAt',
                        'updatedAt',
                        'matchScore',
                        'matchReason',
                        'id'
                      ].contains(e.key))
                  .map((e) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_pretty(e.key),
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            const SizedBox(height: 2),
                            SelectableText(_display(e.value)),
                          ],
                        ),
                      )),
              const SizedBox(height: 14),
              if ((r.data['website'] ?? '').toString().isNotEmpty)
                SelectableText('Official link: ${r.data['website']}'),
              if (r.data['verified'] == false)
                const Text(
                    'Verification status: Not yet verified. Check details on the official source.',
                    style: TextStyle(color: Colors.deepOrange)),
              FilledButton.icon(
                onPressed: () async {
                  Navigator.pop(ctx);
                  await _saveFavourite(
                    recordType: type,
                    recordId: r.id.isEmpty ? r.title : r.id,
                    title: r.title,
                  );
                },
                icon: const Icon(Icons.bookmark_add_outlined),
                label: const Text('Save to favourites'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _iconFor(String type) => switch (type) {
        'careers' => Icons.work_outline,
        'courses' => Icons.menu_book_outlined,
        'colleges' => Icons.location_city_outlined,
        'scholarships' => Icons.volunteer_activism_outlined,
        _ => Icons.info_outline
      };
  String _pretty(String s) => s
      .replaceAllMapped(RegExp(r'([A-Z])'), (m) => ' ${m[1]}')
      .replaceAll('_', ' ')
      .split(' ')
      .map((x) => x.isEmpty ? x : '${x[0].toUpperCase()}${x.substring(1)}')
      .join(' ');
  String _display(dynamic value) {
    if (value == null) return 'Not provided';
    if (value is List) return value.join(', ');
    return value.toString();
  }

  Widget _emptyPrompt(String title, String subtitle, VoidCallback action) =>
      Center(
          child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.explore_outlined,
                    size: 48, color: Color(0xFF1769AA)),
                const SizedBox(height: 12),
                Text(title,
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(subtitle, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(onPressed: action, child: const Text('Continue'))
              ])));
  Widget _error(String error) => Center(
      child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
              'Could not load information. Check your connection and Firestore setup.\n$error',
              textAlign: TextAlign.center)));
}

class _RecordList extends StatefulWidget {
  final String type;
  final PortalService service;
  final Widget Function(String, PortalRecord, {int? score, String? reason})
      cardBuilder;
  const _RecordList(
      {required this.type, required this.service, required this.cardBuilder});
  @override
  State<_RecordList> createState() => _RecordListState();
}

class _RecordListState extends State<_RecordList> {
  String _query = '';
  late Future<List<PortalRecord>> _bundledRecords;

  @override
  void initState() {
    super.initState();
    _bundledRecords = loadBundledPortalRecords(widget.type);
  }

  @override
  void didUpdateWidget(covariant _RecordList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.type != widget.type) {
      _bundledRecords = loadBundledPortalRecords(widget.type);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search by name, course, location...',
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _query = v.toLowerCase().trim()),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<PortalRecord>>(
              stream: widget.service.records(widget.type),
              builder: (context, snap) {
                final firestoreRecords = snap.data ?? <PortalRecord>[];
                if (snap.hasError) {
                  return FutureBuilder<List<PortalRecord>>(
                    future: _bundledRecords,
                    builder: (context, csvSnap) {
                      if (!csvSnap.hasData) {
                        return Center(
                          child: Text(
                            csvSnap.hasError
                                ? 'Unable to load records: ${snap.error}\nCSV error: ${csvSnap.error}'
                                : 'Loading bundled records...',
                          ),
                        );
                      }
                      return _results(
                        firestoreRecords,
                        csvSnap.data!,
                        firestoreError: snap.error.toString(),
                      );
                    },
                  );
                }
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                return FutureBuilder<List<PortalRecord>>(
                  future: _bundledRecords,
                  builder: (context, csvSnap) {
                    if (csvSnap.hasError) {
                      return _results(
                        firestoreRecords,
                        const [],
                        bundledError: csvSnap.error.toString(),
                      );
                    }
                    if (!csvSnap.hasData) {
                      return firestoreRecords.isEmpty
                          ? const Center(child: CircularProgressIndicator())
                          : _results(firestoreRecords, const []);
                    }
                    return _results(firestoreRecords, csvSnap.data!);
                  },
                );
              },
            ),
          ),
        ],
      );

  Widget _results(
    List<PortalRecord> firestoreRecords,
    List<PortalRecord> bundledRecords, {
    String? firestoreError,
    String? bundledError,
  }) {
    var records =
        mergePortalRecordsWithBundled(firestoreRecords, bundledRecords);
    if (records.isEmpty && bundledError == null) {
      final sample = switch (widget.type) {
        'careers' => sampleCareers,
        'courses' => sampleCourses,
        'colleges' => sampleColleges,
        _ => sampleScholarships,
      };
      records = sample
          .map((data) => PortalRecord(
                id: (data['name'] ?? '').toString(),
                type: widget.type,
                data: data,
              ))
          .toList();
    }
    records = records
        .where((record) => '${record.title} ${record.data.values.join(' ')}'
            .toLowerCase()
            .contains(_query))
        .toList();
    if (records.isEmpty && firestoreError == null && bundledError == null) {
      return const Center(child: Text('No results found. Try another search.'));
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
      children: [
        if (firestoreError != null)
          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Showing bundled data'),
              subtitle: Text('Firestore could not be reached: $firestoreError'),
            ),
          ),
        if (bundledError != null)
          Card(
            child: ListTile(
              leading: const Icon(Icons.error_outline),
              title: const Text('Could not load bundled CSV data'),
              subtitle: Text(bundledError),
            ),
          ),
        ...records.map((record) => widget.cardBuilder(widget.type, record)),
      ],
    );
  }
}
