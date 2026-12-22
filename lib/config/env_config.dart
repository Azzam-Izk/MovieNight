import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Reads TMDB credentials and configuration exclusively from environment variables
/// loaded via `flutter_dotenv` (`.env`), never from hardcoded values.
class EnvConfig {
  EnvConfig._();

  static const String baseUrl = 'https://api.themoviedb.org/3';
  static const String imageBaseUrl = 'https://image.tmdb.org/t/p';

  static const String _dartDefineReadAccessToken = String.fromEnvironment(
    'TMDB_READ_ACCESS_TOKEN',
  );
  static const String _dartDefineApiKey = String.fromEnvironment(
    'TMDB_API_KEY',
  );

  static Map<String, String>? _overrideEnv;

  /// Overrides the environment map for unit testing without mutating `.env`.
  static void setTestEnv(Map<String, String>? env) {
    _overrideEnv = env;
  }

  static Map<String, String> get _env {
    if (_overrideEnv != null) return _overrideEnv!;
    try {
      return dotenv.env;
    } catch (_) {
      return const <String, String>{};
    }
  }

  static String get tmdbReadAccessToken {
    if (_overrideEnv != null) {
      return (_overrideEnv!['TMDB_READ_ACCESS_TOKEN'] ?? '').trim();
    }
    final fromDefine = _dartDefineReadAccessToken.trim();
    if (fromDefine.isNotEmpty) return fromDefine;
    return (_env['TMDB_READ_ACCESS_TOKEN'] ?? '').trim();
  }

  static String get tmdbApiKey {
    if (_overrideEnv != null) {
      return (_overrideEnv!['TMDB_API_KEY'] ?? '').trim();
    }
    final fromDefine = _dartDefineApiKey.trim();
    if (fromDefine.isNotEmpty) return fromDefine;
    return (_env['TMDB_API_KEY'] ?? '').trim();
  }

  static bool get hasReadAccessToken => tmdbReadAccessToken.isNotEmpty;

  static bool get hasApiKey => tmdbApiKey.isNotEmpty;

  static bool get isConfigured => hasReadAccessToken || hasApiKey;

  /// Builds a full TMDB poster URL for [path], or `null` when unavailable.
  static String? posterUrl(String? path, {String size = 'w500'}) {
    return imageUrl(path, size: size);
  }

  /// Builds a full TMDB backdrop URL for [path], or `null` when unavailable.
  static String? backdropUrl(String? path, {String size = 'w1280'}) {
    return imageUrl(path, size: size);
  }

  /// Builds a full TMDB image URL for [path] and [size].
  static String? imageUrl(String? path, {String size = 'original'}) {
    if (path == null) return null;
    final trimmed = path.trim();
    if (trimmed.isEmpty) return null;
    final normalizedPath = trimmed.startsWith('/') ? trimmed : '/$trimmed';
    return '$imageBaseUrl/$size$normalizedPath';
  }
}
