import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:logger/logger.dart';
import 'package:drift/drift.dart';
import '../core/database/app_database.dart';
import '../models/api/movie.dart' as api;
import '../models/api/movie_details.dart';
import '../services/tmdb_service.dart';
import '../utils/constants.dart';

class MovieRepository {
  final TMDBService _apiService;
  final AppDatabase _database;
  final Connectivity _connectivity;
  final Logger _logger = Logger();

  MovieRepository({
    required TMDBService apiService,
    required AppDatabase database,
    Connectivity? connectivity,
  })  : _apiService = apiService,
        _database = database,
        _connectivity = connectivity ?? Connectivity();

  // Check network connectivity
  Future<bool> get isConnected async {
    final result = await _connectivity.checkConnectivity();
    return result != ConnectivityResult.none;
  }

  // Get trending movies
  Future<List<api.Movie>> getTrendingMovies({bool forceRefresh = false}) async {
    try {
      final connected = await isConnected;

      if (connected && forceRefresh) {
        // Fetch from API and cache
        final response = await _apiService.getTrendingMovies(
          AppConstants.apiKey,
          1,
        );

        // Convert to database entities
        final moviesToCache = response.results.map((movie) {
          return MoviesCompanion(
            id: Value(movie.id),
            title: Value(movie.title),
            overview: Value(movie.overview),
            posterPath: Value(movie.posterPath),
            backdropPath: Value(movie.backdropPath),
            releaseDate: Value(movie.releaseDate),
            voteAverage: Value(movie.voteAverage),
            voteCount: Value(movie.voteCount),
            popularity: Value(movie.popularity),
            genreIds: Value(movie.genreIds != null
                ? jsonEncode(movie.genreIds)
                : null),
            type: const Value('trending'),
            cachedAt: Value(DateTime.now()),
          );
        }).toList();

        await _database.insertMovies(moviesToCache);
        return response.results;
      } else {
        // Load from local database
        final cachedMovies = await _database.getMoviesByType('trending');
        if (cachedMovies.isNotEmpty) {
          return _convertToMovies(cachedMovies);
        }

        // If no cache and offline, return empty
        if (!connected) {
          return [];
        }

        // If connected but no cache, fetch from API
        final response = await _apiService.getTrendingMovies(
          AppConstants.apiKey,
          1,
        );

        // Cache the results
        final moviesToCache = response.results.map((movie) {
          return MoviesCompanion(
            id: Value(movie.id),
            title: Value(movie.title),
            overview: Value(movie.overview),
            posterPath: Value(movie.posterPath),
            backdropPath: Value(movie.backdropPath),
            releaseDate: Value(movie.releaseDate),
            voteAverage: Value(movie.voteAverage),
            voteCount: Value(movie.voteCount),
            popularity: Value(movie.popularity),
            genreIds: Value(movie.genreIds != null
                ? jsonEncode(movie.genreIds)
                : null),
            type: const Value('trending'),
            cachedAt: Value(DateTime.now()),
          );
        }).toList();

        await _database.insertMovies(moviesToCache);
        return response.results;
      }
    } catch (e) {
      _logger.e('Error getting trending movies: $e');
      // Try to return cached data
      final cachedMovies = await _database.getMoviesByType('trending');
      return _convertToMovies(cachedMovies);
    }
  }

