import 'package:ethic_fin_task/core/theme/app_theme.dart';
import 'package:ethic_fin_task/core/utils/date_formatter.dart';
import 'package:ethic_fin_task/data/models/github_repo.dart';
import 'package:ethic_fin_task/data/repositories/github_repository.dart';
import 'package:ethic_fin_task/logic/blocs/github_repos/github_repos_bloc.dart';
import 'package:ethic_fin_task/logic/blocs/github_repos/github_repos_event.dart';
import 'package:ethic_fin_task/logic/blocs/github_repos/github_repos_state.dart';
import 'package:ethic_fin_task/presentation/widgets/glass_card.dart';
import 'package:ethic_fin_task/presentation/widgets/shimmer_loading.dart';
import 'package:ethic_fin_task/presentation/widgets/state_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ReposScreen extends StatelessWidget {
  final String username;

  const ReposScreen({super.key, required this.username});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          GithubReposBloc(repository: context.read<GithubRepository>())
            ..add(FetchRepos(username)),
      child: _ReposScreenView(username: username),
    );
  }
}

class _ReposScreenView extends StatelessWidget {
  final String username;

  const _ReposScreenView({required this.username});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            const Text(
              'Repositories',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(
              '@$username',
              style: const TextStyle(
                color: AppTheme.accentBlue,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppTheme.backgroundColor, Color(0xFF161B22)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: BlocBuilder<GithubReposBloc, GithubReposState>(
            builder: (context, state) {
              if (state is GithubReposLoading) {
                return const Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 12.0,
                  ),
                  child: SingleChildScrollView(child: ShimmerRepoList()),
                );
              } else if (state is GithubReposFailure) {
                return ErrorStateWidget(
                  errorMessage: state.errorMessage,
                  onRetry: () {
                    context.read<GithubReposBloc>().add(FetchRepos(username));
                  },
                );
              } else if (state is GithubReposSuccess) {
                if (state.repos.isEmpty) {
                  return const EmptyStateWidget(
                    title: 'No Repositories',
                    message: 'This user has no public repositories.',
                  );
                }
                return Column(
                  children: [
                    // Sort Bar
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${state.repos.length} repos found',
                            style: const TextStyle(
                              color: AppTheme.secondaryText,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          _buildSortToggle(context, state.sortBy),
                        ],
                      ),
                    ),
                    // Repository List
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        itemCount: state.repos.length,
                        itemBuilder: (context, index) {
                          final repo = state.repos[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: _RepoListItem(repo: repo),
                          );
                        },
                      ),
                    ),
                  ],
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSortToggle(BuildContext context, SortBy currentSortBy) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildToggleButton(
            context: context,
            label: 'Stars',
            icon: Icons.star_rounded,
            isSelected: currentSortBy == SortBy.stars,
            onTap: () {
              if (currentSortBy != SortBy.stars) {
                context.read<GithubReposBloc>().add(
                  const SortRepos(SortBy.stars),
                );
              }
            },
          ),
          _buildToggleButton(
            context: context,
            label: 'Updated',
            icon: Icons.schedule_rounded,
            isSelected: currentSortBy == SortBy.recentlyUpdated,
            onTap: () {
              if (currentSortBy != SortBy.recentlyUpdated) {
                context.read<GithubReposBloc>().add(
                  const SortRepos(SortBy.recentlyUpdated),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildToggleButton({
    required BuildContext context,
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.accentBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: isSelected
                  ? AppTheme.backgroundColor
                  : AppTheme.secondaryText,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected
                    ? AppTheme.backgroundColor
                    : AppTheme.secondaryText,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RepoListItem extends StatelessWidget {
  final GithubRepo repo;

  const _RepoListItem({required this.repo});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  repo.name,
                  style: const TextStyle(
                    color: AppTheme.primaryText,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.starColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.starColor.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      size: 14,
                      color: AppTheme.starColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      repo.stargazersCount.toString(),
                      style: const TextStyle(
                        color: AppTheme.starColor,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          if (repo.description != null &&
              repo.description!.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              repo.description!,
              style: const TextStyle(
                color: AppTheme.secondaryText,
                fontSize: 14,
                height: 1.3,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],

          const SizedBox(height: 16),

          Row(
            children: [
              if (repo.language != null &&
                  repo.language!.trim().isNotEmpty) ...[
                _buildLanguageBadge(repo.language!),
                const SizedBox(width: 16),
              ],
              Icon(
                Icons.history_rounded,
                size: 14,
                color: AppTheme.secondaryText.withOpacity(0.8),
              ),
              const SizedBox(width: 4),
              Text(
                'Updated ${DateFormatter.formatRelative(repo.updatedAt)}',
                style: TextStyle(
                  color: AppTheme.secondaryText.withOpacity(0.8),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageBadge(String language) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: _getLanguageColor(language),
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          language,
          style: const TextStyle(
            color: AppTheme.secondaryText,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Color _getLanguageColor(String language) {
    switch (language.toLowerCase()) {
      case 'dart':
        return const Color(0xFF00B4AB);
      case 'javascript':
        return const Color(0xFFF1E05A);
      case 'typescript':
        return const Color(0xFF3178C6);
      case 'python':
        return const Color(0xFF3572A5);
      case 'java':
        return const Color(0xFFB07219);
      case 'html':
        return const Color(0xFFE34C26);
      case 'css':
        return const Color(0xFF563D7C);
      case 'c++':
        return const Color(0xFFF34B7D);
      case 'go':
        return const Color(0xFF00ADD8);
      case 'rust':
        return const Color(0xFFDEA584);
      case 'swift':
        return const Color(0xFFF05138);
      case 'kotlin':
        return const Color(0xFFA97BFF);
      default:
        return AppTheme.accentPurple;
    }
  }
}
