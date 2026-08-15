import 'package:ethic_fin_task/data/repositories/github_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'github_search_event.dart';
import 'github_search_state.dart';

class GithubSearchBloc extends Bloc<GithubSearchEvent, GithubSearchState> {
  final GithubRepository _repository;

  GithubSearchBloc({required GithubRepository repository})
    : _repository = repository,
      super(const GithubSearchInitial([])) {
    on<LoadRecentSearches>(_onLoadRecentSearches);
    on<ClearRecentSearches>(_onClearRecentSearches);
    on<SearchUser>(_onSearchUser);
  }

  void _onLoadRecentSearches(
    LoadRecentSearches event,
    Emitter<GithubSearchState> emit,
  ) {
    final recent = _repository.getRecentSearches();
    emit(GithubSearchInitial(recent));
  }

  Future<void> _onClearRecentSearches(
    ClearRecentSearches event,
    Emitter<GithubSearchState> emit,
  ) async {
    final recent = await _repository.clearRecentSearches();
    emit(GithubSearchInitial(recent));
  }

  Future<void> _onSearchUser(
    SearchUser event,
    Emitter<GithubSearchState> emit,
  ) async {
    final trimmedUser = event.username.trim();
    if (trimmedUser.isEmpty) {
      emit(
        GithubSearchFailure(
          'Please enter a username to search.',
          state.recentSearches,
        ),
      );
      return;
    }

    emit(GithubSearchLoading(state.recentSearches));

    try {
      final user = await _repository.getUserProfile(trimmedUser);
      final updatedRecent = await _repository.saveRecentSearch(trimmedUser);
      emit(GithubSearchSuccess(user, updatedRecent));
    } catch (e) {
      emit(GithubSearchFailure(e.toString(), state.recentSearches));
    }
  }
}
