/// سیستم ساده تصحیح املا
/// طبق خواسته کاربر: نیم‌فاصله مهم نیست. فاصله عادی هم اوکی است.
class SpellingChecker {
  /// نرمال‌سازی برای مقایسه
  static String normalize(String input) {
    var s = input.trim();
    // حذف نیم‌فاصله و تبدیل به فاصله عادی یا حذف
    s = s.replaceAll('\u200c', ''); // ZWNJ
    s = s.replaceAll('\u200d', ''); // ZWJ
    // چند فاصله پشت سر هم → یک فاصله
    s = s.replaceAll(RegExp(r'\s+'), ' ');
    // حروف عربی به فارسی (اختیاری ولی مفید)
    s = s.replaceAll('ي', 'ی').replaceAll('ك', 'ک');
    return s.trim();
  }

  /// آیا جواب کاربر درست است؟
  static bool isCorrect(String userAnswer, String correctWord) {
    final u = normalize(userAnswer);
    final c = normalize(correctWord);
    if (u == c) return true;

    // بعضی کلمات ممکن است با فاصله یا بدون فاصله نوشته شوند
    final uNoSpace = u.replaceAll(' ', '');
    final cNoSpace = c.replaceAll(' ', '');
    return uNoSpace == cNoSpace;
  }

  /// پیدا کردن نزدیک‌ترین غلط رایج
  static String? findCommonMistake(String userAnswer, List<String> commonMistakes) {
    final u = normalize(userAnswer);
    for (final m in commonMistakes) {
      if (normalize(m) == u) return m;
    }
    return null;
  }
}
