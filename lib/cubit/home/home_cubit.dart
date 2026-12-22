import 'package:flutter_bloc/flutter_bloc.dart';

import '../../model/movie_list.dart';
import '../../model/now_playing.dart';
import '../../model/popular.dart';
import '../../model/top_rated.dart';
import '../../model/upcoming.dart';
import '../../repositories/movie_repository.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._repository) : super(const HomeState());

  final MovieRepository _repository;

  Future<void> loadHome() async {
    emit(state.copyWith(status: HomeStatus.loading, clearError: true));
    try {
      final results = await Future.wait<dynamic>([
        _repository.getNowPlaying(),
        _repository.getPopular(),
        _repository.getTopRated(),
        _repository.getUpcoming(),
        _repository.getGenres(),
      ]);

      final nowPlaying = results[0] as NowPlaying;
      final popular = results[1] as Popular;
      final topRated = results[2] as TopRated;
      final upcoming = results[3] as Upcoming;
      final movieList = results[4] as MovieList;

      emit(
        state.copyWith(
          status: HomeStatus.loaded,
          nowPlaying: nowPlaying.results,
          popular: popular.results,
          topRated: topRated.results,
          upcoming: upcoming.results,
          genres: movieList.genres,
          clearSelectedGenre: true,
          filteredMovies: const [],
          isFiltering: false,
          clearError: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: HomeStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> selectGenre(int? genreId) async {
    if (genreId == null) {
      emit(
        state.copyWith(
          clearSelectedGenre: true,
          filteredMovies: const [],
          isFiltering: false,
          clearError: true,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        selectedGenreId: genreId,
        isFiltering: true,
        clearError: true,
      ),
    );

    try {
      final discovered = await _repository.discoverMovies(
        withGenres: [genreId],
      );
      emit(
        state.copyWith(
          selectedGenreId: genreId,
          filteredMovies: discovered.results,
          isFiltering: false,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isFiltering: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
