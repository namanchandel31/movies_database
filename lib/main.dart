import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
// import 'dart:io';
import 'package:app_links/app_links.dart';
import 'package:dio/dio.dart';
// import 'package:sqlite3_flutter_libs/sqlite3_flutter_libs.dart';
import 'core/database/app_database.dart';
import 'services/tmdb_service.dart';
import 'repositories/movie_repository.dart';
import 'viewmodels/home_viewmodel.dart';
import 'viewmodels/search_viewmodel.dart';
import 'viewmodels/bookmarks_viewmodel.dart';
import 'viewmodels/movie_details_viewmodel.dart';
import 'views/main_navigation_screen.dart';
import 'views/details/movie_details_screen.dart';
import 'utils/constants.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // // Initialize SQLite native libraries for Android
  // if (Platform.isAndroid) {
  //   await applyWorkaroundToOpenSqlite3OnOldAndroidVersions();
  // }

  // Initialize database
  final database = AppDatabase();

  // Initialize Dio and TMDB Service
  final dio = Dio();
  final tmdbService = TMDBService(dio);

  // Initialize repository
  final movieRepository = MovieRepository(
    apiService: tmdbService,
    database: database,
  );

  runApp(
    MultiProvider(
      providers: [
        // Repositories
        Provider<MovieRepository>.value(value: movieRepository),
        // ViewModels
        ChangeNotifierProvider(
          create: (_) => HomeViewModel(movieRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => SearchViewModel(movieRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => BookmarksViewModel(movieRepository),
        ),
      ],
      child: const MoviesApp(),
    ),
  );
}

class MoviesApp extends StatefulWidget {
  const MoviesApp({super.key});

  @override
  State<MoviesApp> createState() => _MoviesAppState();
}

class _MoviesAppState extends State<MoviesApp> {
  StreamSubscription? _linkSubscription;
  late AppLinks _appLinks;

  @override
  void initState() {
    super.initState();
    _appLinks = AppLinks();
    _initDeepLinking();
    _handleInitialLink();
  }

  void _initDeepLinking() {
    _linkSubscription = _appLinks.uriLinkStream.listen(
      (Uri uri) {
        _handleDeepLink(uri.toString());
      },
      onError: (err) {
        debugPrint('Deep link error: $err');
      },
    );
  }

  Future<void> _handleInitialLink() async {
    try {
      final initialUri = await _appLinks.getInitialLink();
      if (initialUri != null) {
        _handleDeepLink(initialUri.toString());
      }
    } catch (e) {
      debugPrint('Error getting initial link: $e');
    }
  }

  void _handleDeepLink(String? link) {
    if (link == null) return;

    debugPrint('Deep link received: $link');

    // Parse deep link: moviesapp://movie/{movieId}
    final uri = Uri.parse(link);
    if (uri.scheme == AppConstants.deepLinkScheme &&
        uri.host == AppConstants.deepLinkHost) {
      final movieIdString = uri.pathSegments.isNotEmpty
          ? uri.pathSegments.first
          : null;

      if (movieIdString != null) {
        final movieId = int.tryParse(movieIdString);
        if (movieId != null) {
          // Navigate to movie details
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final context = navigatorKey.currentContext;
            if (context != null) {
              final repository = Provider.of<MovieRepository>(context, listen: false);
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => ChangeNotifierProvider(
                    create: (_) => MovieDetailsViewModel(repository, movieId),
                    child: MovieDetailsScreen(movieId: movieId),
                  ),
                ),
              );
            }
          });
        }
      }
    }
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Movies Database',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF1A1A1A),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF4CAF50), // Green accent
          secondary: Color(0xFF4CAF50),
          surface: Color(0xFF2A2A2A),
          background: Color(0xFF1A1A1A),
          onPrimary: Colors.white,
          onSecondary: Colors.white,
          onSurface: Colors.white,
          onBackground: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1A1A1A),
          elevation: 0,
          iconTheme: IconThemeData(color: Colors.white),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Color(0xFF2A2A2A),
          selectedItemColor: Color(0xFF4CAF50),
          unselectedItemColor: Colors.grey,
          type: BottomNavigationBarType.fixed,
        ),
      ),
      navigatorKey: navigatorKey,
      home: const MainNavigationScreen(),
    );
  }
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
