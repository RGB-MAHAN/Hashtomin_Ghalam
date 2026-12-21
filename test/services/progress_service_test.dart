import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hashtomin_ghalam/services/progress_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('دادهٔ خراب پیشرفت باعث توقف برنامه نمی‌شود', () async {
    SharedPreferences.setMockInitialValues({'lesson_progress': '{broken json'});
    final service = ProgressService();
    await service.init();
    expect(service.getLessonProgress('lesson-1'), 0.0);
    service.updateLessonProgress('lesson-1', 1.5);
    expect(service.getLessonProgress('lesson-1'), 1.0);
  });

  test('نوع دادهٔ خراب در حافظهٔ ذخیره‌شده مانع شروع برنامه نمی‌شود', () async {
    SharedPreferences.setMockInitialValues({'mastered_words': 42});
    final service = ProgressService();
    await service.init();
    expect(service.getLessonProgress('lesson-1'), 0.0);
    expect(service.weakWordsList, isEmpty);
    expect(service.totalAttempts, 0);
  });
}
