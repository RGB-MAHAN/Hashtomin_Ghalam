import 'package:flutter_test/flutter_test.dart';
import 'package:hashtomin_ghalam/services/spelling_checker.dart';

void main() {
  test('حروف عربی ی و ک به شکل فارسی تبدیل می‌شوند', () {
    expect(SpellingChecker.isCorrect('علي كریم', 'علی کریم'), isTrue);
  });

  test('نیم‌فاصله و فاصلهٔ عادی در مقایسه نادیده گرفته می‌شوند', () {
    expect(SpellingChecker.isCorrect('می‌روم', 'میروم'), isTrue);
    expect(SpellingChecker.isCorrect('می روم', 'میروم'), isTrue);
  });

  test('غلط‌های رایج پیدا می‌شوند', () {
    expect(SpellingChecker.findCommonMistake('اسمان', ['اسمان', 'آسمان']), 'اسمان');
  });
}
