import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/api/movie.dart' as api;
import '../repositories/movie_repository.dart';

class SearchViewModel extends ChangeNotifier {
  final MovieRepository _repository;

  SearchViewModel(this._repository);

  List<api.Movie> _searchResults = [];
  bool _isLoading = false;
  String? _error;
  String _query = '';

  List<api.Movie> get searchResults => _searchResults;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get query => _query;

  Timer? _debounceTimer;

  void search(String query) {
    _query = query;

    // Cancel previous timer
    _debounceTimer?.cancel();

    if (query.isEmpty) {
      _searchResults = [];
      _isLoading = false;
      _error = null;
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    // Debounce: wait 500ms after user stops typing
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      _performSearch(query);
    });
  }

  Future<void> _performSearch(String query) async {
    try {
      _searchResults = await _repository.searchMovies(query);
      _error = null;
    } catch (e) {
      _error = e.toString();
      _searchResults = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearSearch() {
    _query = '';
    _searchResults = [];
    _isLoading = false;
    _error = null;
    _debounceTimer?.cancel();
    notifyListeners();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}

