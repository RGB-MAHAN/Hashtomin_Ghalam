import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme.dart';
import '../data/sample_data.dart';
import '../models/lesson.dart';
import '../services/tts_service.dart';
import '../services/progress_service.dart';
import '../services/spelling_checker.dart';

class PracticeGlobalScreen extends StatefulWidget {
  const PracticeGlobalScreen({super.key});

  @override
  State<PracticeGlobalScreen> createState() => _PracticeGlobalScreenState();
}

class _PracticeGlobalScreenState extends State<PracticeGlobalScreen> {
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
    final all = getAllHardWords();
    all.shuffle();
    _words = all.take(12).toList(); // تمرین سریع ۱۲ تایی
    if (_words.isEmpty) {
      _words = [
        const HardWord(word: 'نمونه', meaning: 'مثال'),
      ];
    }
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
        _feedback = 'درست!';
      } else {
        progress.markWordWeak(correctWord);
        _feedback = 'درست: $correctWord';
      }
    });

    Future.delayed(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      if (_current < _words.length - 1) {
        setState(() {
          _current++;
          _controller.clear();
          _lastCorrect = null;
          _feedback = null;
        });
      } else {
        setState(() => _finished = true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) {
      return Scaffold(
        appBar: AppBar(title: const Text('تموم شد')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$_correctCount / ${_words.length}',
                style: Theme.of(context).textTheme.displayLarge?.copyWith(color: AppTheme.inkGold),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('برگشت به خانه'),
              ),
            ],
          ),
        ),
      );
    }

    final word = _words[_current];

    return Scaffold(
      appBar: AppBar(
        title: Text('تمرین سریع • ${_current + 1}/${_words.length}'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LinearProgressIndicator(
              value: (_current + 1) / _words.length,
              color: AppTheme.inkTeal,
              backgroundColor: Colors.white10,
              minHeight: 5,
              borderRadius: BorderRadius.circular(3),
            ),
            const SizedBox(height: 40),
            Text(
              word.meaning.isNotEmpty ? word.meaning : 'بنویس',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            IconButton(
              onPressed: () => context.read<TtsService>().speak(word.word),
              icon: const Icon(Icons.volume_up_rounded, size: 32),
              color: AppTheme.inkTeal,
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _controller,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20),
              decoration: const InputDecoration(hintText: 'املای کلمه...'),
              onSubmitted: (_) => _check(),
              enabled: _lastCorrect == null,
              autofocus: true,
            ),
            if (_feedback != null) ...[
              const SizedBox(height: 16),
              Text(
                _feedback!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _lastCorrect == true ? AppTheme.inkTeal : AppTheme.inkRed,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const Spacer(),
            ElevatedButton(
              onPressed: _lastCorrect == null ? _check : null,
              child: const Text('بررسی جواب'),
            ),
          ],
        ),
      ),
    );
  }
}
