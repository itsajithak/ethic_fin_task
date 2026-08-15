import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ethich_finc_task/core/theme/app_theme.dart';
import 'package:ethich_finc_task/data/repositories/github_repository.dart';
import 'package:ethich_finc_task/data/services/github_api_service.dart';
import 'package:ethich_finc_task/data/services/local_storage_service.dart';
import 'package:ethich_finc_task/logic/blocs/github_search/github_search_bloc.dart';
import 'package:ethich_finc_task/logic/blocs/github_search/github_search_event.dart';
import 'package:ethich_finc_task/presentation/screens/search_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final prefs = await SharedPreferences.getInstance();
  final apiService = GithubApiService();
  final storageService = LocalStorageService(prefs);
  
  final repository = GithubRepository(
    apiService: apiService,
    storageService: storageService,
  );

  runApp(MyApp(repository: repository));
}

class MyApp extends StatelessWidget {
  final GithubRepository repository;

  const MyApp({
    super.key,
    required this.repository,
  });

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider.value(
      value: repository,
      child: BlocProvider(
        create: (context) => GithubSearchBloc(
          repository: repository,
        )..add(const LoadRecentSearches()),
        child: MaterialApp(
          title: 'GitHunter',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.darkTheme,
          home: const SearchScreen(),
        ),
      ),
    );
  }
}
