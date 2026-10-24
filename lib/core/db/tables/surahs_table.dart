import 'package:drift/drift.dart';

@DataClassName('SurahData')
class Surahs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get number => integer().unique()();
  TextColumn get nameArabic => text()();
  TextColumn get nameEnglish => text()();
  TextColumn get nameTranslation => text()();
  TextColumn get revelationType => text()(); // 'Meccan' or 'Medinan'
  IntColumn get ayahCount => integer()();
  IntColumn get pageNumber => integer()();
}
