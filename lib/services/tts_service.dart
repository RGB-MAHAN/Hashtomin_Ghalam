import 'package:flutter/services.dart';

class TtsService {
  static const MethodChannel _channel = MethodChannel('hashtomin/tts');

  Future<void> speak(String text) async {
    if (text.trim().isEmpty) return;
    try {
      await _channel.invokeMethod<bool>('speak', {'text': text});
    } on PlatformException {
      // موتور گفتار یا زبان فارسی ممکن است روی دستگاه فعال نباشد.
    } on MissingPluginException {
      // در تست‌ها یا پیش‌نمایش‌های بدون پلتفرم اندروید، گفتار در دسترس نیست.
    }
  }

  Future<void> stop() async {
    try {
      await _channel.invokeMethod<bool>('stop');
    } on PlatformException {
      // موتور گفتار در این دستگاه در دسترس نیست.
    } on MissingPluginException {
      // کانال بومی فقط در نسخهٔ اندروید ثبت می‌شود.
    }
  }
}
