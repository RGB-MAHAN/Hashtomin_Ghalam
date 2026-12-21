import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme.dart';
import '../models/lesson.dart';
import '../services/tts_service.dart';
import '../services/progress_service.dart';
import '../services/spelling_checker.dart';

class PracticeLessonScreen extends StatefulWidget {
  final LessonContent lesson;

  const PracticeLessonScreen({super.key, required this.lesson});

  @override
  State<PracticeLessonScreen> createState() => _PracticeLessonScreenState();
}

class _PracticeLessonScreenState extends State<PracticeLessonScreen> {
  late List<HardWord> _words;
  int _current = 0;
  final TextEditingController _controller = TextEditingController();
  bool? _lastCorrect;
  String? _feedback;
  int _correctCount = 0;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _words = List.from(widget.lesson.hardWords)..shuffle();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _check() {
    if (_finished || _lastCorrect != null) return;
    final user = _controller.text;
    final correctWord = _words[_current].word;
    final isOk = SpellingChecker.isCorrect(user, correctWord);

    final progress = context.read<ProgressService>();
    progress.recordAttempt(isOk);

    setState(() {
      _lastCorrect = isOk;
      if (isOk) {
        _correctCount++;
        progress.markWordMastered(correctWord);
        _feedback = 'آفرین! درست بود.';
      } else {
        progress.markWordWeak(correctWord);
        final mistake = SpellingChecker.findCommonMistake(
          user,
          _words[_current].commonMistakes,
        );
        if (mistake != null) {
          _feedback = 'غلط رایجه. شکل درست: $correctWord';
        } else {
          _feedback = 'درست: $correctWord';
        }
      }
    });

    Future.delayed(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      if (_current < _words.length - 1) {
        setState(() {
          _current++;
          _controller.clear();
          _lastCorrect = null;
          _feedback = null;
        });
      } else {
        final ratio = _correctCount / _words.length;
        progress.updateLessonProgress(widget.lesson.id, ratio);
        setState(() => _finished = true);
      }
    });
  }

  void _playCurrent() {
    context.read<TtsService>().speak(_words[_current].word);
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) {
      return Scaffold(
        appBar: AppBar(title: const Text('نتیجه تمرین')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _correctCount == _words.length
                      ? Icons.emoji_events_rounded
                      : Icons.check_circle_outline_rounded,
                  size: 72,
                  color: AppTheme.inkGold,
                ),
                const SizedBox(height: 20),
                Text(
                  '$_correctCount از ${_words.length} درست',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 12),
                Text(
                  _correctCount == _words.length
                      ? 'عالی بود! همه رو بلدی.'
                      : 'خوبه، کلمات غلط رو بعداً مرور کن.',
                  style: const TextStyle(color: AppTheme.textSecondary),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('برگشت'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final word = _words[_current];

    return Scaffold(
      appBar: AppBar(
        title: Text('تمرین • ${_current + 1}/${_words.length}'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LinearProgressIndicator(
              value: (_current + 1) / _words.length,
              backgroundColor: Colors.white10,
              color: AppTheme.inkGold,
              minHeight: 6,
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 36),
            // کارت کلمه
            Container(
              padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
              decoration: BoxDecoration(
                color: AppTheme.bgCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: _lastCorrect == null
                      ? Colors.white.withValues(alpha: 0.08)
                      : _lastCorrect!
                          ? AppTheme.inkTeal.withValues(alpha: 0.5)
                          : AppTheme.inkRed.withValues(alpha: 0.5),
                  width: 1.5,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    'معنی',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    word.meaning.isNotEmpty ? word.meaning : 'کلمه را بنویس',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (word.example.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      word.example,
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  const SizedBox(height: 20),
                  IconButton.filled(
                    onPressed: _playCurrent,
                    icon: const Icon(Icons.volume_up_rounded),
                    style: IconButton.styleFrom(
                      backgroundColor: AppTheme.inkTeal.withValues(alpha: 0.2),
                      foregroundColor: AppTheme.inkTeal,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            TextField(
              controller: _controller,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              decoration: const InputDecoration(
                hintText: 'اینجا بنویس...',
              ),
              onSubmitted: (_) => _check(),
              enabled: _lastCorrect == null,
              autofocus: true,
            ),
            const SizedBox(height: 16),
            if (_feedback != null)
              Text(
                _feedback!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _lastCorrect == true ? AppTheme.inkTeal : AppTheme.inkRed,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            const Spacer(),
            ElevatedButton(
              onPressed: _lastCorrect == null ? _check : null,
              child: const Text('بررسی'),
            ),
            const SizedBox(height: 12),
            Text(
              'نیم‌فاصله و فاصله اضافی مهم نیست',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
