import 'package:ethich_finc_task/data/models/github_repo.dart';
import 'package:ethich_finc_task/data/models/github_user.dart';
import 'package:ethich_finc_task/data/services/github_api_service.dart';
import 'package:ethich_finc_task/data/services/local_storage_service.dart';

class GithubRepository {
  final GithubApiService _apiService;
  final LocalStorageService _storageService;

  GithubRepository({
    required GithubApiService apiService,
    required LocalStorageService storageService,
  })  : _apiService = apiService,
        _storageService = storageService;

  Future<GithubUser> getUserProfile(String username) async {
    return _apiService.getUserProfile(username);
  }

  Future<List<GithubRepo>> getUserRepos(String username) async {
    return _apiService.getUserRepos(username);
  }

  List<String> getRecentSearches() {
    return _storageService.getRecentSearches();
  }

  Future<List<String>> saveRecentSearch(String username) async {
    return _storageService.saveSearch(username);
  }

  Future<List<String>> clearRecentSearches() async {
    return _storageService.clearRecentSearches();
  }
}
