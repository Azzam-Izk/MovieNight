import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cubit/discover/discover_cubit.dart';
import '../../cubit/discover/discover_state.dart';
import '../../cubit/movie_detail/movie_detail_cubit.dart';
import '../../model/movie_common.dart';
import '../../repositories/movie_repository.dart';
import '../theme/vodex_theme.dart';
import '../widgets/genre_chip_bar.dart';
import '../widgets/movie_card.dart';
import '../widgets/vodex_image.dart';
import 'movie_detail_screen.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
    final width = MediaQuery.sizeOf(context).width;
    final crossAxisCount = width >= 1100
        ? 6
        : width >= 800
            ? 4
            : width >= 550
                ? 3
                : 2;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Discover & Search'),
      ),
      body: BlocBuilder<DiscoverCubit, DiscoverState>(
        builder: (context, state) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (value) =>
                      context.read<DiscoverCubit>().searchMovies(value),
                  decoration: InputDecoration(
                    hintText: 'Search movies by title...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: IconButton(
                      tooltip: 'Search',
                      icon: const Icon(Icons.arrow_forward_rounded),
                      onPressed: () => context
                          .read<DiscoverCubit>()
                          .searchMovies(_searchController.text),
                    ),
                  ),
                ),
              ),
              if (state.genres.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GenreChipBar(
                    genres: state.genres,
                    selectedGenreId: state.selectedGenreId,
                    onSelected: (genreId) {
                      _searchController.clear();
                      context.read<DiscoverCubit>().selectGenre(genreId);
                    },
                  ),
                ),
              Expanded(
                child: _buildBody(context, state, crossAxisCount),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    DiscoverState state,
    int crossAxisCount,
  ) {
    if (state.status == DiscoverStatus.loading ||
        state.status == DiscoverStatus.initial) {
      return GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          mainAxisSpacing: 16,
          crossAxisSpacing: 12,
          childAspectRatio: 0.56,
        ),
        itemCount: 8,
        itemBuilder: (_, _) => const VodexShimmerBox(borderRadius: 12),
      );
    }

    if (state.status == DiscoverStatus.error && state.movies.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: VodexColors.accent,
                size: 48,
              ),
              const SizedBox(height: 12),
              Text(
                state.errorMessage ?? 'Something went wrong',
                textAlign: TextAlign.center,
                style: const TextStyle(color: VodexColors.textSecondary),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.read<DiscoverCubit>().loadInitial(),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (state.movies.isEmpty) {
      return const Center(
        child: Text(
          'No movies found.',
          style: TextStyle(color: VodexColors.textSecondary),
        ),
      );
    }

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          sliver: SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              mainAxisSpacing: 16,
              crossAxisSpacing: 12,
              childAspectRatio: 0.56,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final movie = state.movies[index];
                return MovieCard(
                  movie: movie,
                  width: null,
                  onTap: () => _openDetail(context, movie),
                );
              },
              childCount: state.movies.length,
            ),
          ),
        ),
        if (state.hasMore)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              child: Center(
                child: state.status == DiscoverStatus.loadingMore
                    ? const CircularProgressIndicator(color: VodexColors.accent)
                    : ElevatedButton.icon(
                        onPressed: () =>
                            context.read<DiscoverCubit>().loadMore(),
                        icon: const Icon(Icons.expand_more_rounded),
                        label: const Text('Load More Movies'),
                      ),
              ),
            ),
          ),
      ],
    );
  }
}
