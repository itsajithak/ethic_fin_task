import 'package:bloc_test/bloc_test.dart';
import 'package:ethic_fin_task/data/models/github_user.dart';
import 'package:ethic_fin_task/data/repositories/github_repository.dart';
import 'package:ethic_fin_task/logic/blocs/github_search/github_search_bloc.dart';
import 'package:ethic_fin_task/logic/blocs/github_search/github_search_event.dart';
import 'package:ethic_fin_task/logic/blocs/github_search/github_search_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGithubRepository extends Mock implements GithubRepository {}

void main() {
  late GithubRepository mockRepository;
  late GithubSearchBloc searchBloc;

  setUp(() {
    mockRepository = MockGithubRepository();
    searchBloc = GithubSearchBloc(repository: mockRepository);
  });

  tearDown(() {
    searchBloc.close();
  });

  const tUser = GithubUser(
    login: 'testuser',
    id: 123,
    avatarUrl: 'https://avatar.url',
    name: 'Test User',
    bio: 'Test Bio',
    followers: 10,
    following: 5,
    publicRepos: 2,
  );

  group('GithubSearchBloc', () {
    test('initial state should be GithubSearchInitial with empty list', () {
      expect(searchBloc.state, isA<GithubSearchInitial>());
      expect(searchBloc.state.recentSearches, isEmpty);
    });

    blocTest<GithubSearchBloc, GithubSearchState>(
      'emits [GithubSearchInitial] when LoadRecentSearches is added',
      build: () {
        when(
          () => mockRepository.getRecentSearches(),
        ).thenReturn(['user1', 'user2']);
        return searchBloc;
      },
      act: (bloc) => bloc.add(const LoadRecentSearches()),
      expect: () => [
        isA<GithubSearchInitial>().having(
          (s) => s.recentSearches,
          'recentSearches',
          ['user1', 'user2'],
        ),
      ],
    );

    blocTest<GithubSearchBloc, GithubSearchState>(
      'emits [GithubSearchLoading, GithubSearchSuccess] when search is successful',
      build: () {
        when(
          () => mockRepository.getUserProfile('testuser'),
        ).thenAnswer((_) async => tUser);
        when(
          () => mockRepository.saveRecentSearch('testuser'),
        ).thenAnswer((_) async => ['testuser']);
        return searchBloc;
      },
      act: (bloc) => bloc.add(const SearchUser('testuser')),
      expect: () => [
        isA<GithubSearchLoading>(),
        isA<GithubSearchSuccess>().having((s) => s.user, 'user', tUser).having(
          (s) => s.recentSearches,
          'recentSearches',
          ['testuser'],
        ),
      ],
    );

    blocTest<GithubSearchBloc, GithubSearchState>(
      'emits [GithubSearchLoading, GithubSearchFailure] when search fails',
      build: () {
        when(
          () => mockRepository.getUserProfile('unknown'),
        ).thenThrow(Exception('User not found'));
        return searchBloc;
      },
      act: (bloc) => bloc.add(const SearchUser('unknown')),
      expect: () => [
        isA<GithubSearchLoading>(),
        isA<GithubSearchFailure>().having(
          (s) => s.errorMessage,
          'errorMessage',
          'Exception: User not found',
        ),
      ],
    );
  });
}
