import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'theme.dart';
import 'services/progress_service.dart';
import 'services/tts_service.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  final progress = ProgressService();
  await progress.init();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: progress),
        Provider(create: (_) => TtsService()),
      ],
      child: const HashtominGhalamApp(),
    ),
  );
}

class HashtominGhalamApp extends StatelessWidget {
  const HashtominGhalamApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'هشتمین قلم',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const HomeScreen(),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child!,
        );
      },
    );
  }
}
