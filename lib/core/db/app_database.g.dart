// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $SurahsTable extends Surahs with TableInfo<$SurahsTable, SurahData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SurahsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
      'number', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _nameArabicMeta =
      const VerificationMeta('nameArabic');
  @override
  late final GeneratedColumn<String> nameArabic = GeneratedColumn<String>(
      'name_arabic', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameEnglishMeta =
      const VerificationMeta('nameEnglish');
  @override
  late final GeneratedColumn<String> nameEnglish = GeneratedColumn<String>(
      'name_english', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameTranslationMeta =
      const VerificationMeta('nameTranslation');
  @override
  late final GeneratedColumn<String> nameTranslation = GeneratedColumn<String>(
      'name_translation', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _revelationTypeMeta =
      const VerificationMeta('revelationType');
  @override
  late final GeneratedColumn<String> revelationType = GeneratedColumn<String>(
      'revelation_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _ayahCountMeta =
      const VerificationMeta('ayahCount');
  @override
  late final GeneratedColumn<int> ayahCount = GeneratedColumn<int>(
      'ayah_count', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _pageNumberMeta =
      const VerificationMeta('pageNumber');
  @override
  late final GeneratedColumn<int> pageNumber = GeneratedColumn<int>(
      'page_number', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        number,
        nameArabic,
        nameEnglish,
        nameTranslation,
        revelationType,
        ayahCount,
        pageNumber
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'surahs';
  @override
  VerificationContext validateIntegrity(Insertable<SurahData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('number')) {
      context.handle(_numberMeta,
          number.isAcceptableOrUnknown(data['number']!, _numberMeta));
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('name_arabic')) {
      context.handle(
          _nameArabicMeta,
          nameArabic.isAcceptableOrUnknown(
              data['name_arabic']!, _nameArabicMeta));
    } else if (isInserting) {
      context.missing(_nameArabicMeta);
    }
    if (data.containsKey('name_english')) {
      context.handle(
          _nameEnglishMeta,
          nameEnglish.isAcceptableOrUnknown(
              data['name_english']!, _nameEnglishMeta));
    } else if (isInserting) {
      context.missing(_nameEnglishMeta);
    }
    if (data.containsKey('name_translation')) {
      context.handle(
          _nameTranslationMeta,
          nameTranslation.isAcceptableOrUnknown(
              data['name_translation']!, _nameTranslationMeta));
    } else if (isInserting) {
      context.missing(_nameTranslationMeta);
    }
    if (data.containsKey('revelation_type')) {
      context.handle(
          _revelationTypeMeta,
          revelationType.isAcceptableOrUnknown(
              data['revelation_type']!, _revelationTypeMeta));
    } else if (isInserting) {
      context.missing(_revelationTypeMeta);
    }
    if (data.containsKey('ayah_count')) {
      context.handle(_ayahCountMeta,
          ayahCount.isAcceptableOrUnknown(data['ayah_count']!, _ayahCountMeta));
    } else if (isInserting) {
      context.missing(_ayahCountMeta);
    }
    if (data.containsKey('page_number')) {
      context.handle(
          _pageNumberMeta,
          pageNumber.isAcceptableOrUnknown(
              data['page_number']!, _pageNumberMeta));
    } else if (isInserting) {
      context.missing(_pageNumberMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SurahData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SurahData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      number: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}number'])!,
      nameArabic: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name_arabic'])!,
      nameEnglish: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name_english'])!,
      nameTranslation: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}name_translation'])!,
      revelationType: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}revelation_type'])!,
      ayahCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}ayah_count'])!,
      pageNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}page_number'])!,
    );
  }

  @override
  $SurahsTable createAlias(String alias) {
    return $SurahsTable(attachedDatabase, alias);
  }
}

