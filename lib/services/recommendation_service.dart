class RecommendationService {
  /// Transparent, rule-based matching. Scores are indicative matches, not admission probabilities.
  static List<Map<String, dynamic>> recommend({required Map<String, dynamic> profile, required List<Map<String, dynamic>> careers}) {
    final level = (profile['educationLevel'] ?? '').toString().toLowerCase();
    final stream = (profile['stream'] ?? '').toString().toLowerCase();
    final interests = _lowerSet(profile['interests']);
    final hobbies = _lowerSet(profile['hobbies']);
    final skills = _lowerSet(profile['skills']);
    final subjects = _lowerSet(profile['subjects']);
    final marks = (profile['percentage'] as num?)?.toDouble();
    final scored = <Map<String, dynamic>>[];

    for (final career in careers) {
      final allowed = _lowerSet(career['educationLevels']);
      if (allowed.isNotEmpty && level.isNotEmpty && !allowed.contains(level) && !allowed.contains(level == 'ssc' ? 'after 10th' : 'after 12th')) continue;
      final allowedStreams = _lowerSet(career['streams']);
      if (level == 'hsc' && allowedStreams.isNotEmpty && stream.isNotEmpty && !allowedStreams.contains(stream) && !allowedStreams.contains('any')) continue;
      final careerInterests = _lowerSet(career['interests']);
      final careerHobbies = _lowerSet(career['hobbies']);
      final careerSkills = _lowerSet(career['skills']);
      final interestMatch = _ratio(interests, careerInterests);
      final hobbyMatch = _ratio(hobbies, careerHobbies);
      final skillMatch = _ratio(skills, careerSkills);
      final subjectMatch = _ratio(subjects, _lowerSet(career['subjects']));
      var score = (interestMatch * 40) + (skillMatch * 25) + (hobbyMatch * 15) + (subjectMatch * 10);
      score += (marks == null ? 5 : (marks >= 60 ? 10 : marks >= 40 ? 6 : 2));
      if (interests.isEmpty && hobbies.isEmpty && skills.isEmpty) score = 0;
      scored.add({...career, 'matchScore': score.round(), 'matchReason': _reason(interestMatch, skillMatch, hobbyMatch)});
    }
    scored.sort((a, b) => ((b['matchScore'] ?? 0) as int).compareTo((a['matchScore'] ?? 0) as int));
    return scored;
  }

  static Set<String> _lowerSet(dynamic value) {
    if (value is Iterable) return value.map((e) => e.toString().trim().toLowerCase()).where((e) => e.isNotEmpty).toSet();
    if (value is String && value.trim().isNotEmpty) return value.split(',').map((e) => e.trim().toLowerCase()).where((e) => e.isNotEmpty).toSet();
    return {};
  }
  static double _ratio(Set<String> a, Set<String> b) {
    if (a.isEmpty || b.isEmpty) return 0;
    return a.intersection(b).length / b.length;
  }
  static String _reason(double interests, double skills, double hobbies) {
    final parts = <String>[];
    if (interests > 0) parts.add('matches your interests');
    if (skills > 0) parts.add('uses skills you selected');
    if (hobbies > 0) parts.add('connects with your hobbies');
    return parts.isEmpty ? 'Explore this option and check its eligibility requirements.' : 'Suggested because it ${parts.join(' and ')}.';
  }
}
