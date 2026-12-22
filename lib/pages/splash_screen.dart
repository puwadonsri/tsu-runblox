import 'package:flutter/material.dart';

import '../services/config_service.dart';
import '../services/game_store.dart';
import '../services/location_service.dart';
import '../utils/app_colors.dart';
import '../widgets/brand.dart';
import 'home_shell.dart';
import 'welcome_screen.dart';

/// หน้าโหลดแอป — เตรียม config และสถานะเกม แล้วพาไปหน้าแรกหรือหน้าเริ่มต้น
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const _minDuration = Duration(milliseconds: 1500);

  String? _error;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    setState(() => _error = null);
    final delay = Future<void>.delayed(_minDuration);
    try {
      final config = await ConfigService.load();
      final store = await GameStore.load(config, source: const GeolocatorSource());
      await delay;
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => store.signedIn ? HomeShell(store: store) : WelcomeScreen(store: store),
        ),
      );
    } catch (e) {
      await delay;
      if (!mounted) return;
      setState(() => _error = 'โหลดข้อมูลไม่สำเร็จ: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.skyLight,
      body: DayBackdrop(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
            child: Column(
              children: [
                const Spacer(flex: 3),
                const RunBloxLogo(width: 300),
                const SizedBox(height: 18),
                const Text(
                  'วิ่ง-เดิน เก็บแต้ม ลุ้นรางวัล\nมหาวิทยาลัยทักษิณ วิทยาเขตพัทลุง',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    height: 1.45,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const Spacer(flex: 3),
                if (_error != null) _errorBox() else _loading(),
                const Spacer(flex: 2),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset('assets/images/tsu_seal.png', height: 30, semanticLabel: 'ตรามหาวิทยาลัยทักษิณ'),
                    const SizedBox(width: 10),
                    Text(
                      'THAKSIN UNIVERSITY · PHATTHALUNG',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: .8,
                        color: Colors.white.withValues(alpha: .9),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _loading() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(
          width: 26,
          height: 26,
          child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white),
        ),
        const SizedBox(height: 12),
        Text(
          'กำลังเตรียมสนามวิ่ง...',
          style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: .85)),
        ),
      ],
    );
  }

  Widget _errorBox() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .92),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            _error!,
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.red, fontSize: 12.5),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: _start,
          style: FilledButton.styleFrom(backgroundColor: AppColors.navy),
          child: const Text('ลองใหม่'),
        ),
      ],
    );
  }
}
