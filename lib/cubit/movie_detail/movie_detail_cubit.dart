import 'package:flutter_bloc/flutter_bloc.dart';

import '../../model/movie_details.dart';
import '../../model/movie_images.dart';
import '../../model/movie_videos.dart';
import '../../repositories/movie_repository.dart';
import 'movie_detail_state.dart';

class MovieDetailCubit extends Cubit<MovieDetailState> {
  MovieDetailCubit(this._repository) : super(const MovieDetailState());

  final MovieRepository _repository;

  Future<void> loadMovieDetail(int movieId) async {
    emit(state.copyWith(status: MovieDetailStatus.loading, clearError: true));
    try {
      final results = await Future.wait<dynamic>([
        _repository.getMovieDetails(movieId),
        _repository.getMovieImages(movieId),
        _repository.getMovieVideos(movieId),
      ]);

      final details = results[0] as MovieDetails;
      final images = results[1] as MovieImages;
      final videosResponse = results[2] as MovieVideos;

      final sortedVideos = [...videosResponse.results]..sort((a, b) {
          if (a.type == VideoType.trailer && b.type != VideoType.trailer) {
            return -1;
          }
          if (a.type != VideoType.trailer && b.type == VideoType.trailer) {
            return 1;
          }
          if (a.official != b.official) {
            return a.official ? -1 : 1;
          }
          return 0;
        });

      emit(
        state.copyWith(
          status: MovieDetailStatus.loaded,
          details: details,
          images: images,
          videos: sortedVideos,
          clearError: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: MovieDetailStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
