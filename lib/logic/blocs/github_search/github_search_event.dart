abstract class GithubSearchEvent {
  const GithubSearchEvent();
}

class SearchUser extends GithubSearchEvent {
  final String username;
  const SearchUser(this.username);
}

class LoadRecentSearches extends GithubSearchEvent {
  const LoadRecentSearches();
}

class ClearRecentSearches extends GithubSearchEvent {
  const ClearRecentSearches();
}
