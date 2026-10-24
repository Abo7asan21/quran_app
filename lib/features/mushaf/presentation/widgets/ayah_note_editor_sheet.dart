import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../../../reader/domain/entities/ayah.dart';
import '../providers/mushaf_providers.dart';

class AyahNoteEditorSheet extends ConsumerStatefulWidget {
  final Ayah ayah;
  final String surahName;

  const AyahNoteEditorSheet({
    super.key,
    required this.ayah,
    required this.surahName,
  });

  @override
  ConsumerState<AyahNoteEditorSheet> createState() => _AyahNoteEditorSheetState();
}

class _AyahNoteEditorSheetState extends ConsumerState<AyahNoteEditorSheet> {
  late final TextEditingController _textController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final allNotes = ref.read(userNotesProvider);
    final existing = allNotes.cast().firstWhere(
          (n) => n.surahNumber == widget.ayah.surahNumber && n.ayahNumber == widget.ayah.ayahNumber,
          orElse: () => null,
        );
    _textController = TextEditingController(text: existing?.noteText ?? '');
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _saveNote() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    setState(() => _isSaving = true);
    final ok = await ref.read(userNotesProvider.notifier).saveNote(
          surahNumber: widget.ayah.surahNumber,
          ayahNumber: widget.ayah.ayahNumber,
          text: text,
        );
    setState(() => _isSaving = false);

    if (mounted) {
      if (ok) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم حفظ الملاحظة والتدبر بنجاح'), duration: Duration(seconds: 2)),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر حفظ الملاحظة، يرجى المحاولة مرة أخرى'), backgroundColor: Colors.redAccent),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.quranTheme;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24.0)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18.0, sigmaY: 18.0),
        child: Container(
          padding: EdgeInsets.only(
            left: 20.0,
            right: 20.0,
            top: 16.0,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20.0,
          ),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.92),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24.0)),
            border: Border.all(
              color: theme.goldAccent.withValues(alpha: 0.4),
              width: 1.2,
            ),
          ),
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

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'تدبر وملاحظة الآية',
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.bold,
                      color: theme.goldAccent,
                    ),
                  ),
                  Text(
                    'سورة ${widget.surahName} (${widget.ayah.ayahNumber})',
                    style: const TextStyle(fontSize: 12.5, color: Colors.white70),
                  ),
                ],
              ),
              const SizedBox(height: 12.0),

              // Note Editor Field
              TextField(
                controller: _textController,
                autofocus: true,
                maxLines: 5,
                textDirection: TextDirection.rtl,
                style: const TextStyle(color: Colors.white, fontSize: 15.0),
                decoration: InputDecoration(
                  hintText: 'اكتب تدبرك وخواطرك الإيمانية حول هذه الآية المباركة...',
                  hintStyle: const TextStyle(color: Colors.white38, fontSize: 13.5),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.07),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16.0),
                    borderSide: BorderSide(color: theme.goldAccent.withValues(alpha: 0.3)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16.0),
                    borderSide: BorderSide(color: theme.goldAccent, width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 16.0),

              // Save Button
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.goldAccent,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 12.0),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                ),
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                      )
                    : const Icon(Icons.check_rounded, size: 20),
                label: const Text(
                  'حفظ الملاحظة',
                  style: TextStyle(fontSize: 14.0, fontWeight: FontWeight.bold),
                ),
                onPressed: _isSaving ? null : _saveNote,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
