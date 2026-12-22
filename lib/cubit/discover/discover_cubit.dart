import 'package:flutter_bloc/flutter_bloc.dart';

import '../../model/movie.dart';
import '../../model/movie_list.dart';
import '../../repositories/movie_repository.dart';
import 'discover_state.dart';

class DiscoverCubit extends Cubit<DiscoverState> {
  DiscoverCubit(this._repository) : super(const DiscoverState());

  final MovieRepository _repository;

  Future<void> loadInitial({int? initialGenreId}) async {
    emit(
      state.copyWith(
        status: DiscoverStatus.loading,
        selectedGenreId: initialGenreId,
        clearSelectedGenre: initialGenreId == null,
        clearError: true,
      ),
    );

    try {
      final results = await Future.wait<dynamic>([
        _repository.getGenres(),
        _repository.discoverMovies(
          page: 1,
          withGenres: initialGenreId != null ? [initialGenreId] : null,
        ),
      ]);

      final genreList = results[0] as MovieList;
      final discovered = results[1] as Movie;

      emit(
        state.copyWith(
          status: DiscoverStatus.loaded,
          genres: genreList.genres,
          movies: discovered.results,
          currentPage: discovered.page,
          totalPages: discovered.totalPages,
          clearError: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: DiscoverStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> searchMovies(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      await selectGenre(state.selectedGenreId, clearQuery: true);
      return;
    }

    emit(
      state.copyWith(
        status: DiscoverStatus.loading,
        query: trimmed,
        clearSelectedGenre: true,
        clearError: true,
      ),
    );

    try {
      final response = await _repository.searchMovies(
        query: trimmed,
        page: 1,
      );
      emit(
        state.copyWith(
          status: DiscoverStatus.loaded,
          movies: response.results,
          currentPage: response.page,
          totalPages: response.totalPages,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: DiscoverStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> selectGenre(
    int? genreId, {
    bool clearQuery = true,
  }) async {
    emit(
      state.copyWith(
        status: DiscoverStatus.loading,
        selectedGenreId: genreId,
        clearSelectedGenre: genreId == null,
        query: clearQuery ? '' : state.query,
        clearError: true,
      ),
    );

    try {
      final response = await _repository.discoverMovies(
        page: 1,
        withGenres: genreId != null ? [genreId] : null,
      );
      emit(
        state.copyWith(
          status: DiscoverStatus.loaded,
          movies: response.results,
          currentPage: response.page,
          totalPages: response.totalPages,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: DiscoverStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> loadMore() async {
    if (!state.hasMore ||
        state.status == DiscoverStatus.loading ||
        state.status == DiscoverStatus.loadingMore) {
      return;
    }

    final nextPage = state.currentPage + 1;
    emit(state.copyWith(status: DiscoverStatus.loadingMore, clearError: true));

    try {
      final Movie response;
      if (state.query.isNotEmpty) {
        response = await _repository.searchMovies(
          query: state.query,
          page: nextPage,
        );
      } else {
        response = await _repository.discoverMovies(
          page: nextPage,
          withGenres: state.selectedGenreId != null
              ? [state.selectedGenreId!]
              : null,
        );
      }

      emit(
        state.copyWith(
          status: DiscoverStatus.loaded,
          movies: [...state.movies, ...response.results],
          currentPage: response.page,
          totalPages: response.totalPages,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: DiscoverStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
