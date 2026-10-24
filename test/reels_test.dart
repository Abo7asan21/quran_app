import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:quran_app/features/reels/domain/entities/reel.dart';
import 'package:quran_app/features/reels/presentation/providers/reels_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('YouTube Recitation Reels Tests', () {
    test('sampleReels seeds 6 curated high quality Quran recitation videos', () {
      const reels = Reel.sampleReels;
      expect(reels.length, equals(6));

      for (final reel in reels) {
        expect(reel.id.isNotEmpty, isTrue);
        expect(reel.reciterName.isNotEmpty, isTrue);
        expect(reel.youtubeVideoId.isNotEmpty, isTrue);
        expect(reel.surahNumber, greaterThan(0));
        expect(reel.startAyah, greaterThan(0));
      }
    });

    test('ReelsNotifier toggles like state correctly', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final initialReels = container.read(reelsProvider);
      final firstReelId = initialReels.first.id;
      expect(initialReels.first.isLiked, isFalse);

      await container.read(reelsProvider.notifier).toggleLike(firstReelId);

      final updatedReels = container.read(reelsProvider);
      expect(updatedReels.first.isLiked, isTrue);
    });

    test('activeReelIndexProvider holds and updates current vertical reel index', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(activeReelIndexProvider), equals(0));

      container.read(activeReelIndexProvider.notifier).state = 2;
      expect(container.read(activeReelIndexProvider), equals(2));
    });
  });
}
