import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/reel.dart';

class ReelsNotifier extends StateNotifier<List<Reel>> {
  ReelsNotifier() : super(Reel.sampleReels) {
    _loadLikedState();
  }

  static const _likedKeyPrefix = 'liked_reel_';

  Future<void> _loadLikedState() async {
    final prefs = await SharedPreferences.getInstance();
    state = state.map((reel) {
      final isLiked = prefs.getBool('$_likedKeyPrefix${reel.id}') ?? false;
      return reel.copyWith(isLiked: isLiked);
    }).toList();
  }

  Future<void> toggleLike(String reelId) async {
    final prefs = await SharedPreferences.getInstance();
    state = state.map((reel) {
      if (reel.id == reelId) {
        final newLiked = !reel.isLiked;
        prefs.setBool('$_likedKeyPrefix${reel.id}', newLiked);
        return reel.copyWith(isLiked: newLiked);
      }
      return reel;
    }).toList();
  }
}

final reelsProvider = StateNotifierProvider<ReelsNotifier, List<Reel>>((ref) {
  return ReelsNotifier();
});

final activeReelIndexProvider = StateProvider<int>((ref) => 0);
