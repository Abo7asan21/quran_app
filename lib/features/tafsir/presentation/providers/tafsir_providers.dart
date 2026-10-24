import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/tafsir_repository_impl.dart';
import '../../domain/entities/tafsir_item.dart';
import '../../domain/repositories/tafsir_repository.dart';

final tafsirRepositoryProvider = Provider<TafsirRepository>((ref) {
  return TafsirRepositoryImpl();
});

final tafsirForAyahProvider = FutureProvider.family<TafsirItem?, (int surahNumber, int ayahNumber)>((ref, key) async {
  final repository = ref.watch(tafsirRepositoryProvider);
  return repository.getTafsirForAyah(key.$1, key.$2);
});
