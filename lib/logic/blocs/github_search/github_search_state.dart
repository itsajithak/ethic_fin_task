import 'package:ethich_finc_task/data/models/github_user.dart';

abstract class GithubSearchState {
  final List<String> recentSearches;
  const GithubSearchState(this.recentSearches);
}

class GithubSearchInitial extends GithubSearchState {
  const GithubSearchInitial(super.recentSearches);
}

class GithubSearchLoading extends GithubSearchState {
  const GithubSearchLoading(super.recentSearches);
}

class GithubSearchSuccess extends GithubSearchState {
  final GithubUser user;
  const GithubSearchSuccess(this.user, super.recentSearches);
}

class GithubSearchFailure extends GithubSearchState {
  final String errorMessage;
  const GithubSearchFailure(this.errorMessage, super.recentSearches);
}
