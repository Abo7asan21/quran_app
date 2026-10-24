import 'package:drift/drift.dart';

@DataClassName('AyahData')
class Ayahs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get surahNumber => integer()();
  IntColumn get ayahNumber => integer()();
  TextColumn get textUthmani => text()();
  TextColumn get textSimple => text()();
  TextColumn get textEnglish => text().nullable()();
  IntColumn get pageNumber => integer()();
  IntColumn get juzNumber => integer()();
  IntColumn get hizbNumber => integer().withDefault(const Constant(1))();
  IntColumn get rubNumber => integer().withDefault(const Constant(1))();
  BoolColumn get sajdah => boolean().withDefault(const Constant(false))();
}
