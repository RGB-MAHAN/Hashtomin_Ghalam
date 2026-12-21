import 'package:hashtomin_ghalam/data/sample_data.dart';
import 'package:hashtomin_ghalam/services/spelling_checker.dart';

void main() {
  assert(allChapters.length == 10, 'Expected 10 chapter groups');
  assert(allLessons.length == 33, 'Expected 33 lesson sections');
  assert(getAllHardWords().isNotEmpty, 'Hard-word list is empty');
  assert(allLessons.any((item) => item.title.contains('آشپزاده وزیر')));
  assert(!allLessons.any((item) => item.title.contains('شیرزاده وزیر')));
  assert(SpellingChecker.isCorrect('می‌روم', 'میروم'));
  assert(SpellingChecker.isCorrect('علي كریم', 'علی کریم'));
  print('Data and spelling checks passed: ${allChapters.length} groups, ${allLessons.length} sections, ${getAllHardWords().length} hard words.');
}
