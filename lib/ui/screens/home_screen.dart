import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cubit/discover/discover_cubit.dart';
import '../../cubit/home/home_cubit.dart';
import '../../cubit/home/home_state.dart';
import '../../cubit/movie_detail/movie_detail_cubit.dart';
import '../../model/movie_common.dart';
import '../../repositories/movie_repository.dart';
import '../theme/vodex_theme.dart';
import '../widgets/genre_chip_bar.dart';
import '../widgets/hero_backdrop_carousel.dart';
import '../widgets/movie_card.dart';
import '../widgets/movie_section_row.dart';
import '../widgets/vodex_image.dart';
import 'discover_screen.dart';
import 'movie_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openDiscover(BuildContext context, {int? initialGenreId}) {
    final repo = context.read<MovieRepository>();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (_) =>
              DiscoverCubit(repo)..loadInitial(initialGenreId: initialGenreId),
          child: const DiscoverScreen(),
        ),
      ),
    );
  }

  void _openDetail(BuildContext context, MovieResult movie) {
    final repo = context.read<MovieRepository>();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (_) => MovieDetailCubit(repo)..loadMovieDetail(movie.id),
          child: MovieDetailScreen(
            movieId: movie.id,
            initialTitle: movie.title,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<HomeCubit, HomeState>(
          builder: (context, state) {
            return CustomScrollView(
              slivers: [
                SliverAppBar(
                  floating: true,
                  snap: true,
                  backgroundColor: VodexColors.background,
                  titleSpacing: 16,
                  title: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(
                          'assets/logo-nobar.png',
                          width: 34,
                          height: 34,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            width: 34,
                            height: 34,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: VodexColors.accent,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.movie_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'MOVIENIGHT',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.2,
                              fontSize: 17,
                              color: VodexColors.textPrimary,
                            ),
                          ),
                          Text(
                            'Your next movie night',
                            style: TextStyle(
                              fontSize: 10,
                              color: VodexColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  actions: [
                    IconButton(
                      tooltip: 'Search & Discover',
                      icon: const Icon(Icons.search_rounded),
                      onPressed: () => _openDiscover(context),
                    ),
                    IconButton(
                      tooltip: 'Refresh',
                      icon: const Icon(Icons.refresh_rounded),
                      onPressed: () => context.read<HomeCubit>().loadHome(),
                    ),
                    const SizedBox(width: 8),
                  ],
                ),
                if (state.status == HomeStatus.loading ||
                    state.status == HomeStatus.initial)
                  SliverToBoxAdapter(child: _buildLoadingSkeleton())
                else if (state.status == HomeStatus.error)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _buildErrorView(context, state.errorMessage),
                  )
                else ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 16),
                      child: GenreChipBar(
                        genres: state.genres,
                        selectedGenreId: state.selectedGenreId,
                        onSelected: (id) =>
                            context.read<HomeCubit>().selectGenre(id),
                      ),
                    ),
                  ),
                  if (state.selectedGenreId != null)
                    _buildFilteredGenreSliver(context, state)
                  else ...[
                    SliverToBoxAdapter(
                      child: HeroBackdropCarousel(
                        movies: state.nowPlaying,
                        onMovieTap: (m) => _openDetail(context, m),
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 24)),
                    SliverToBoxAdapter(
                      child: MovieSectionRow(
                        title: 'Now Playing',
                        movies: state.nowPlaying,
                        onMovieTap: (m) => _openDetail(context, m),
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 20)),
                    SliverToBoxAdapter(
                      child: MovieSectionRow(
                        title: 'Popular',
                        movies: state.popular,
                        onMovieTap: (m) => _openDetail(context, m),
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 20)),
                    SliverToBoxAdapter(
                      child: MovieSectionRow(
                        title: 'Top Rated',
                        movies: state.topRated,
                        onMovieTap: (m) => _openDetail(context, m),
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 20)),
                    SliverToBoxAdapter(
                      child: MovieSectionRow(
                        title: 'Upcoming',
                        movies: state.upcoming,
                        onMovieTap: (m) => _openDetail(context, m),
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 32)),
                  ],
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildFilteredGenreSliver(BuildContext context, HomeState state) {
    if (state.isFiltering) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: List.generate(
              8,
              (_) => const VodexShimmerBox(width: 150, height: 230),
            ),
          ),
        ),
      );
    }

    if (state.filteredMovies.isEmpty) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Text(
            'No movies found for this genre.',
            style: TextStyle(color: VodexColors.textSecondary),
          ),
        ),
      );
    }

    final width = MediaQuery.sizeOf(context).width;
    final crossAxisCount = width >= 1100
        ? 6
        : width >= 800
            ? 4
            : width >= 550
                ? 3
                : 2;

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          mainAxisSpacing: 16,
          crossAxisSpacing: 12,
          childAspectRatio: 0.56,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final movie = state.filteredMovies[index];
            return MovieCard(
              movie: movie,
              width: null,
              onTap: () => _openDetail(context, movie),
            );
          },
          childCount: state.filteredMovies.length,
        ),
      ),
    );
  }

  Widget _buildLoadingSkeleton() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const VodexShimmerBox(height: 40, borderRadius: 20),
          const SizedBox(height: 16),
          const VodexShimmerBox(height: 300, borderRadius: 20),
          const SizedBox(height: 24),
          const VodexShimmerBox(width: 140, height: 20),
          const SizedBox(height: 12),
          SizedBox(
            height: 220,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: 5,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (_, _) =>
                  const VodexShimmerBox(width: 145, height: 220),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorView(BuildContext context, String? errorMessage) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: VodexColors.accent,
              size: 52,
            ),
            const SizedBox(height: 12),
            Text(
              'Failed to load Movienight catalog',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            if (errorMessage != null && errorMessage.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                errorMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: VodexColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ],
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => context.read<HomeCubit>().loadHome(),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
