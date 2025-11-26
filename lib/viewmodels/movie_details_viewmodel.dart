import 'package:flutter/foundation.dart';
import '../models/api/movie_details.dart';
import '../repositories/movie_repository.dart';

class MovieDetailsViewModel extends ChangeNotifier {
  final MovieRepository _repository;
  final int movieId;

  MovieDetailsViewModel(this._repository, this.movieId);

  MovieDetails? _movieDetails;
  bool _isLoading = false;
  String? _error;
  bool _isBookmarked = false;

  MovieDetails? get movieDetails => _movieDetails;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isBookmarked => _isBookmarked;

  Future<void> loadMovieDetails() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _movieDetails = await _repository.getMovieDetails(movieId);
      _isBookmarked = await _repository.isMovieBookmarked(movieId);
      if (_movieDetails == null) {
        _error = 'Movie details not found';
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleBookmark() async {
    _isBookmarked = !_isBookmarked;
    notifyListeners();
    await _repository.toggleBookmark(movieId, _isBookmarked);
  }
}

