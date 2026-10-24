import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'tables/bookmarks_table.dart';

part 'user_database.g.dart';

@DriftDatabase(tables: [Bookmarks])
class UserDatabase extends _$UserDatabase {
  UserDatabase([QueryExecutor? e]) : super(e ?? _openConnection());

  @override
  int get schemaVersion => 1;

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'user_db');
  }
}
