import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ethich_finc_task/main.dart';
import 'package:ethich_finc_task/data/repositories/github_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockGithubRepository extends Mock implements GithubRepository {}

void main() {
  late GithubRepository mockRepository;

  setUp(() {
    mockRepository = MockGithubRepository();
    when(() => mockRepository.getRecentSearches()).thenReturn([]);
  });

  testWidgets('Search Screen smoke test', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    
    // Build our app and trigger a frame.
    await tester.pumpWidget(MyApp(repository: mockRepository));

    // Verify that the title is rendered.
    expect(find.text('GITHUNTER'), findsOneWidget);

    // Verify that the search text field is rendered.
    expect(find.byType(TextField), findsOneWidget);
  });
}
