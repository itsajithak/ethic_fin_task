import 'package:ethich_finc_task/core/theme/app_theme.dart';
import 'package:ethich_finc_task/data/models/github_user.dart';
import 'package:ethich_finc_task/logic/blocs/github_search/github_search_bloc.dart';
import 'package:ethich_finc_task/logic/blocs/github_search/github_search_event.dart';
import 'package:ethich_finc_task/logic/blocs/github_search/github_search_state.dart';
import 'package:ethich_finc_task/presentation/widgets/glass_card.dart';
import 'package:ethich_finc_task/presentation/widgets/shimmer_loading.dart';
import 'package:ethich_finc_task/presentation/widgets/state_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'repos_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onSearch(String query) {
    if (query.trim().isNotEmpty) {
      context.read<GithubSearchBloc>().add(SearchUser(query));
      _searchFocusNode.unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [AppTheme.accentBlue, AppTheme.accentPurple],
              ).createShader(bounds),
              child: const Icon(Icons.device_hub, size: 28),
            ),
            const SizedBox(width: 10),
            const Text(
              'EHICFIN TASK',
              style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 2.0),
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
          child: Column(
            children: [
              // Search Input Section
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _searchController,
                      focusNode: _searchFocusNode,
                      textInputAction: TextInputAction.search,
                      onSubmitted: _onSearch,
                      style: const TextStyle(color: AppTheme.primaryText),
                      decoration: InputDecoration(
                        hintText: 'Enter GitHub username (e.g. torvalds)',
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: AppTheme.secondaryText,
                        ),
                        suffixIcon: IconButton(
                          icon: const Icon(
                            Icons.arrow_forward_rounded,
                            color: AppTheme.accentBlue,
                          ),
                          onPressed: () => _onSearch(_searchController.text),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Recent Searches BlocBuilder
                    BlocBuilder<GithubSearchBloc, GithubSearchState>(
                      builder: (context, state) {
                        if (state.recentSearches.isEmpty) {
                          return const SizedBox.shrink();
                        }
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Recent Searches',
                                  style: TextStyle(
                                    color: AppTheme.secondaryText,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    context.read<GithubSearchBloc>().add(
                                      const ClearRecentSearches(),
                                    );
                                  },
                                  child: const Text(
                                    'Clear all',
                                    style: TextStyle(
                                      color: AppTheme.accentPurple,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              height: 38,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: state.recentSearches.length,
                                itemBuilder: (context, index) {
                                  final search = state.recentSearches[index];
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 8.0),
                                    child: ChoiceChip(
                                      label: Text(search),
                                      selected: false,
                                      backgroundColor: AppTheme.cardColor,
                                      labelStyle: const TextStyle(
                                        color: AppTheme.primaryText,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                        side: const BorderSide(
                                          color: AppTheme.borderColor,
                                        ),
                                      ),
                                      onSelected: (_) {
                                        _searchController.text = search;
                                        _onSearch(search);
                                      },
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),

              // Search Results Area
              Expanded(
                child: BlocBuilder<GithubSearchBloc, GithubSearchState>(
                  builder: (context, state) {
                    if (state is GithubSearchLoading) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0),
                        child: SingleChildScrollView(
                          child: ShimmerUserProfile(),
                        ),
                      );
                    } else if (state is GithubSearchFailure) {
                      return SingleChildScrollView(
                        child: ErrorStateWidget(
                          errorMessage: state.errorMessage,
                          onRetry: _searchController.text.trim().isNotEmpty
                              ? () => _onSearch(_searchController.text)
                              : null,
                        ),
                      );
                    } else if (state is GithubSearchSuccess) {
                      return SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(16.0),
                        child: _UserProfileCard(user: state.user),
                      );
                    }

                    return const SingleChildScrollView(
                      child: WelcomeStateWidget(),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UserProfileCard extends StatelessWidget {
  final GithubUser user;

  const _UserProfileCard({required this.user});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => ReposScreen(username: user.login),
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Avatar
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppTheme.accentBlue.withOpacity(0.8),
                    width: 2.5,
                  ),
                ),
                child: CircleAvatar(
                  radius: 35,
                  backgroundColor: AppTheme.cardColor,
                  backgroundImage: NetworkImage(user.avatarUrl),
                ),
              ),
              const SizedBox(width: 16),
              // Names
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (user.name != null && user.name!.trim().isNotEmpty) ...[
                      Text(
                        user.name!,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                    ],
                    Text(
                      '@${user.login}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppTheme.accentBlue,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 18,
                color: AppTheme.secondaryText,
              ),
            ],
          ),

          // Bio
          if (user.bio != null && user.bio!.trim().isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(
              user.bio!,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppTheme.primaryText.withOpacity(0.9),
                height: 1.4,
              ),
            ),
          ],

          const SizedBox(height: 24),

          // Meta details (Company, Location)
          if (user.company != null || user.location != null) ...[
            if (user.company != null && user.company!.trim().isNotEmpty) ...[
              _buildMetaRow(Icons.business_rounded, user.company!),
              const SizedBox(height: 8),
            ],
            if (user.location != null && user.location!.trim().isNotEmpty) ...[
              _buildMetaRow(Icons.location_on_rounded, user.location!),
              const SizedBox(height: 8),
            ],
            const Divider(color: AppTheme.borderColor, height: 24),
          ],

          // Statistics Rows
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatColumn('Repositories', user.publicRepos.toString()),
              _buildStatDivider(),
              _buildStatColumn('Followers', _formatCount(user.followers)),
              _buildStatDivider(),
              _buildStatColumn('Following', _formatCount(user.following)),
            ],
          ),

          const SizedBox(height: 20),
          // Action prompt
          Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [AppTheme.accentBlue, AppTheme.accentPurple],
                  ).createShader(bounds),
                  child: const Text(
                    'Tap to explore repositories',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(
                  Icons.arrow_forward_rounded,
                  size: 16,
                  color: AppTheme.accentPurple,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetaRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppTheme.secondaryText),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: AppTheme.secondaryText, fontSize: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildStatColumn(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: AppTheme.primaryText,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.secondaryText,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildStatDivider() {
    return Container(height: 30, width: 1, color: AppTheme.borderColor);
  }

  String _formatCount(int count) {
    if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}k';
    }
    return count.toString();
  }
}