class SurahData extends DataClass implements Insertable<SurahData> {
  final int id;
  final int number;
  final String nameArabic;
  final String nameEnglish;
  final String nameTranslation;
  final String revelationType;
  final int ayahCount;
  final int pageNumber;
  const SurahData(
      {required this.id,
      required this.number,
      required this.nameArabic,
      required this.nameEnglish,
      required this.nameTranslation,
      required this.revelationType,
      required this.ayahCount,
      required this.pageNumber});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['number'] = Variable<int>(number);
    map['name_arabic'] = Variable<String>(nameArabic);
    map['name_english'] = Variable<String>(nameEnglish);
    map['name_translation'] = Variable<String>(nameTranslation);
    map['revelation_type'] = Variable<String>(revelationType);
    map['ayah_count'] = Variable<int>(ayahCount);
    map['page_number'] = Variable<int>(pageNumber);
    return map;
  }

  SurahsCompanion toCompanion(bool nullToAbsent) {
    return SurahsCompanion(
      id: Value(id),
      number: Value(number),
      nameArabic: Value(nameArabic),
      nameEnglish: Value(nameEnglish),
      nameTranslation: Value(nameTranslation),
      revelationType: Value(revelationType),
      ayahCount: Value(ayahCount),
      pageNumber: Value(pageNumber),
    );
  }

  factory SurahData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SurahData(
      id: serializer.fromJson<int>(json['id']),
      number: serializer.fromJson<int>(json['number']),
      nameArabic: serializer.fromJson<String>(json['nameArabic']),
      nameEnglish: serializer.fromJson<String>(json['nameEnglish']),
      nameTranslation: serializer.fromJson<String>(json['nameTranslation']),
      revelationType: serializer.fromJson<String>(json['revelationType']),
      ayahCount: serializer.fromJson<int>(json['ayahCount']),
      pageNumber: serializer.fromJson<int>(json['pageNumber']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'number': serializer.toJson<int>(number),
      'nameArabic': serializer.toJson<String>(nameArabic),
      'nameEnglish': serializer.toJson<String>(nameEnglish),
      'nameTranslation': serializer.toJson<String>(nameTranslation),
      'revelationType': serializer.toJson<String>(revelationType),
      'ayahCount': serializer.toJson<int>(ayahCount),
      'pageNumber': serializer.toJson<int>(pageNumber),
    };
  }

  SurahData copyWith(
          {int? id,
          int? number,
          String? nameArabic,
          String? nameEnglish,
          String? nameTranslation,
          String? revelationType,
          int? ayahCount,
          int? pageNumber}) =>
      SurahData(
        id: id ?? this.id,
        number: number ?? this.number,
        nameArabic: nameArabic ?? this.nameArabic,
        nameEnglish: nameEnglish ?? this.nameEnglish,
        nameTranslation: nameTranslation ?? this.nameTranslation,
        revelationType: revelationType ?? this.revelationType,
        ayahCount: ayahCount ?? this.ayahCount,
        pageNumber: pageNumber ?? this.pageNumber,
      );
  SurahData copyWithCompanion(SurahsCompanion data) {
    return SurahData(
      id: data.id.present ? data.id.value : this.id,
      number: data.number.present ? data.number.value : this.number,
      nameArabic:
          data.nameArabic.present ? data.nameArabic.value : this.nameArabic,
      nameEnglish:
          data.nameEnglish.present ? data.nameEnglish.value : this.nameEnglish,
      nameTranslation: data.nameTranslation.present
          ? data.nameTranslation.value
          : this.nameTranslation,
      revelationType: data.revelationType.present
          ? data.revelationType.value
          : this.revelationType,
      ayahCount: data.ayahCount.present ? data.ayahCount.value : this.ayahCount,
      pageNumber:
          data.pageNumber.present ? data.pageNumber.value : this.pageNumber,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SurahData(')
          ..write('id: $id, ')
          ..write('number: $number, ')
          ..write('nameArabic: $nameArabic, ')
          ..write('nameEnglish: $nameEnglish, ')
          ..write('nameTranslation: $nameTranslation, ')
          ..write('revelationType: $revelationType, ')
          ..write('ayahCount: $ayahCount, ')
          ..write('pageNumber: $pageNumber')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, number, nameArabic, nameEnglish,
      nameTranslation, revelationType, ayahCount, pageNumber);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SurahData &&
          other.id == this.id &&
          other.number == this.number &&
          other.nameArabic == this.nameArabic &&
          other.nameEnglish == this.nameEnglish &&
          other.nameTranslation == this.nameTranslation &&
          other.revelationType == this.revelationType &&
          other.ayahCount == this.ayahCount &&
          other.pageNumber == this.pageNumber);
}

