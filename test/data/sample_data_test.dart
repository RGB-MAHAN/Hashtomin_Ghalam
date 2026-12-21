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

  test('شناسه و عنوان همهٔ بخش‌ها معتبر است', () {
    for (final lesson in allLessons) {
      expect(lesson.id.trim(), isNotEmpty);
      expect(lesson.title.trim(), isNotEmpty);
      expect(lesson.chapter.trim(), isNotEmpty);
      expect(lesson.hardWords, isNotNull);
    }
  });

  test('عنوان درس چهاردهم با چاپ سیزدهم ۱۴۰۵ هماهنگ است', () {
    expect(allLessons.any((lesson) => lesson.title == 'یاد حسین علیه‌السلام'), isTrue);
  });

  test('عنوان آشپزاده وزیر با چاپ فعلی کتاب هماهنگ است', () {
    expect(allLessons.any((lesson) => lesson.title.contains('آشپزاده وزیر')), isTrue);
    expect(allLessons.any((lesson) => lesson.title.contains('شیرزاده وزیر')), isFalse);
  });
}
