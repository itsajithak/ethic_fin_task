import 'package:ethich_finc_task/data/models/github_repo.dart';
import 'github_repos_event.dart';

abstract class GithubReposState {
  const GithubReposState();
}

class GithubReposInitial extends GithubReposState {
  const GithubReposInitial();
}

class GithubReposLoading extends GithubReposState {
  const GithubReposLoading();
}

class GithubReposSuccess extends GithubReposState {
  final List<GithubRepo> repos;
  final SortBy sortBy;

  const GithubReposSuccess({
    required this.repos,
    required this.sortBy,
  });

  GithubReposSuccess copyWith({
    List<GithubRepo>? repos,
    SortBy? sortBy,
  }) {
    return GithubReposSuccess(
      repos: repos ?? this.repos,
      sortBy: sortBy ?? this.sortBy,
    );
  }
}

class GithubReposFailure extends GithubReposState {
  final String errorMessage;
  const GithubReposFailure(this.errorMessage);
}
