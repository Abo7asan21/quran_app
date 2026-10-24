import 'package:flutter/foundation.dart';
import '../../domain/entities/reciter.dart';

@immutable
class AudioState {
  final Reciter currentReciter;
  final int? currentSurahNumber;
  final String? currentSurahNameArabic;
  final int? currentAyahNumber;
  final int totalAyahsInSurah;
  final bool isPlaying;
  final bool isLoading;
  final Duration position;
  final Duration duration;
  final bool isFullSurahMode;
  final String? errorMessage;
  final bool isDockVisible;

  const AudioState({
    required this.currentReciter,
    this.currentSurahNumber,
    this.currentSurahNameArabic,
    this.currentAyahNumber,
    this.totalAyahsInSurah = 0,
    this.isPlaying = false,
    this.isLoading = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.errorMessage,
    this.isFullSurahMode = false,
    this.isDockVisible = false,
  });

  bool get hasActiveAudio => currentSurahNumber != null && (isFullSurahMode || currentAyahNumber != null);

  AudioState copyWith({
    Reciter? currentReciter,
    int? currentSurahNumber,
    String? currentSurahNameArabic,
    int? currentAyahNumber,
    int? totalAyahsInSurah,
    bool? isPlaying,
    bool? isLoading,
    Duration? position,
    Duration? duration,
    String? errorMessage,
    bool? isFullSurahMode,
    bool? isDockVisible,
  }) {
    return AudioState(
      currentReciter: currentReciter ?? this.currentReciter,
      currentSurahNumber: currentSurahNumber ?? this.currentSurahNumber,
      currentSurahNameArabic: currentSurahNameArabic ?? this.currentSurahNameArabic,
      currentAyahNumber: isFullSurahMode == true ? null : (currentAyahNumber ?? this.currentAyahNumber),
      totalAyahsInSurah: totalAyahsInSurah ?? this.totalAyahsInSurah,
      isPlaying: isPlaying ?? this.isPlaying,
      isLoading: isLoading ?? this.isLoading,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      errorMessage: errorMessage,
      isFullSurahMode: isFullSurahMode ?? this.isFullSurahMode,
      isDockVisible: isDockVisible ?? this.isDockVisible,
    );
  }
}
