import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../../../../app/theme/quran_theme_extension.dart';
import '../../../audio/presentation/providers/audio_player_notifier.dart';

enum MicState {
  ready,
  listening,
  stopped,
  error,
}

class MicrophoneRecitationSheet extends ConsumerStatefulWidget {
  const MicrophoneRecitationSheet({super.key});

  @override
  ConsumerState<MicrophoneRecitationSheet> createState() => _MicrophoneRecitationSheetState();
}

class _MicrophoneRecitationSheetState extends ConsumerState<MicrophoneRecitationSheet>
    with SingleTickerProviderStateMixin {
  late final stt.SpeechToText _speech;
  MicState _state = MicState.ready;
  String _recognizedText = '';
  String _errorMessage = '';
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    // Pause any playing audio before microphone starts
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(audioPlayerProvider.notifier).pause();
    });
  }

  @override
  void dispose() {
    _speech.stop();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _toggleListening() async {
    if (_state == MicState.listening) {
      await _speech.stop();
      setState(() => _state = MicState.stopped);
      return;
    }

    // Pause audio
    await ref.read(audioPlayerProvider.notifier).pause();

    try {
      final available = await _speech.initialize(
        onError: (val) {
          if (mounted) {
            setState(() {
              _state = MicState.error;
              _errorMessage = val.errorMsg;
            });
          }
        },
        onStatus: (status) {
          if (status == 'notListening' && mounted) {
            setState(() => _state = MicState.stopped);
          }
        },
      );

      if (available) {
        setState(() {
          _state = MicState.listening;
          _errorMessage = '';
        });

        await _speech.listen(
          listenOptions: stt.SpeechListenOptions(
            partialResults: true,
          ),
          onResult: (val) {
            if (mounted) {
              setState(() {
                _recognizedText = val.recognizedWords;
              });
            }
          },
        );
      } else {
        setState(() {
          _state = MicState.error;
          _errorMessage = 'تعذر تشغيل خدمة التعرف الصوتي (يرجى منح الإذن والاتصال بالإنترنت).';
        });
      }
    } catch (e) {
      setState(() {
        _state = MicState.error;
        _errorMessage = 'حدث خطأ: $e';
      });
    }
  }

  void _clearText() {
    setState(() {
      _recognizedText = '';
      _state = MicState.ready;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.quranTheme;
    final isListening = _state == MicState.listening;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(26.0)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18.0, sigmaY: 18.0),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.92),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(26.0)),
            border: Border.all(
              color: theme.goldAccent.withValues(alpha: 0.4),
              width: 1.2,
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Grip
                  Center(
                    child: Container(
                      width: 44,
                      height: 4.5,
                      decoration: BoxDecoration(
                        color: theme.goldAccent.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(2.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14.0),

                  // Title
                  Center(
                    child: Text(
                      'التلاوة الصوتية بالمايكروفون',
                      style: TextStyle(
                        fontSize: 17.0,
                        fontWeight: FontWeight.bold,
                        color: theme.goldAccent,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4.0),
                  const Center(
                    child: Text(
                      'تحويل التلاوة المنطوقة إلى نص قرآني مكتوب (Speech to Text)',
                      style: TextStyle(fontSize: 11.5, color: Colors.white60),
                    ),
                  ),
                  const SizedBox(height: 20.0),

                  // Microphone Button with Pulse Animation
                  Center(
                    child: AnimatedBuilder(
                      animation: _pulseController,
                      builder: (context, child) {
                        final scale = isListening ? 1.0 + (_pulseController.value * 0.15) : 1.0;
                        return Transform.scale(
                          scale: scale,
                          child: GestureDetector(
                            onTap: _toggleListening,
                            child: Container(
                              width: 76.0,
                              height: 76.0,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isListening ? Colors.redAccent : theme.goldAccent,
                                boxShadow: [
                                  BoxShadow(
                                    color: (isListening ? Colors.redAccent : theme.goldAccent)
                                        .withValues(alpha: 0.45),
                                    blurRadius: isListening ? 22.0 : 12.0,
                                    spreadRadius: isListening ? 4.0 : 0.0,
                                  ),
                                ],
                              ),
                              child: Icon(
                                isListening ? Icons.stop_rounded : Icons.mic_rounded,
                                color: isListening ? Colors.white : Colors.black,
                                size: 36.0,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12.0),

                  // Status Label
                  Center(
                    child: Text(
                      isListening
                          ? 'جاري الاستماع لتلاوتك الكريمة...'
                          : (_state == MicState.ready
                              ? 'اضغط على المايك للبدء بالتلاوة'
                              : 'تم إيقاف التسجيل'),
                      style: TextStyle(
                        fontSize: 13.0,
                        color: isListening ? Colors.redAccent : Colors.white70,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  const SizedBox(height: 16.0),

                  // Recognized Text Box
                  Container(
                    height: 120.0,
                    padding: const EdgeInsets.all(12.0),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(16.0),
                      border: Border.all(
                        color: isListening ? theme.goldAccent : Colors.white12,
                      ),
                    ),
                    child: SingleChildScrollView(
                      child: Text(
                        _recognizedText.isNotEmpty
                            ? _recognizedText
                            : 'سيظهر النص المتلو هنا مباشرة بعد البدء بالتلاوة...',
                        textAlign: TextAlign.right,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          fontSize: 16.0,
                          color: _recognizedText.isNotEmpty ? Colors.white : Colors.white38,
                          height: 1.8,
                        ),
                      ),
                    ),
                  ),

                  if (_errorMessage.isNotEmpty) ...[
                    const SizedBox(height: 8.0),
                    Text(
                      _errorMessage,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.amberAccent, fontSize: 11.5),
                    ),
                  ],

                  const SizedBox(height: 14.0),

                  // Action Buttons: Copy Text & Clear
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white24),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          icon: const Icon(Icons.clear_rounded, size: 16),
                          label: const Text('مسح النص', style: TextStyle(fontSize: 12.5)),
                          onPressed: _recognizedText.isNotEmpty ? _clearText : null,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.goldAccent,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          icon: const Icon(Icons.copy_rounded, size: 16),
                          label: const Text('نسخ النص', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold)),
                          onPressed: _recognizedText.isNotEmpty
                              ? () {
                                  Clipboard.setData(ClipboardData(text: _recognizedText));
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('تم نسخ النص المتلو إلى الحافظة'),
                                      duration: Duration(seconds: 1),
                                    ),
                                  );
                                }
                              : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8.0),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
