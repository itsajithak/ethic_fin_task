enum SortBy {
  stars,
  recentlyUpdated;
}

abstract class GithubReposEvent {
  const GithubReposEvent();
}

class FetchRepos extends GithubReposEvent {
  final String username;
  const FetchRepos(this.username);
}

class SortRepos extends GithubReposEvent {
  final SortBy sortBy;
  const SortRepos(this.sortBy);
}
