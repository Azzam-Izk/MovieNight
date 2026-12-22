import 'package:dio/dio.dart';

import '../config/env_config.dart';
import '../model/movie.dart';
import '../model/movie_details.dart';
import '../model/movie_images.dart';
import '../model/movie_list.dart';
import '../model/movie_videos.dart';
import '../model/now_playing.dart';
import '../model/popular.dart';
import '../model/top_rated.dart';
import '../model/upcoming.dart';

class TmdbApiException implements Exception {
  const TmdbApiException(
    this.message, {
    this.statusCode,
  });

  final String message;
  final int? statusCode;

  @override
  String toString() =>
      statusCode != null ? 'TmdbApiException($statusCode): $message' : 'TmdbApiException: $message';
}

/// Dio-based client for all TMDB API v3 endpoints used by Movienight.
class TmdbApiClient {
  TmdbApiClient({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: EnvConfig.baseUrl,
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 15),
                headers: const {
                  'Accept': 'application/json',
                },
              ),
            );

  final Dio _dio;

  Dio get dio => _dio;

  Future<Map<String, dynamic>> _get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    if (!EnvConfig.isConfigured) {
      throw const TmdbApiException(
        'TMDB credentials are not configured in .env',
      );
    }

    final headers = <String, dynamic>{};
    final params = <String, dynamic>{
      ...?queryParameters,
    };

    if (EnvConfig.hasReadAccessToken) {
      headers['Authorization'] = 'Bearer ${EnvConfig.tmdbReadAccessToken}';
    } else if (EnvConfig.hasApiKey) {
      params['api_key'] = EnvConfig.tmdbApiKey;
    }

    try {
      final response = await _dio.get<dynamic>(
        path,
        queryParameters: params.isEmpty ? null : params,
        options: Options(headers: headers.isEmpty ? null : headers),
      );

      final data = response.data;
      if (data is Map<String, dynamic>) {
        return data;
      }
      throw TmdbApiException(
        'Unexpected response format from $path',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      final responseData = e.response?.data;
      String message = e.message ?? 'Network request failed';
      if (responseData is Map<String, dynamic> &&
          responseData['status_message'] != null) {
        message = responseData['status_message'].toString();
      }
      throw TmdbApiException(message, statusCode: statusCode);
    }
  }

  /// 1. GET /movie/now_playing
  Future<NowPlaying> getNowPlaying({
    int page = 1,
    String language = 'en-US',
  }) async {
    final json = await _get(
      '/movie/now_playing',
      queryParameters: {'page': page, 'language': language},
    );
    return NowPlaying.fromJson(json);
  }

  /// 2. GET /movie/popular
  Future<Popular> getPopular({
    int page = 1,
    String language = 'en-US',
  }) async {
    final json = await _get(
      '/movie/popular',
      queryParameters: {'page': page, 'language': language},
    );
    return Popular.fromJson(json);
  }

  /// 3. GET /movie/top_rated
  Future<TopRated> getTopRated({
    int page = 1,
    String language = 'en-US',
  }) async {
    final json = await _get(
      '/movie/top_rated',
      queryParameters: {'page': page, 'language': language},
    );
    return TopRated.fromJson(json);
  }

  /// 4. GET /movie/upcoming
  Future<Upcoming> getUpcoming({
    int page = 1,
    String language = 'en-US',
  }) async {
    final json = await _get(
      '/movie/upcoming',
      queryParameters: {'page': page, 'language': language},
    );
    return Upcoming.fromJson(json);
  }

  /// 5. GET /genre/movie/list
  Future<MovieList> getGenres({String language = 'en'}) async {
    final json = await _get(
      '/genre/movie/list',
      queryParameters: {'language': language},
    );
    return MovieList.fromJson(json);
  }

  /// 6. GET /search/movie
  Future<Movie> searchMovies({
    required String query,
    int page = 1,
    bool includeAdult = false,
    String language = 'en-US',
  }) async {
    final json = await _get(
      '/search/movie',
      queryParameters: {
        'query': query,
        'page': page,
        'include_adult': includeAdult,
        'language': language,
      },
    );
    return Movie.fromJson(json);
  }

  /// 7. GET /discover/movie
  Future<Movie> discoverMovies({
    int page = 1,
    List<int>? withGenres,
    String sortBy = 'popularity.desc',
    bool includeAdult = false,
    String language = 'en-US',
  }) async {
    final params = <String, dynamic>{
      'page': page,
      'sort_by': sortBy,
      'include_adult': includeAdult,
      'language': language,
    };
    if (withGenres != null && withGenres.isNotEmpty) {
      params['with_genres'] = withGenres.join(',');
    }
    final json = await _get('/discover/movie', queryParameters: params);
    return Movie.fromJson(json);
  }

  /// 8. GET /movie/{movie_id}
  Future<MovieDetails> getMovieDetails(
    int movieId, {
    String language = 'en-US',
  }) async {
    final json = await _get(
      '/movie/$movieId',
      queryParameters: {'language': language},
    );
    return MovieDetails.fromJson(json);
  }

  /// 9. GET /movie/{movie_id}/images
  Future<MovieImages> getMovieImages(int movieId) async {
    final json = await _get('/movie/$movieId/images');
    return MovieImages.fromJson(json);
  }

  /// 10. GET /movie/{movie_id}/videos
  Future<MovieVideos> getMovieVideos(
    int movieId, {
    String language = 'en-US',
  }) async {
    final json = await _get(
      '/movie/$movieId/videos',
      queryParameters: {'language': language},
    );
    return MovieVideos.fromJson(json);
  }
}
