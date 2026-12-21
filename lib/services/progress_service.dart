import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProgressService extends ChangeNotifier {
  SharedPreferences? _prefs;
  final Map<String, double> _lessonProgress = {}; // 0.0 تا 1.0
  final Set<String> _masteredWords = {};
  final Set<String> _weakWords = {};
  int _totalCorrect = 0;
  int _totalAttempts = 0;

  Future<void> init() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      _load();
    } catch (_) {
      // Storage/plugin failures must never prevent the app from opening.
      _prefs = null;
      _lessonProgress.clear();
      _masteredWords.clear();
      _weakWords.clear();
      _totalCorrect = 0;
      _totalAttempts = 0;
    }
  }

  void _load() {
    try {
      final progressJson = _prefs?.getString('lesson_progress');
      if (progressJson != null && progressJson.isNotEmpty) {
        final decoded = jsonDecode(progressJson);
        if (decoded is Map) {
          for (final entry in decoded.entries) {
            final value = entry.value;
            if (entry.key is String && value is num && value.isFinite) {
              _lessonProgress[entry.key as String] =
                  value.toDouble().clamp(0.0, 1.0).toDouble();
            }
          }
        }
      }
    } catch (_) {
      // دادهٔ خراب ذخیره‌شده نباید مانع باز شدن برنامه شود.
      _lessonProgress.clear();
    }
    _masteredWords.addAll(_prefs?.getStringList('mastered_words') ?? []);
    _weakWords.addAll(_prefs?.getStringList('weak_words') ?? []);
    _weakWords.removeAll(_masteredWords);
    _totalAttempts = (_prefs?.getInt('total_attempts') ?? 0).clamp(0, 1 << 31);
    _totalCorrect = (_prefs?.getInt('total_correct') ?? 0)
        .clamp(0, _totalAttempts);
  }

  Future<void> _save() async {
    await _prefs?.setString('lesson_progress', jsonEncode(_lessonProgress));
    await _prefs?.setStringList('mastered_words', _masteredWords.toList());
    await _prefs?.setStringList('weak_words', _weakWords.toList());
    await _prefs?.setInt('total_correct', _totalCorrect);
    await _prefs?.setInt('total_attempts', _totalAttempts);
  }

  double getLessonProgress(String lessonId) => _lessonProgress[lessonId] ?? 0.0;

  void updateLessonProgress(String lessonId, double value) {
    _lessonProgress[lessonId] = value.clamp(0.0, 1.0).toDouble();
    _save();
    notifyListeners();
  }

  void markWordMastered(String word) {
    _masteredWords.add(word);
    _weakWords.remove(word);
    _save();
    notifyListeners();
  }

  void markWordWeak(String word) {
    _weakWords.add(word);
    _masteredWords.remove(word);
    _save();
    notifyListeners();
  }

  bool isMastered(String word) => _masteredWords.contains(word);
  bool isWeak(String word) => _weakWords.contains(word);

  List<String> get weakWordsList => _weakWords.toList();

  void recordAttempt(bool correct) {
    _totalAttempts++;
    if (correct) _totalCorrect++;
    _save();
    notifyListeners();
  }

  double get overallAccuracy {
    if (_totalAttempts == 0) return 0.0;
    return _totalCorrect / _totalAttempts;
  }

  int get totalCorrect => _totalCorrect;
  int get totalAttempts => _totalAttempts;
}
