import 'package:flutter_test/flutter_test.dart';
import 'package:hashtomin_ghalam/data/sample_data.dart';

void main() {
  test('کتاب‌نامهٔ برنامه دارای فصل‌ها و بخش‌های آموزشی است', () {
    expect(allChapters, isNotEmpty);
    expect(allLessons, isNotEmpty);
    expect(allChapters.length, 10);
    expect(allLessons.length, 33);
    expect(getAllHardWords(), isNotEmpty);
  });


  test('فهرست درس‌های اصلی چاپ ۱۴۰۵ کامل و شناسه‌ها یکتا هستند', () {
    final ids = allLessons.map((lesson) => lesson.id).toSet();
    expect(ids.length, allLessons.length);
    final mainLessons = allLessons
        .where((lesson) => RegExp(r'^dars\d+$').hasMatch(lesson.id))
        .toList();
    expect(mainLessons.length, 17);
    expect(allLessons.any((lesson) => lesson.title == 'ارمغان ایران'), isTrue);
    expect(allLessons.any((lesson) => lesson.title == 'سَفَر شکفتن'), isTrue);
    expect(allLessons.any((lesson) => lesson.title.contains('آشپز زادۀ وزیر')), isTrue);
    expect(allLessons.any((lesson) => lesson.title == 'راهِ نیک‌بختی'), isTrue);
  });

  test('عنوان‌های اصلی با فهرست کتاب ۱۴۰۵–۱۴۰۶ هماهنگ‌اند', () {
    final titles = allLessons.map((lesson) => lesson.title).toSet();
    expect(titles, contains('قلم سحر آمیز، دو نامه'));
    expect(titles, contains('پرچم داران'));
    expect(titles, contains('شیرِ حق'));
    expect(titles, contains('ادبیات انقلاب'));
    final lesson7 = allLessons.singleWhere((lesson) => lesson.id == 'dars7');
    expect(lesson7.text, isNot(contains('فناوری')));
    final lesson13 = allLessons.singleWhere((lesson) => lesson.id == 'dars13');
    expect(lesson13.text, isNot(contains('تفاوت دو بخش عنوان درس')));
  });

  test('شناسه و عنوان همهٔ بخش‌ها معتبر است', () {
    for (final lesson in allLessons) {
      expect(lesson.id.trim(), isNotEmpty);
      expect(lesson.title.trim(), isNotEmpty);
      expect(lesson.chapter.trim(), isNotEmpty);
      expect(lesson.hardWords, isNotNull);
    }
  });

  test('عنوان درس چهاردهم با فهرست کتاب ۱۴۰۵–۱۴۰۶ هماهنگ است', () {
    expect(allLessons.any((lesson) => lesson.title == 'یاد حسین علیه السلام'), isTrue);
  });

  test('عنوان درس نهم با فهرست کتاب ۱۴۰۵–۱۴۰۶ هماهنگ است', () {
    expect(allLessons.any((lesson) => lesson.title.contains('آشپز زادۀ وزیر')), isTrue);
    expect(allLessons.any((lesson) => lesson.title.contains('شیرزاده وزیر')), isFalse);
  });
}
