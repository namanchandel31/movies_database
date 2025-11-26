class AppConstants {
  // TMDB API
  static const String baseUrl = 'https://api.themoviedb.org/3';
  static const String imageBaseUrl = 'https://image.tmdb.org/t/p/w500';
  static const String imageBaseUrlOriginal = 'https://image.tmdb.org/t/p/original';
  
  // API Key - IMPORTANT: Replace with your actual TMDB API key
  // Get your free API key from: https://www.themoviedb.org/settings/api
  static const String apiKey = '47a9b3fa3471979fa35d765154dbab0e';
  
  // Database
  static const String databaseName = 'movies_database.db';
  
  // Deep Links
  static const String deepLinkScheme = 'moviesapp';
  static const String deepLinkHost = 'movie';
  
  // Date Formats
  static const String dateFormat = 'yyyy-MM-dd';
  static const String displayDateFormat = 'MMM dd, yyyy';
}

