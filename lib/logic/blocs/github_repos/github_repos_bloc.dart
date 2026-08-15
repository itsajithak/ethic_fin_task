import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ethich_finc_task/data/models/github_repo.dart';
import 'package:ethich_finc_task/data/repositories/github_repository.dart';
import 'github_repos_event.dart';
import 'github_repos_state.dart';

class GithubReposBloc extends Bloc<GithubReposEvent, GithubReposState> {
  final GithubRepository _repository;

  GithubReposBloc({required GithubRepository repository})
      : _repository = repository,
        super(const GithubReposInitial()) {
    on<FetchRepos>(_onFetchRepos);
    on<SortRepos>(_onSortRepos);
  }

  Future<void> _onFetchRepos(
    FetchRepos event,
    Emitter<GithubReposState> emit,
  ) async {
    emit(const GithubReposLoading());
    try {
      final repos = await _repository.getUserRepos(event.username);
      // Default sort by stars
      final sorted = _sortRepos(repos, SortBy.stars);
      emit(GithubReposSuccess(repos: sorted, sortBy: SortBy.stars));
    } catch (e) {
      emit(GithubReposFailure(e.toString()));
    }
  }

  void _onSortRepos(
    SortRepos event,
    Emitter<GithubReposState> emit,
  ) {
    final currentState = state;
    if (currentState is GithubReposSuccess) {
      final sorted = _sortRepos(currentState.repos, event.sortBy);
      emit(GithubReposSuccess(repos: sorted, sortBy: event.sortBy));
    }
  }

  List<GithubRepo> _sortRepos(List<GithubRepo> repos, SortBy sortBy) {
    final sortedList = List<GithubRepo>.from(repos);
    if (sortBy == SortBy.stars) {
      sortedList.sort((a, b) => b.stargazersCount.compareTo(a.stargazersCount));
    } else {
      sortedList.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    }
    return sortedList;
  }
}
