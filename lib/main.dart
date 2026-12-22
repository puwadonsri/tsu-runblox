import 'package:flutter/material.dart';

import 'pages/splash_screen.dart';
import 'utils/app_colors.dart';

void main() {
  runApp(const TSURunBloxApp());
}

class TSURunBloxApp extends StatelessWidget {
  const TSURunBloxApp({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.gold,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.navy,
      secondary: AppColors.gold,
      surface: AppColors.background,
    );

    return MaterialApp(
      title: 'TSU RunBlox',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: AppColors.background,
        splashFactory: InkRipple.splashFactory,
        textSelectionTheme: const TextSelectionThemeData(
          cursorColor: AppColors.navy,
          selectionColor: Color(0x334FA9EE),
          selectionHandleColor: AppColors.navy,
        ),
      ),
      home: const SplashScreen(),
    );
  }
}
