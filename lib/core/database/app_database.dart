import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../../utils/constants.dart';

part 'app_database.g.dart';

class Movies extends Table {
  IntColumn get id => integer()();
  TextColumn get title => text()();
  TextColumn? get overview => text().nullable()();
  TextColumn? get posterPath => text().nullable()();
  TextColumn? get backdropPath => text().nullable()();
  TextColumn? get releaseDate => text().nullable()();
  RealColumn? get voteAverage => real().nullable()();
  IntColumn? get voteCount => integer().nullable()();
  RealColumn? get popularity => real().nullable()();
  TextColumn? get genreIds => text().nullable()(); // Store as JSON string
  BoolColumn get isBookmarked => boolean().withDefault(const Constant(false))();
  DateTimeColumn get cachedAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn? get type => text().nullable()(); // 'trending', 'now_playing', 'search'

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [Movies])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  // Movies
  Future<List<Movy>> getAllMovies() => select(movies).get();
  
  Future<List<Movy>> getMoviesByType(String type) {
    return (select(movies)..where((m) => m.type.equals(type))).get();
  }

  Future<Movy?> getMovieById(int id) {
    return (select(movies)..where((m) => m.id.equals(id))).getSingleOrNull();
  }

  Future<int> insertMovie(MoviesCompanion movie) {
    return into(movies).insertOnConflictUpdate(movie);
  }

  Future<void> insertMovies(List<MoviesCompanion> moviesList) async {
    await batch((batch) {
      batch.insertAllOnConflictUpdate(movies, moviesList);
    });
  }

  Future<List<Movy>> getBookmarkedMovies() {
    return (select(movies)..where((m) => m.isBookmarked.equals(true))).get();
  }

  Future<void> toggleBookmark(int movieId, bool isBookmarked) {
    return (update(movies)..where((m) => m.id.equals(movieId)))
        .write(MoviesCompanion(isBookmarked: Value(isBookmarked)));
  }

  Future<void> clearOldCache({Duration maxAge = const Duration(days: 1)}) {
    final cutoff = DateTime.now().subtract(maxAge);
    return (delete(movies)..where((m) => m.cachedAt.isSmallerThanValue(cutoff)))
        .go();
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, AppConstants.databaseName));
    return NativeDatabase(file);
  });
}

