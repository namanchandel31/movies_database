import 'package:flutter/foundation.dart';
import '../models/api/movie.dart' as api;
import '../repositories/movie_repository.dart';

class BookmarksViewModel extends ChangeNotifier {
  final MovieRepository _repository;

  BookmarksViewModel(this._repository);

  List<api.Movie> _bookmarkedMovies = [];
  bool _isLoading = false;
  String? _error;

  List<api.Movie> get bookmarkedMovies => _bookmarkedMovies;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadBookmarks() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _bookmarkedMovies = await _repository.getBookmarkedMovies();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> removeBookmark(int movieId) async {
    await _repository.toggleBookmark(movieId, false);
    await loadBookmarks();
  }

  Future<void> refresh() async {
    await loadBookmarks();
  }
}

