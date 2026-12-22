import '../model/movie.dart';
import '../model/movie_details.dart';
import '../model/movie_images.dart';
import '../model/movie_list.dart';
import '../model/movie_videos.dart';
import '../model/now_playing.dart';
import '../model/popular.dart';
import '../model/top_rated.dart';
import '../model/upcoming.dart';
import '../services/tmdb_api_client.dart';

class MovieRepository {
  MovieRepository({TmdbApiClient? apiClient})
      : _apiClient = apiClient ?? TmdbApiClient();

  final TmdbApiClient _apiClient;

  Future<NowPlaying> getNowPlaying({int page = 1}) =>
      _apiClient.getNowPlaying(page: page);

  Future<Popular> getPopular({int page = 1}) =>
      _apiClient.getPopular(page: page);

  Future<TopRated> getTopRated({int page = 1}) =>
      _apiClient.getTopRated(page: page);

  Future<Upcoming> getUpcoming({int page = 1}) =>
      _apiClient.getUpcoming(page: page);

  Future<MovieList> getGenres() => _apiClient.getGenres();

  Future<Movie> searchMovies({
    required String query,
    int page = 1,
  }) =>
      _apiClient.searchMovies(query: query, page: page);

  Future<Movie> discoverMovies({
    int page = 1,
    List<int>? withGenres,
    String sortBy = 'popularity.desc',
  }) =>
      _apiClient.discoverMovies(
        page: page,
        withGenres: withGenres,
        sortBy: sortBy,
      );

  Future<MovieDetails> getMovieDetails(int movieId) =>
      _apiClient.getMovieDetails(movieId);

  Future<MovieImages> getMovieImages(int movieId) =>
      _apiClient.getMovieImages(movieId);

  Future<MovieVideos> getMovieVideos(int movieId) =>
      _apiClient.getMovieVideos(movieId);
}
