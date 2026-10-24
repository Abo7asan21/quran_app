import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/core/audio/audio_download_providers.dart';
import 'package:quran_app/core/audio/audio_download_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AudioDownloadService service;

  setUp(() {
    service = AudioDownloadService();
  });

  test('AudioDownloadService correctly checks non-existent downloaded audio files', () async {
    final downloaded = await service.isSurahDownloaded('alafasy', 1);
    expect(downloaded, isFalse);
  });

  test('AudioDownloadService returns 0.0 MB for empty downloads folder', () async {
    final usage = await service.getTotalStorageUsageMB();
    expect(usage, equals(0.0));
  });

  test('DownloadedSurahsNotifier reactively updates and clears downloaded state', () {
    final notifier = DownloadedSurahsNotifier(service);
    notifier.markDownloaded('alafasy', 1);
    expect(notifier.state.contains('alafasy_1'), isTrue);

    notifier.clearAll();
    expect(notifier.state.contains('alafasy_1'), isFalse);
    expect(notifier.state.isEmpty, isTrue);
  });
}
