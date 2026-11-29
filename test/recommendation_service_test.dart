import 'package:flutter_test/flutter_test.dart';
import 'package:career_guidance_portal/services/recommendation_service.dart';
import 'package:career_guidance_portal/services/sample_data.dart';

void main() {
  test('recommendation engine ranks matching interest and skill higher', () {
    final results = RecommendationService.recommend(
      profile: {
        'educationLevel': 'SSC',
        'percentage': 75,
        'interests': ['Technology'],
        'hobbies': ['Working with computers'],
        'skills': ['Problem-solving'],
        'subjects': ['computer science'],
      },
      careers: [
        {
          'name': 'Technology career',
          'educationLevels': ['ssc'],
          'interests': ['technology'],
          'hobbies': ['working with computers'],
          'skills': ['problem-solving'],
          'subjects': ['computer science'],
        },
        {
          'name': 'Art career',
          'educationLevels': ['ssc'],
          'interests': ['creative arts'],
          'hobbies': ['drawing'],
          'skills': ['creativity'],
        },
      ],
    );
    expect(results.first['name'], 'Technology career');
    expect(results.first['matchScore'], greaterThan(results.last['matchScore']));
  });

  test('bundled career catalog returns personalized recommendations', () {
    final results = RecommendationService.recommend(
      profile: {
        'educationLevel': 'SSC',
        'percentage': 75,
        'interests': ['Technology'],
        'hobbies': ['Gaming'],
        'skills': ['Computer skills'],
      },
      careers: sampleCareers,
    );

    expect(results.first['name'], 'Software Development');
    expect(results.first['matchScore'], greaterThan(0));
  });
}
