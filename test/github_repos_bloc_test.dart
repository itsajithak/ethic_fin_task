import 'package:bloc_test/bloc_test.dart';
import 'package:ethic_fin_task/data/models/github_repo.dart';
import 'package:ethic_fin_task/data/repositories/github_repository.dart';
import 'package:ethic_fin_task/logic/blocs/github_repos/github_repos_bloc.dart';
import 'package:ethic_fin_task/logic/blocs/github_repos/github_repos_event.dart';
import 'package:ethic_fin_task/logic/blocs/github_repos/github_repos_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGithubRepository extends Mock implements GithubRepository {}

void main() {
  late GithubRepository mockRepository;
  late GithubReposBloc reposBloc;

  setUp(() {
    mockRepository = MockGithubRepository();
    reposBloc = GithubReposBloc(repository: mockRepository);
  });

  tearDown(() {
    reposBloc.close();
  });

  final tRepos = [
    GithubRepo(
      name: 'repo-1',
      description: 'First Repo',
      stargazersCount: 5,
      language: 'Dart',
      updatedAt: DateTime.parse('2023-01-01T00:00:00Z'),
      forksCount: 0,
    ),
    GithubRepo(
      name: 'repo-2',
      description: 'Second Repo',
      stargazersCount: 15,
      language: 'JavaScript',
      updatedAt: DateTime.parse('2023-01-02T00:00:00Z'),
      forksCount: 2,
    ),
  ];

  group('GithubReposBloc', () {
    test('initial state should be GithubReposInitial', () {
      expect(reposBloc.state, isA<GithubReposInitial>());
    });

    blocTest<GithubReposBloc, GithubReposState>(
      'emits [GithubReposLoading, GithubReposSuccess] sorted by stars by default when FetchRepos is successful',
      build: () {
        when(
          () => mockRepository.getUserRepos('testuser'),
        ).thenAnswer((_) async => tRepos);
        return reposBloc;
      },
      act: (bloc) => bloc.add(const FetchRepos('testuser')),
      expect: () => [
        isA<GithubReposLoading>(),
        isA<GithubReposSuccess>()
            .having(
              (s) => s.repos,
              'repos sorted by stars',
              [tRepos[1], tRepos[0]], // repo-2 has 15 stars, repo-1 has 5 stars
            )
            .having((s) => s.sortBy, 'sortBy', SortBy.stars),
      ],
    );

    blocTest<GithubReposBloc, GithubReposState>(
      'emits [GithubReposLoading, GithubReposFailure] when FetchRepos fails',
      build: () {
        when(
          () => mockRepository.getUserRepos('testuser'),
        ).thenThrow(Exception('Failed to load repositories'));
        return reposBloc;
      },
      act: (bloc) => bloc.add(const FetchRepos('testuser')),
      expect: () => [
        isA<GithubReposLoading>(),
        isA<GithubReposFailure>().having(
          (s) => s.errorMessage,
          'errorMessage',
          'Exception: Failed to load repositories',
        ),
      ],
    );

    blocTest<GithubReposBloc, GithubReposState>(
      'emits [GithubReposSuccess] with different sort order when SortRepos is added',
      build: () {
        when(
          () => mockRepository.getUserRepos('testuser'),
        ).thenAnswer((_) async => tRepos);
        return reposBloc;
      },
      seed: () => GithubReposSuccess(
        repos: [tRepos[1], tRepos[0]],
        sortBy: SortBy.stars,
      ),
      act: (bloc) => bloc.add(const SortRepos(SortBy.recentlyUpdated)),
      expect: () => [
        isA<GithubReposSuccess>()
            .having(
              (s) => s.repos,
              'repos sorted by date',
              [
                tRepos[1],
                tRepos[0],
              ], // repo-2 (Jan 2) is newer than repo-1 (Jan 1)
            )
            .having((s) => s.sortBy, 'sortBy', SortBy.recentlyUpdated),
      ],
    );
  });
}
