import 'package:hashtomin_ghalam/data/sample_data.dart';
import 'package:hashtomin_ghalam/services/spelling_checker.dart';

void main() {
  assert(allChapters.length == 10, 'Expected ستایش + 6 chapters + 2 local-literature units + نیایش');
  const expectedChapters = [
    'ستایش',
    'فصل اول: زیبایی آفرینش',
    'فصل دوم: شکفتن',
    'فصل آزاد: ادبیات بومی (۱)',
    'فصل سوم: سبک زندگی',
    'فصل چهارم: نام‌ها و یادها',
    'فصل پنجم: اسلام و انقلاب اسلامی',
    'فصل آزاد: ادبیات بومی (۲)',
    'فصل ششم: ادبیات جهان',
    'نیایش',
  ];
  assert(allChapters.map((chapter) => chapter.title).toList().join('|') == expectedChapters.join('|'), 'Chapter order or titles do not match the ۱۴۰۵–۱۴۰۶ textbook');
  assert(allLessons.length == 33, 'Expected 33 lesson/content sections');
  assert(getAllHardWords().isNotEmpty, 'Hard-word list is empty');

  final ids = allLessons.map((item) => item.id).toList();
  assert(ids.toSet().length == ids.length, 'Duplicate lesson IDs found');
  assert(allLessons.every((item) => item.title.trim().isNotEmpty && item.text.trim().isNotEmpty), 'Empty lesson content found');
  for (var n = 1; n <= 17; n++) {
    assert(ids.contains('dars$n'), 'Missing curriculum lesson $n');
  }

  assert(allLessons.any((item) => item.title == 'ارمغان ایران'));
  assert(allLessons.any((item) => item.title == 'سَفَر شکفتن'));
  assert(allLessons.any((item) => item.title == 'نوجوان باهوش، آشپز زادۀ وزیر، گریۀ امیر'));
  assert(allLessons.any((item) => item.title == 'پرندۀ آزادی، کودکان سنگ'));
  assert(!allLessons.any((item) => item.title == 'ارغوان ایران'));
  assert(!allLessons.any((item) => item.title == 'سفر شگفت'));

  assert(SpellingChecker.isCorrect('می‌روم', 'میروم'));
  assert(SpellingChecker.isCorrect('علي كریم', 'علی کریم'));
  print('Curriculum and spelling checks passed: ${allChapters.length} groups, ${allLessons.length} sections, ${getAllHardWords().length} hard words.');
}
