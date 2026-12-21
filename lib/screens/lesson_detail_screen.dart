import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme.dart';
import '../models/lesson.dart';
import '../services/tts_service.dart';
import '../services/progress_service.dart';
import 'practice_lesson_screen.dart';

class LessonDetailScreen extends StatelessWidget {
  final LessonContent lesson;

  const LessonDetailScreen({super.key, required this.lesson});

  @override
  Widget build(BuildContext context) {
    final tts = context.read<TtsService>();
    final progress = context.watch<ProgressService>();

    return Scaffold(
      appBar: AppBar(
        title: Text(lesson.title, style: const TextStyle(fontSize: 16)),
        actions: [
          IconButton(
            icon: const Icon(Icons.volume_up_rounded),
            onPressed: () {
              if (lesson.text.isNotEmpty) {
                tts.speak(lesson.text);
              } else if (lesson.hardWords.isNotEmpty) {
                tts.speak(lesson.hardWords.first.word);
              }
            },
            tooltip: 'پخش صدا',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // نوع و فصل
          Row(
            children: [
              Chip(
                label: Text(lesson.type),
                backgroundColor: AppTheme.inkGold.withValues(alpha: 0.15),
                labelStyle: const TextStyle(color: AppTheme.inkGold, fontSize: 12),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  lesson.chapter,
                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // متن درس (اگر موجود باشد)
          if (lesson.text.isNotEmpty) ...[
            Text(
              'متن',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.bgElevated,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
              ),
              child: Text(
                lesson.text,
                style: const TextStyle(height: 1.9, fontSize: 15),
              ),
            ),
            const SizedBox(height: 28),
          ],

          // کلمات سخت
          Text(
            'کلمات سخت (${lesson.hardWords.length})',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          if (lesson.hardWords.isEmpty)
            const Text(
              'هنوز کلمه‌ای اضافه نشده. می‌توانید در فایل data اضافه کنید.',
              style: TextStyle(color: AppTheme.textSecondary),
            )
          else
            ...lesson.hardWords.map((w) {
              final mastered = progress.isMastered(w.word);
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.bgCard,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: mastered
                        ? AppTheme.inkTeal.withValues(alpha: 0.4)
                        : Colors.white.withValues(alpha: 0.06),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            w.word,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 17,
                              color: AppTheme.inkGold,
                            ),
                          ),
                          if (w.meaning.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              w.meaning,
                              style: const TextStyle(color: AppTheme.textSecondary),
                            ),
                          ],
                          if (w.example.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              'مثال: ${w.example}',
                              style: const TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 13,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.volume_up_outlined, size: 22),
                      color: AppTheme.inkTeal,
                      onPressed: () => tts.speak(w.word),
                    ),
                    if (mastered)
                      const Icon(Icons.check_circle, color: AppTheme.inkTeal, size: 22),
                  ],
                ),
              );
            }),

          const SizedBox(height: 30),

          // دکمه تمرین
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: lesson.hardWords.isEmpty
                  ? null
                  : () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PracticeLessonScreen(lesson: lesson),
                        ),
                      );
                    },
              icon: const Icon(Icons.edit_note_rounded),
              label: const Text('شروع تمرین املای این بخش'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'نیم‌فاصله مهم نیست. هر جور بنویسی که درست باشه قبول می‌شه.',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
