import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme.dart';
import '../models/lesson.dart';
import '../data/sample_data.dart';
import '../services/progress_service.dart';
import '../services/tts_service.dart';

class WeakWordsScreen extends StatelessWidget {
  const WeakWordsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressService>();
    final weak = progress.weakWordsList;
    final allWords = getAllHardWords();

    // پیدا کردن معنی کلمات ضعیف
    final items = weak.map((w) => allWords.firstWhere(
          (h) => h.word == w,
          orElse: () => HardWord(word: w, meaning: 'این واژه در فهرست فعلی درس‌ها نیست.'),
        )).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('کلمات ضعیف من'),
      ),
      body: weak.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'هنوز کلمه ضعیفی ثبت نشده.\nاول تمرین کن تا اینجا پر بشه.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppTheme.textSecondary, height: 1.6),
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final w = items[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.bgCard,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.inkRed.withValues(alpha: 0.3)),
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
                                fontSize: 16,
                                color: AppTheme.inkGold,
                              ),
                            ),
                            if (w.meaning.isNotEmpty)
                              Text(
                                w.meaning,
                                style: const TextStyle(color: AppTheme.textSecondary),
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.volume_up_outlined),
                        onPressed: () => context.read<TtsService>().speak(w.word),
                      ),
                      IconButton(
                        icon: const Icon(Icons.check_rounded, color: AppTheme.inkTeal),
                        tooltip: 'یاد گرفتم',
                        onPressed: () {
                          progress.markWordMastered(w.word);
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
