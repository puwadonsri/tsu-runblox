import 'package:flutter/material.dart';

import '../models/app_config.dart';
import '../services/game_store.dart';
import '../utils/app_colors.dart';
import '../widgets/avatar.dart';
import '../widgets/brand.dart';
import '../widgets/common.dart';
import 'login_screen.dart';

/// หน้าแรกของแอป (Splash & Welcome) — แนะนำเกมและปุ่มเริ่มผจญภัย
class WelcomeScreen extends StatelessWidget {
  final GameStore store;

  const WelcomeScreen({super.key, required this.store});

  void _start(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => LoginScreen(store: store)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = store.config.app;
    final avatar = store.config.avatarAt(0);

    return Scaffold(
      backgroundColor: AppColors.skyLight,
      body: DayBackdrop(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 18),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight - 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      children: [
                        const SizedBox(height: 6),
                        const RunBloxLogo(width: 310),
                        const SizedBox(height: 12),
                        Text(
                          app.tagline,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'TSU RUNBLOX · CAMPUS RUNNING GAME',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.6,
                            color: AppColors.ink.withValues(alpha: .55),
                          ),
                        ),
                        const SizedBox(height: 18),
                        _campusCard(avatar),
                      ],
                    ),
                    Column(
                      children: [
                        const SizedBox(height: 20),
                        GoldButton(
                          label: 'เริ่มผจญภัย',
                          sublabel: 'GET STARTED',
                          height: 58,
                          onPressed: () => _start(context),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const RobloxMark(size: 17, color: AppColors.ink),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                app.robloxNote,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.ink.withValues(alpha: .78),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        TextButton(
                          onPressed: () => _start(context),
                          child: Text(
                            'มีรหัสนิสิตแล้ว? เข้าสู่ระบบ',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.navy.withValues(alpha: .85),
                            ),
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset('assets/images/tsu_seal.png', height: 26, semanticLabel: 'ตรามหาวิทยาลัยทักษิณ'),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                app.campus,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.navy,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _campusCard(AvatarPreset avatar) {
    return Container(
      height: 210,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [
          BoxShadow(color: const Color(0x33003070), blurRadius: 24, offset: const Offset(0, 10)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/images/campus.jpg', fit: BoxFit.cover, excludeFromSemantics: true),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x00003060), Color(0xCC071B3A)],
                stops: [.35, 1],
              ),
            ),
          ),
          Positioned(
            left: 10,
            bottom: -10,
            child: VoxelAvatar(preset: avatar, size: 132),
          ),
          Positioned(
            left: 14,
            top: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .92),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.location_on_rounded, size: 14, color: AppColors.red),
                  SizedBox(width: 4),
                  Text(
                    'TSU CAMPUS · พัทลุง',
                    style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: AppColors.ink),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: 14,
            bottom: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _mapChip(Icons.flag_rounded, '5 ฐานกิจกรรม'),
                const SizedBox(height: 7),
                _mapChip(Icons.card_giftcard_rounded, 'ลุ้นของรางวัล'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _mapChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.navy.withValues(alpha: .72),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: .2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.goldLight),
          const SizedBox(width: 5),
          Text(
            text,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white),
          ),
        ],
      ),
    );
  }
}
