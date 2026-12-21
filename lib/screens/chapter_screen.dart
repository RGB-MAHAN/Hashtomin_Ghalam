import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme.dart';
import '../models/lesson.dart';
import '../services/progress_service.dart';
import 'lesson_detail_screen.dart';

class ChapterScreen extends StatelessWidget {
  final Chapter chapter;

  const ChapterScreen({super.key, required this.chapter});

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressService>();

    return Scaffold(
      appBar: AppBar(
        title: Text(chapter.title),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: chapter.lessons.length,
        itemBuilder: (context, index) {
          final lesson = chapter.lessons[index];
          final p = progress.getLessonProgress(lesson.id);
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Material(
              color: AppTheme.bgCard,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LessonDetailScreen(lesson: lesson),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(14),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 48,
                        decoration: BoxDecoration(
                          color: _typeColor(lesson.type),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              lesson.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              lesson.type,
                              style: TextStyle(
                                color: _typeColor(lesson.type),
                                fontSize: 12,
                              ),
                            ),
                            if (lesson.hardWords.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                '${lesson.hardWords.length} کلمه سخت',
                                style: const TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (p > 0)
                        SizedBox(
                          width: 36,
                          height: 36,
                          child: CircularProgressIndicator(
                            value: p,
                            strokeWidth: 3,
                            color: AppTheme.inkGold,
                            backgroundColor: Colors.white10,
                          ),
                        )
                      else
                        const Icon(Icons.chevron_left_rounded, color: AppTheme.textSecondary),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Color _typeColor(String type) {
    switch (type) {
      case 'درس':
        return AppTheme.inkGold;
      case 'حکایت':
        return AppTheme.inkTeal;
      case 'شعر':
        return const Color(0xFFB388FF);
      case 'روان‌خوانی':
        return const Color(0xFF81C784);
      default:
        return AppTheme.textSecondary;
    }
  }
}