  // Get now playing movies
  Future<List<api.Movie>> getNowPlayingMovies({bool forceRefresh = false}) async {
    try {
      final connected = await isConnected;

      if (connected && forceRefresh) {
        final response = await _apiService.getNowPlayingMovies(
          AppConstants.apiKey,
          1,
        );

        final moviesToCache = response.results.map((movie) {
          return MoviesCompanion(
            id: Value(movie.id),
            title: Value(movie.title),
            overview: Value(movie.overview),
            posterPath: Value(movie.posterPath),
            backdropPath: Value(movie.backdropPath),
            releaseDate: Value(movie.releaseDate),
            voteAverage: Value(movie.voteAverage),
            voteCount: Value(movie.voteCount),
            popularity: Value(movie.popularity),
            genreIds: Value(movie.genreIds != null
                ? jsonEncode(movie.genreIds)
                : null),
            type: const Value('now_playing'),
            cachedAt: Value(DateTime.now()),
          );
        }).toList();

        await _database.insertMovies(moviesToCache);
        return response.results;
      } else {
        final cachedMovies = await _database.getMoviesByType('now_playing');
        if (cachedMovies.isNotEmpty) {
          return _convertToMovies(cachedMovies);
        }

        if (!connected) {
          return [];
        }

        final response = await _apiService.getNowPlayingMovies(
          AppConstants.apiKey,
          1,
        );

        final moviesToCache = response.results.map((movie) {
          return MoviesCompanion(
            id: Value(movie.id),
            title: Value(movie.title),
            overview: Value(movie.overview),
            posterPath: Value(movie.posterPath),
            backdropPath: Value(movie.backdropPath),
            releaseDate: Value(movie.releaseDate),
            voteAverage: Value(movie.voteAverage),
            voteCount: Value(movie.voteCount),
            popularity: Value(movie.popularity),
            genreIds: Value(movie.genreIds != null
                ? jsonEncode(movie.genreIds)
                : null),
            type: const Value('now_playing'),
            cachedAt: Value(DateTime.now()),
          );
        }).toList();

        await _database.insertMovies(moviesToCache);
        return response.results;
      }
    } catch (e) {
      _logger.e('Error getting now playing movies: $e');
      final cachedMovies = await _database.getMoviesByType('now_playing');
      return _convertToMovies(cachedMovies);
    }
  }

  // Search movies
  Future<List<api.Movie>> searchMovies(String query) async {
    try {
      if (query.isEmpty) return [];

      final connected = await isConnected;
      if (!connected) {
        // Return empty for offline search - could implement local search here
        return [];
      }

      final response = await _apiService.searchMovies(
        AppConstants.apiKey,
        query,
        1,
      );

      // Cache search results
      final moviesToCache = response.results.map((movie) {
        return MoviesCompanion(
          id: Value(movie.id),
          title: Value(movie.title),
          overview: Value(movie.overview),
          posterPath: Value(movie.posterPath),
          backdropPath: Value(movie.backdropPath),
          releaseDate: Value(movie.releaseDate),
          voteAverage: Value(movie.voteAverage),
          voteCount: Value(movie.voteCount),
          popularity: Value(movie.popularity),
          genreIds: Value(
              movie.genreIds != null ? jsonEncode(movie.genreIds) : null),
          type: const Value('search'),
          cachedAt: Value(DateTime.now()),
        );
      }).toList();

      await _database.insertMovies(moviesToCache);
      return response.results;
    } catch (e) {
      _logger.e('Error searching movies: $e');
      return [];
    }
  }

  // Get movie details
  Future<MovieDetails?> getMovieDetails(int movieId) async {
    try {
      final connected = await isConnected;
      if (!connected) {
        return null;
      }

      return await _apiService.getMovieDetails(movieId, AppConstants.apiKey);
    } catch (e) {
      _logger.e('Error getting movie details: $e');
      return null;
    }
  }

  // Bookmark operations
  Future<void> toggleBookmark(int movieId, bool isBookmarked) async {
    await _database.toggleBookmark(movieId, isBookmarked);
  }

  Future<List<api.Movie>> getBookmarkedMovies() async {
    final bookmarked = await _database.getBookmarkedMovies();
    return _convertToMovies(bookmarked);
  }

  Future<bool> isMovieBookmarked(int movieId) async {
    final movie = await _database.getMovieById(movieId);
    return movie?.isBookmarked ?? false;
  }

  // Convert database entity to Movie model
  List<api.Movie> _convertToMovies(List<Movy> dbMovies) {
    return dbMovies.map((dbMovie) {
      List<int>? genreIds;
      final genreIdsString = dbMovie.genreIds;
      if (genreIdsString != null) {
        try {
          genreIds = (jsonDecode(genreIdsString) as List)
              .map((e) => e as int)
              .toList();
        } catch (e) {
          genreIds = null;
        }
      }

      return api.Movie(
        id: dbMovie.id,
        title: dbMovie.title,
        overview: dbMovie.overview,
        posterPath: dbMovie.posterPath,
        backdropPath: dbMovie.backdropPath,
        releaseDate: dbMovie.releaseDate,
        voteAverage: dbMovie.voteAverage,
        voteCount: dbMovie.voteCount,
        popularity: dbMovie.popularity,
        genreIds: genreIds,
      );
    }).toList();
  }
}

