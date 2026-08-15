import 'package:ethic_fin_task/data/models/github_repo.dart';
import 'package:ethic_fin_task/data/models/github_user.dart';
import 'package:ethic_fin_task/data/services/local_storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Models Parsing Tests', () {
    test('GithubUser parsing from JSON', () {
      final json = {
        'login': 'octocat',
        'id': 5832347,
        'avatar_url': 'https://avatars.githubusercontent.com/u/5832347?v=4',
        'name': 'The Octocat',
        'bio': 'Testing bio',
        'followers': 9800,
        'following': 9,
        'public_repos': 8,
        'company': 'GitHub',
        'location': 'San Francisco',
        'html_url': 'https://github.com/octocat',
      };

      final user = GithubUser.fromJson(json);

      expect(user.login, 'octocat');
      expect(user.id, 5832347);
      expect(user.name, 'The Octocat');
      expect(user.bio, 'Testing bio');
      expect(user.followers, 9800);
      expect(user.following, 9);
      expect(user.publicRepos, 8);
      expect(user.company, 'GitHub');
      expect(user.location, 'San Francisco');
      expect(user.htmlUrl, 'https://github.com/octocat');
    });

    test('GithubRepo parsing from JSON', () {
      final json = {
        'name': 'hello-world',
        'description': 'My first repository',
        'stargazers_count': 100,
        'language': 'Dart',
        'updated_at': '2011-01-26T19:01:12Z',
        'html_url': 'https://github.com/octocat/hello-world',
        'forks_count': 15,
      };

      final repo = GithubRepo.fromJson(json);

      expect(repo.name, 'hello-world');
      expect(repo.description, 'My first repository');
      expect(repo.stargazersCount, 100);
      expect(repo.language, 'Dart');
      expect(repo.updatedAt, DateTime.parse('2011-01-26T19:01:12Z'));
      expect(repo.htmlUrl, 'https://github.com/octocat/hello-world');
      expect(repo.forksCount, 15);
    });
  });

  group('LocalStorageService Tests', () {
    late LocalStorageService storageService;

    setUp(() async {
      SharedPreferences.setMockInitialValues({
        'recent_searches': ['user1', 'user2', 'user3', 'user4', 'user5'],
      });
      final prefs = await SharedPreferences.getInstance();
      storageService = LocalStorageService(prefs);
    });

    test('getRecentSearches returns initial values', () {
      final searches = storageService.getRecentSearches();
      expect(searches, ['user1', 'user2', 'user3', 'user4', 'user5']);
    });

    test(
      'saveSearch inserts at the beginning and keeps maximum 5 searches',
      () async {
        final updated = await storageService.saveSearch('newUser');

        expect(updated.first, 'newUser');
        expect(updated.length, 5);
        // 'user5' (the oldest one) should have been evicted
        expect(updated, ['newUser', 'user1', 'user2', 'user3', 'user4']);
      },
    );

    test(
      'saveSearch removes case-insensitive duplicates and puts search at top',
      () async {
        // 'user3' is already in the list
        final updated = await storageService.saveSearch('USER3');

        expect(updated.first, 'USER3');
        expect(updated.length, 5);
        expect(updated, ['USER3', 'user1', 'user2', 'user4', 'user5']);
      },
    );

    test('clearRecentSearches wipes out history', () async {
      final updated = await storageService.clearRecentSearches();
      expect(updated, isEmpty);
      expect(storageService.getRecentSearches(), isEmpty);
    });
  });
}