class SurahsCompanion extends UpdateCompanion<SurahData> {
  final Value<int> id;
  final Value<int> number;
  final Value<String> nameArabic;
  final Value<String> nameEnglish;
  final Value<String> nameTranslation;
  final Value<String> revelationType;
  final Value<int> ayahCount;
  final Value<int> pageNumber;
  const SurahsCompanion({
    this.id = const Value.absent(),
    this.number = const Value.absent(),
    this.nameArabic = const Value.absent(),
    this.nameEnglish = const Value.absent(),
    this.nameTranslation = const Value.absent(),
    this.revelationType = const Value.absent(),
    this.ayahCount = const Value.absent(),
    this.pageNumber = const Value.absent(),
  });
  SurahsCompanion.insert({
    this.id = const Value.absent(),
    required int number,
    required String nameArabic,
    required String nameEnglish,
    required String nameTranslation,
    required String revelationType,
    required int ayahCount,
    required int pageNumber,
  })  : number = Value(number),
        nameArabic = Value(nameArabic),
        nameEnglish = Value(nameEnglish),
        nameTranslation = Value(nameTranslation),
        revelationType = Value(revelationType),
        ayahCount = Value(ayahCount),
        pageNumber = Value(pageNumber);
  static Insertable<SurahData> custom({
    Expression<int>? id,
    Expression<int>? number,
    Expression<String>? nameArabic,
    Expression<String>? nameEnglish,
    Expression<String>? nameTranslation,
    Expression<String>? revelationType,
    Expression<int>? ayahCount,
    Expression<int>? pageNumber,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (number != null) 'number': number,
      if (nameArabic != null) 'name_arabic': nameArabic,
      if (nameEnglish != null) 'name_english': nameEnglish,
      if (nameTranslation != null) 'name_translation': nameTranslation,
      if (revelationType != null) 'revelation_type': revelationType,
      if (ayahCount != null) 'ayah_count': ayahCount,
      if (pageNumber != null) 'page_number': pageNumber,
    });
  }

  SurahsCompanion copyWith(
      {Value<int>? id,
      Value<int>? number,
      Value<String>? nameArabic,
      Value<String>? nameEnglish,
      Value<String>? nameTranslation,
      Value<String>? revelationType,
      Value<int>? ayahCount,
      Value<int>? pageNumber}) {
    return SurahsCompanion(
      id: id ?? this.id,
      number: number ?? this.number,
      nameArabic: nameArabic ?? this.nameArabic,
      nameEnglish: nameEnglish ?? this.nameEnglish,
      nameTranslation: nameTranslation ?? this.nameTranslation,
      revelationType: revelationType ?? this.revelationType,
      ayahCount: ayahCount ?? this.ayahCount,
      pageNumber: pageNumber ?? this.pageNumber,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (nameArabic.present) {
      map['name_arabic'] = Variable<String>(nameArabic.value);
    }
    if (nameEnglish.present) {
      map['name_english'] = Variable<String>(nameEnglish.value);
    }
    if (nameTranslation.present) {
      map['name_translation'] = Variable<String>(nameTranslation.value);
    }
    if (revelationType.present) {
      map['revelation_type'] = Variable<String>(revelationType.value);
    }
    if (ayahCount.present) {
      map['ayah_count'] = Variable<int>(ayahCount.value);
    }
    if (pageNumber.present) {
      map['page_number'] = Variable<int>(pageNumber.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SurahsCompanion(')
          ..write('id: $id, ')
          ..write('number: $number, ')
          ..write('nameArabic: $nameArabic, ')
          ..write('nameEnglish: $nameEnglish, ')
          ..write('nameTranslation: $nameTranslation, ')
          ..write('revelationType: $revelationType, ')
          ..write('ayahCount: $ayahCount, ')
          ..write('pageNumber: $pageNumber')
          ..write(')'))
        .toString();
  }
}

class $AyahsTable extends Ayahs with TableInfo<$AyahsTable, AyahData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AyahsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _surahNumberMeta =
      const VerificationMeta('surahNumber');
  @override
  late final GeneratedColumn<int> surahNumber = GeneratedColumn<int>(
      'surah_number', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _ayahNumberMeta =
      const VerificationMeta('ayahNumber');
  @override
  late final GeneratedColumn<int> ayahNumber = GeneratedColumn<int>(
      'ayah_number', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _textUthmaniMeta =
      const VerificationMeta('textUthmani');
  @override
  late final GeneratedColumn<String> textUthmani = GeneratedColumn<String>(
      'text_uthmani', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _textSimpleMeta =
      const VerificationMeta('textSimple');
  @override
  late final GeneratedColumn<String> textSimple = GeneratedColumn<String>(
      'text_simple', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _textEnglishMeta =
      const VerificationMeta('textEnglish');
  @override
  late final GeneratedColumn<String> textEnglish = GeneratedColumn<String>(
      'text_english', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _pageNumberMeta =
      const VerificationMeta('pageNumber');
  @override
  late final GeneratedColumn<int> pageNumber = GeneratedColumn<int>(
      'page_number', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _juzNumberMeta =
      const VerificationMeta('juzNumber');
  @override
  late final GeneratedColumn<int> juzNumber = GeneratedColumn<int>(
      'juz_number', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _hizbNumberMeta =
      const VerificationMeta('hizbNumber');
  @override
  late final GeneratedColumn<int> hizbNumber = GeneratedColumn<int>(
      'hizb_number', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _rubNumberMeta =
      const VerificationMeta('rubNumber');
  @override
  late final GeneratedColumn<int> rubNumber = GeneratedColumn<int>(
      'rub_number', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _sajdahMeta = const VerificationMeta('sajdah');
  @override
  late final GeneratedColumn<bool> sajdah = GeneratedColumn<bool>(
      'sajdah', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("sajdah" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        surahNumber,
        ayahNumber,
        textUthmani,
        textSimple,
        textEnglish,
        pageNumber,
        juzNumber,
        hizbNumber,
        rubNumber,
        sajdah
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ayahs';
  @override
  VerificationContext validateIntegrity(Insertable<AyahData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('surah_number')) {
      context.handle(
          _surahNumberMeta,
          surahNumber.isAcceptableOrUnknown(
              data['surah_number']!, _surahNumberMeta));
    } else if (isInserting) {
      context.missing(_surahNumberMeta);
    }
    if (data.containsKey('ayah_number')) {
      context.handle(
          _ayahNumberMeta,
          ayahNumber.isAcceptableOrUnknown(
              data['ayah_number']!, _ayahNumberMeta));
    } else if (isInserting) {
      context.missing(_ayahNumberMeta);
    }
    if (data.containsKey('text_uthmani')) {
      context.handle(
          _textUthmaniMeta,
          textUthmani.isAcceptableOrUnknown(
              data['text_uthmani']!, _textUthmaniMeta));
    } else if (isInserting) {
      context.missing(_textUthmaniMeta);
    }
    if (data.containsKey('text_simple')) {
      context.handle(
          _textSimpleMeta,
          textSimple.isAcceptableOrUnknown(
              data['text_simple']!, _textSimpleMeta));
    } else if (isInserting) {
      context.missing(_textSimpleMeta);
    }
    if (data.containsKey('text_english')) {
      context.handle(
          _textEnglishMeta,
          textEnglish.isAcceptableOrUnknown(
              data['text_english']!, _textEnglishMeta));
    }
    if (data.containsKey('page_number')) {
      context.handle(
          _pageNumberMeta,
          pageNumber.isAcceptableOrUnknown(
              data['page_number']!, _pageNumberMeta));
    } else if (isInserting) {
      context.missing(_pageNumberMeta);
    }
    if (data.containsKey('juz_number')) {
      context.handle(_juzNumberMeta,
          juzNumber.isAcceptableOrUnknown(data['juz_number']!, _juzNumberMeta));
    } else if (isInserting) {
      context.missing(_juzNumberMeta);
    }
    if (data.containsKey('hizb_number')) {
      context.handle(
          _hizbNumberMeta,
          hizbNumber.isAcceptableOrUnknown(
              data['hizb_number']!, _hizbNumberMeta));
    }
    if (data.containsKey('rub_number')) {
      context.handle(_rubNumberMeta,
          rubNumber.isAcceptableOrUnknown(data['rub_number']!, _rubNumberMeta));
    }
    if (data.containsKey('sajdah')) {
      context.handle(_sajdahMeta,
          sajdah.isAcceptableOrUnknown(data['sajdah']!, _sajdahMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AyahData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AyahData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      surahNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}surah_number'])!,
      ayahNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}ayah_number'])!,
      textUthmani: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}text_uthmani'])!,
      textSimple: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}text_simple'])!,
      textEnglish: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}text_english']),
      pageNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}page_number'])!,
      juzNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}juz_number'])!,
      hizbNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}hizb_number'])!,
      rubNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}rub_number'])!,
      sajdah: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}sajdah'])!,
    );
  }

  @override
  $AyahsTable createAlias(String alias) {
    return $AyahsTable(attachedDatabase, alias);
  }
}

class AyahData extends DataClass implements Insertable<AyahData> {
  final int id;
  final int surahNumber;
  final int ayahNumber;
  final String textUthmani;
  final String textSimple;
  final String? textEnglish;
  final int pageNumber;
  final int juzNumber;
  final int hizbNumber;
  final int rubNumber;
  final bool sajdah;
  const AyahData(
      {required this.id,
      required this.surahNumber,
      required this.ayahNumber,
      required this.textUthmani,
      required this.textSimple,
      this.textEnglish,
      required this.pageNumber,
      required this.juzNumber,
      required this.hizbNumber,
      required this.rubNumber,
      required this.sajdah});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['surah_number'] = Variable<int>(surahNumber);
    map['ayah_number'] = Variable<int>(ayahNumber);
    map['text_uthmani'] = Variable<String>(textUthmani);
    map['text_simple'] = Variable<String>(textSimple);
    if (!nullToAbsent || textEnglish != null) {
      map['text_english'] = Variable<String>(textEnglish);
    }
    map['page_number'] = Variable<int>(pageNumber);
    map['juz_number'] = Variable<int>(juzNumber);
    map['hizb_number'] = Variable<int>(hizbNumber);
    map['rub_number'] = Variable<int>(rubNumber);
    map['sajdah'] = Variable<bool>(sajdah);
    return map;
  }

  AyahsCompanion toCompanion(bool nullToAbsent) {
    return AyahsCompanion(
      id: Value(id),
      surahNumber: Value(surahNumber),
      ayahNumber: Value(ayahNumber),
      textUthmani: Value(textUthmani),
      textSimple: Value(textSimple),
      textEnglish: textEnglish == null && nullToAbsent
          ? const Value.absent()
          : Value(textEnglish),
      pageNumber: Value(pageNumber),
      juzNumber: Value(juzNumber),
      hizbNumber: Value(hizbNumber),
      rubNumber: Value(rubNumber),
      sajdah: Value(sajdah),
    );
  }

  factory AyahData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AyahData(
      id: serializer.fromJson<int>(json['id']),
      surahNumber: serializer.fromJson<int>(json['surahNumber']),
      ayahNumber: serializer.fromJson<int>(json['ayahNumber']),
      textUthmani: serializer.fromJson<String>(json['textUthmani']),
      textSimple: serializer.fromJson<String>(json['textSimple']),
      textEnglish: serializer.fromJson<String?>(json['textEnglish']),
      pageNumber: serializer.fromJson<int>(json['pageNumber']),
      juzNumber: serializer.fromJson<int>(json['juzNumber']),
      hizbNumber: serializer.fromJson<int>(json['hizbNumber']),
      rubNumber: serializer.fromJson<int>(json['rubNumber']),
      sajdah: serializer.fromJson<bool>(json['sajdah']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'surahNumber': serializer.toJson<int>(surahNumber),
      'ayahNumber': serializer.toJson<int>(ayahNumber),
      'textUthmani': serializer.toJson<String>(textUthmani),
      'textSimple': serializer.toJson<String>(textSimple),
      'textEnglish': serializer.toJson<String?>(textEnglish),
      'pageNumber': serializer.toJson<int>(pageNumber),
      'juzNumber': serializer.toJson<int>(juzNumber),
      'hizbNumber': serializer.toJson<int>(hizbNumber),
      'rubNumber': serializer.toJson<int>(rubNumber),
      'sajdah': serializer.toJson<bool>(sajdah),
    };
  }

  AyahData copyWith(
          {int? id,
          int? surahNumber,
          int? ayahNumber,
          String? textUthmani,
          String? textSimple,
          Value<String?> textEnglish = const Value.absent(),
          int? pageNumber,
          int? juzNumber,
          int? hizbNumber,
          int? rubNumber,
          bool? sajdah}) =>
      AyahData(
        id: id ?? this.id,
        surahNumber: surahNumber ?? this.surahNumber,
        ayahNumber: ayahNumber ?? this.ayahNumber,
        textUthmani: textUthmani ?? this.textUthmani,
        textSimple: textSimple ?? this.textSimple,
        textEnglish: textEnglish.present ? textEnglish.value : this.textEnglish,
        pageNumber: pageNumber ?? this.pageNumber,
        juzNumber: juzNumber ?? this.juzNumber,
        hizbNumber: hizbNumber ?? this.hizbNumber,
        rubNumber: rubNumber ?? this.rubNumber,
        sajdah: sajdah ?? this.sajdah,
      );
  AyahData copyWithCompanion(AyahsCompanion data) {
    return AyahData(
      id: data.id.present ? data.id.value : this.id,
      surahNumber:
          data.surahNumber.present ? data.surahNumber.value : this.surahNumber,
      ayahNumber:
          data.ayahNumber.present ? data.ayahNumber.value : this.ayahNumber,
      textUthmani:
          data.textUthmani.present ? data.textUthmani.value : this.textUthmani,
      textSimple:
          data.textSimple.present ? data.textSimple.value : this.textSimple,
      textEnglish:
          data.textEnglish.present ? data.textEnglish.value : this.textEnglish,
      pageNumber:
          data.pageNumber.present ? data.pageNumber.value : this.pageNumber,
      juzNumber: data.juzNumber.present ? data.juzNumber.value : this.juzNumber,
      hizbNumber:
          data.hizbNumber.present ? data.hizbNumber.value : this.hizbNumber,
      rubNumber: data.rubNumber.present ? data.rubNumber.value : this.rubNumber,
      sajdah: data.sajdah.present ? data.sajdah.value : this.sajdah,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AyahData(')
          ..write('id: $id, ')
          ..write('surahNumber: $surahNumber, ')
          ..write('ayahNumber: $ayahNumber, ')
          ..write('textUthmani: $textUthmani, ')
          ..write('textSimple: $textSimple, ')
          ..write('textEnglish: $textEnglish, ')
          ..write('pageNumber: $pageNumber, ')
          ..write('juzNumber: $juzNumber, ')
          ..write('hizbNumber: $hizbNumber, ')
          ..write('rubNumber: $rubNumber, ')
          ..write('sajdah: $sajdah')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      surahNumber,
      ayahNumber,
      textUthmani,
      textSimple,
      textEnglish,
      pageNumber,
      juzNumber,
      hizbNumber,
      rubNumber,
      sajdah);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AyahData &&
          other.id == this.id &&
          other.surahNumber == this.surahNumber &&
          other.ayahNumber == this.ayahNumber &&
          other.textUthmani == this.textUthmani &&
          other.textSimple == this.textSimple &&
          other.textEnglish == this.textEnglish &&
          other.pageNumber == this.pageNumber &&
          other.juzNumber == this.juzNumber &&
          other.hizbNumber == this.hizbNumber &&
          other.rubNumber == this.rubNumber &&
          other.sajdah == this.sajdah);
}

class AyahsCompanion extends UpdateCompanion<AyahData> {
  final Value<int> id;
  final Value<int> surahNumber;
  final Value<int> ayahNumber;
  final Value<String> textUthmani;
  final Value<String> textSimple;
  final Value<String?> textEnglish;
  final Value<int> pageNumber;
  final Value<int> juzNumber;
  final Value<int> hizbNumber;
  final Value<int> rubNumber;
  final Value<bool> sajdah;
  const AyahsCompanion({
    this.id = const Value.absent(),
    this.surahNumber = const Value.absent(),
    this.ayahNumber = const Value.absent(),
    this.textUthmani = const Value.absent(),
    this.textSimple = const Value.absent(),
    this.textEnglish = const Value.absent(),
    this.pageNumber = const Value.absent(),
    this.juzNumber = const Value.absent(),
    this.hizbNumber = const Value.absent(),
    this.rubNumber = const Value.absent(),
    this.sajdah = const Value.absent(),
  });
  AyahsCompanion.insert({
    this.id = const Value.absent(),
    required int surahNumber,
    required int ayahNumber,
    required String textUthmani,
    required String textSimple,
    this.textEnglish = const Value.absent(),
    required int pageNumber,
    required int juzNumber,
    this.hizbNumber = const Value.absent(),
    this.rubNumber = const Value.absent(),
    this.sajdah = const Value.absent(),
  })  : surahNumber = Value(surahNumber),
        ayahNumber = Value(ayahNumber),
        textUthmani = Value(textUthmani),
        textSimple = Value(textSimple),
        pageNumber = Value(pageNumber),
        juzNumber = Value(juzNumber);
  static Insertable<AyahData> custom({
    Expression<int>? id,
    Expression<int>? surahNumber,
    Expression<int>? ayahNumber,
    Expression<String>? textUthmani,
    Expression<String>? textSimple,
    Expression<String>? textEnglish,
    Expression<int>? pageNumber,
    Expression<int>? juzNumber,
    Expression<int>? hizbNumber,
    Expression<int>? rubNumber,
    Expression<bool>? sajdah,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (surahNumber != null) 'surah_number': surahNumber,
      if (ayahNumber != null) 'ayah_number': ayahNumber,
      if (textUthmani != null) 'text_uthmani': textUthmani,
      if (textSimple != null) 'text_simple': textSimple,
      if (textEnglish != null) 'text_english': textEnglish,
      if (pageNumber != null) 'page_number': pageNumber,
      if (juzNumber != null) 'juz_number': juzNumber,
      if (hizbNumber != null) 'hizb_number': hizbNumber,
      if (rubNumber != null) 'rub_number': rubNumber,
      if (sajdah != null) 'sajdah': sajdah,
    });
  }

  AyahsCompanion copyWith(
      {Value<int>? id,
      Value<int>? surahNumber,
      Value<int>? ayahNumber,
      Value<String>? textUthmani,
      Value<String>? textSimple,
      Value<String?>? textEnglish,
      Value<int>? pageNumber,
      Value<int>? juzNumber,
      Value<int>? hizbNumber,
      Value<int>? rubNumber,
      Value<bool>? sajdah}) {
    return AyahsCompanion(
      id: id ?? this.id,
      surahNumber: surahNumber ?? this.surahNumber,
      ayahNumber: ayahNumber ?? this.ayahNumber,
      textUthmani: textUthmani ?? this.textUthmani,
      textSimple: textSimple ?? this.textSimple,
      textEnglish: textEnglish ?? this.textEnglish,
      pageNumber: pageNumber ?? this.pageNumber,
      juzNumber: juzNumber ?? this.juzNumber,
      hizbNumber: hizbNumber ?? this.hizbNumber,
      rubNumber: rubNumber ?? this.rubNumber,
      sajdah: sajdah ?? this.sajdah,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (surahNumber.present) {
      map['surah_number'] = Variable<int>(surahNumber.value);
    }
    if (ayahNumber.present) {
      map['ayah_number'] = Variable<int>(ayahNumber.value);
    }
    if (textUthmani.present) {
      map['text_uthmani'] = Variable<String>(textUthmani.value);
    }
    if (textSimple.present) {
      map['text_simple'] = Variable<String>(textSimple.value);
    }
    if (textEnglish.present) {
      map['text_english'] = Variable<String>(textEnglish.value);
    }
    if (pageNumber.present) {
      map['page_number'] = Variable<int>(pageNumber.value);
    }
    if (juzNumber.present) {
      map['juz_number'] = Variable<int>(juzNumber.value);
    }
    if (hizbNumber.present) {
      map['hizb_number'] = Variable<int>(hizbNumber.value);
    }
    if (rubNumber.present) {
      map['rub_number'] = Variable<int>(rubNumber.value);
    }
    if (sajdah.present) {
      map['sajdah'] = Variable<bool>(sajdah.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AyahsCompanion(')
          ..write('id: $id, ')
          ..write('surahNumber: $surahNumber, ')
          ..write('ayahNumber: $ayahNumber, ')
          ..write('textUthmani: $textUthmani, ')
          ..write('textSimple: $textSimple, ')
          ..write('textEnglish: $textEnglish, ')
          ..write('pageNumber: $pageNumber, ')
          ..write('juzNumber: $juzNumber, ')
          ..write('hizbNumber: $hizbNumber, ')
          ..write('rubNumber: $rubNumber, ')
          ..write('sajdah: $sajdah')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SurahsTable surahs = $SurahsTable(this);
  late final $AyahsTable ayahs = $AyahsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [surahs, ayahs];
}

typedef $$SurahsTableCreateCompanionBuilder = SurahsCompanion Function({
  Value<int> id,
  required int number,
  required String nameArabic,
  required String nameEnglish,
  required String nameTranslation,
  required String revelationType,
  required int ayahCount,
  required int pageNumber,
});
typedef $$SurahsTableUpdateCompanionBuilder = SurahsCompanion Function({
  Value<int> id,
  Value<int> number,
  Value<String> nameArabic,
  Value<String> nameEnglish,
  Value<String> nameTranslation,
  Value<String> revelationType,
  Value<int> ayahCount,
  Value<int> pageNumber,
});

class $$SurahsTableFilterComposer
    extends Composer<_$AppDatabase, $SurahsTable> {
  $$SurahsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get number => $composableBuilder(
      column: $table.number, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nameArabic => $composableBuilder(
      column: $table.nameArabic, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nameEnglish => $composableBuilder(
      column: $table.nameEnglish, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nameTranslation => $composableBuilder(
      column: $table.nameTranslation,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get revelationType => $composableBuilder(
      column: $table.revelationType,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get ayahCount => $composableBuilder(
      column: $table.ayahCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get pageNumber => $composableBuilder(
      column: $table.pageNumber, builder: (column) => ColumnFilters(column));
}

class $$SurahsTableOrderingComposer
    extends Composer<_$AppDatabase, $SurahsTable> {
  $$SurahsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get number => $composableBuilder(
      column: $table.number, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nameArabic => $composableBuilder(
      column: $table.nameArabic, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nameEnglish => $composableBuilder(
      column: $table.nameEnglish, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nameTranslation => $composableBuilder(
      column: $table.nameTranslation,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get revelationType => $composableBuilder(
      column: $table.revelationType,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get ayahCount => $composableBuilder(
      column: $table.ayahCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get pageNumber => $composableBuilder(
      column: $table.pageNumber, builder: (column) => ColumnOrderings(column));
}

class $$SurahsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SurahsTable> {
  $$SurahsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<String> get nameArabic => $composableBuilder(
      column: $table.nameArabic, builder: (column) => column);

  GeneratedColumn<String> get nameEnglish => $composableBuilder(
      column: $table.nameEnglish, builder: (column) => column);

  GeneratedColumn<String> get nameTranslation => $composableBuilder(
      column: $table.nameTranslation, builder: (column) => column);

  GeneratedColumn<String> get revelationType => $composableBuilder(
      column: $table.revelationType, builder: (column) => column);

  GeneratedColumn<int> get ayahCount =>
      $composableBuilder(column: $table.ayahCount, builder: (column) => column);

  GeneratedColumn<int> get pageNumber => $composableBuilder(
      column: $table.pageNumber, builder: (column) => column);
}

class $$SurahsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SurahsTable,
    SurahData,
    $$SurahsTableFilterComposer,
    $$SurahsTableOrderingComposer,
    $$SurahsTableAnnotationComposer,
    $$SurahsTableCreateCompanionBuilder,
    $$SurahsTableUpdateCompanionBuilder,
    (SurahData, BaseReferences<_$AppDatabase, $SurahsTable, SurahData>),
    SurahData,
    PrefetchHooks Function()> {
  $$SurahsTableTableManager(_$AppDatabase db, $SurahsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SurahsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SurahsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SurahsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> number = const Value.absent(),
            Value<String> nameArabic = const Value.absent(),
            Value<String> nameEnglish = const Value.absent(),
            Value<String> nameTranslation = const Value.absent(),
            Value<String> revelationType = const Value.absent(),
            Value<int> ayahCount = const Value.absent(),
            Value<int> pageNumber = const Value.absent(),
          }) =>
              SurahsCompanion(
            id: id,
            number: number,
            nameArabic: nameArabic,
            nameEnglish: nameEnglish,
            nameTranslation: nameTranslation,
            revelationType: revelationType,
            ayahCount: ayahCount,
            pageNumber: pageNumber,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int number,
            required String nameArabic,
            required String nameEnglish,
            required String nameTranslation,
            required String revelationType,
            required int ayahCount,
            required int pageNumber,
          }) =>
              SurahsCompanion.insert(
            id: id,
            number: number,
            nameArabic: nameArabic,
            nameEnglish: nameEnglish,
            nameTranslation: nameTranslation,
            revelationType: revelationType,
            ayahCount: ayahCount,
            pageNumber: pageNumber,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SurahsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SurahsTable,
    SurahData,
    $$SurahsTableFilterComposer,
    $$SurahsTableOrderingComposer,
    $$SurahsTableAnnotationComposer,
    $$SurahsTableCreateCompanionBuilder,
    $$SurahsTableUpdateCompanionBuilder,
    (SurahData, BaseReferences<_$AppDatabase, $SurahsTable, SurahData>),
    SurahData,
    PrefetchHooks Function()>;
typedef $$AyahsTableCreateCompanionBuilder = AyahsCompanion Function({
  Value<int> id,
  required int surahNumber,
  required int ayahNumber,
  required String textUthmani,
  required String textSimple,
  Value<String?> textEnglish,
  required int pageNumber,
  required int juzNumber,
  Value<int> hizbNumber,
  Value<int> rubNumber,
  Value<bool> sajdah,
});
typedef $$AyahsTableUpdateCompanionBuilder = AyahsCompanion Function({
  Value<int> id,
  Value<int> surahNumber,
  Value<int> ayahNumber,
  Value<String> textUthmani,
  Value<String> textSimple,
  Value<String?> textEnglish,
  Value<int> pageNumber,
  Value<int> juzNumber,
  Value<int> hizbNumber,
  Value<int> rubNumber,
  Value<bool> sajdah,
});

class $$AyahsTableFilterComposer extends Composer<_$AppDatabase, $AyahsTable> {
  $$AyahsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get surahNumber => $composableBuilder(
      column: $table.surahNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get ayahNumber => $composableBuilder(
      column: $table.ayahNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get textUthmani => $composableBuilder(
      column: $table.textUthmani, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get textSimple => $composableBuilder(
      column: $table.textSimple, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get textEnglish => $composableBuilder(
      column: $table.textEnglish, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get pageNumber => $composableBuilder(
      column: $table.pageNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get juzNumber => $composableBuilder(
      column: $table.juzNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get hizbNumber => $composableBuilder(
      column: $table.hizbNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get rubNumber => $composableBuilder(
      column: $table.rubNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get sajdah => $composableBuilder(
      column: $table.sajdah, builder: (column) => ColumnFilters(column));
}

class $$AyahsTableOrderingComposer
    extends Composer<_$AppDatabase, $AyahsTable> {
  $$AyahsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get surahNumber => $composableBuilder(
      column: $table.surahNumber, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get ayahNumber => $composableBuilder(
      column: $table.ayahNumber, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get textUthmani => $composableBuilder(
      column: $table.textUthmani, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get textSimple => $composableBuilder(
      column: $table.textSimple, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get textEnglish => $composableBuilder(
      column: $table.textEnglish, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get pageNumber => $composableBuilder(
      column: $table.pageNumber, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get juzNumber => $composableBuilder(
      column: $table.juzNumber, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get hizbNumber => $composableBuilder(
      column: $table.hizbNumber, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get rubNumber => $composableBuilder(
      column: $table.rubNumber, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get sajdah => $composableBuilder(
      column: $table.sajdah, builder: (column) => ColumnOrderings(column));
}

class $$AyahsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AyahsTable> {
  $$AyahsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get surahNumber => $composableBuilder(
      column: $table.surahNumber, builder: (column) => column);

  GeneratedColumn<int> get ayahNumber => $composableBuilder(
      column: $table.ayahNumber, builder: (column) => column);

  GeneratedColumn<String> get textUthmani => $composableBuilder(
      column: $table.textUthmani, builder: (column) => column);

  GeneratedColumn<String> get textSimple => $composableBuilder(
      column: $table.textSimple, builder: (column) => column);

  GeneratedColumn<String> get textEnglish => $composableBuilder(
      column: $table.textEnglish, builder: (column) => column);

  GeneratedColumn<int> get pageNumber => $composableBuilder(
      column: $table.pageNumber, builder: (column) => column);

  GeneratedColumn<int> get juzNumber =>
      $composableBuilder(column: $table.juzNumber, builder: (column) => column);

  GeneratedColumn<int> get hizbNumber => $composableBuilder(
      column: $table.hizbNumber, builder: (column) => column);

  GeneratedColumn<int> get rubNumber =>
      $composableBuilder(column: $table.rubNumber, builder: (column) => column);

  GeneratedColumn<bool> get sajdah =>
      $composableBuilder(column: $table.sajdah, builder: (column) => column);
}

class $$AyahsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AyahsTable,
    AyahData,
    $$AyahsTableFilterComposer,
    $$AyahsTableOrderingComposer,
    $$AyahsTableAnnotationComposer,
    $$AyahsTableCreateCompanionBuilder,
    $$AyahsTableUpdateCompanionBuilder,
    (AyahData, BaseReferences<_$AppDatabase, $AyahsTable, AyahData>),
    AyahData,
    PrefetchHooks Function()> {
  $$AyahsTableTableManager(_$AppDatabase db, $AyahsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AyahsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AyahsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AyahsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> surahNumber = const Value.absent(),
            Value<int> ayahNumber = const Value.absent(),
            Value<String> textUthmani = const Value.absent(),
            Value<String> textSimple = const Value.absent(),
            Value<String?> textEnglish = const Value.absent(),
            Value<int> pageNumber = const Value.absent(),
            Value<int> juzNumber = const Value.absent(),
            Value<int> hizbNumber = const Value.absent(),
            Value<int> rubNumber = const Value.absent(),
            Value<bool> sajdah = const Value.absent(),
          }) =>
              AyahsCompanion(
            id: id,
            surahNumber: surahNumber,
            ayahNumber: ayahNumber,
            textUthmani: textUthmani,
            textSimple: textSimple,
            textEnglish: textEnglish,
            pageNumber: pageNumber,
            juzNumber: juzNumber,
            hizbNumber: hizbNumber,
            rubNumber: rubNumber,
            sajdah: sajdah,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int surahNumber,
            required int ayahNumber,
            required String textUthmani,
            required String textSimple,
            Value<String?> textEnglish = const Value.absent(),
            required int pageNumber,
            required int juzNumber,
            Value<int> hizbNumber = const Value.absent(),
            Value<int> rubNumber = const Value.absent(),
            Value<bool> sajdah = const Value.absent(),
          }) =>
              AyahsCompanion.insert(
            id: id,
            surahNumber: surahNumber,
            ayahNumber: ayahNumber,
            textUthmani: textUthmani,
            textSimple: textSimple,
            textEnglish: textEnglish,
            pageNumber: pageNumber,
            juzNumber: juzNumber,
            hizbNumber: hizbNumber,
            rubNumber: rubNumber,
            sajdah: sajdah,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AyahsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AyahsTable,
    AyahData,
    $$AyahsTableFilterComposer,
    $$AyahsTableOrderingComposer,
    $$AyahsTableAnnotationComposer,
    $$AyahsTableCreateCompanionBuilder,
    $$AyahsTableUpdateCompanionBuilder,
    (AyahData, BaseReferences<_$AppDatabase, $AyahsTable, AyahData>),
    AyahData,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SurahsTableTableManager get surahs =>
      $$SurahsTableTableManager(_db, _db.surahs);
  $$AyahsTableTableManager get ayahs =>
      $$AyahsTableTableManager(_db, _db.ayahs);
}
