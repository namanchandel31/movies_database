import 'package:flutter/foundation.dart';
import '../models/api/movie.dart' as api;
import '../repositories/movie_repository.dart';

class HomeViewModel extends ChangeNotifier {
  final MovieRepository _repository;

  HomeViewModel(this._repository);

  List<api.Movie> _trendingMovies = [];
  List<api.Movie> _nowPlayingMovies = [];
  bool _isLoading = false;
  String? _error;

  List<api.Movie> get trendingMovies => _trendingMovies;
  List<api.Movie> get nowPlayingMovies => _nowPlayingMovies;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadMovies({bool forceRefresh = false}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _repository.getTrendingMovies(forceRefresh: forceRefresh),
        _repository.getNowPlayingMovies(forceRefresh: forceRefresh),
      ]);

      _trendingMovies = results[0];
      _nowPlayingMovies = results[1];
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshMovies() async {
    await loadMovies(forceRefresh: true);
  }
}

