import 'package:flutter/material.dart';

import '../models/app_config.dart';
import '../services/game_store.dart';
import '../utils/app_colors.dart';
import '../widgets/common.dart';
import 'home_shell.dart';

/// หน้าสอนวิธีเล่น 3 ขั้นตอน (Tutorial & First Quest)
class TutorialScreen extends StatelessWidget {
  final GameStore store;

  /// true = เปิดซ้ำจากเมนูในเกม (มีปุ่มย้อนกลับ)
  final bool replay;

  const TutorialScreen({super.key, required this.store, this.replay = false});

  void _startQuest(BuildContext context) {
    if (replay) {
      Navigator.maybePop(context);
      return;
    }
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => HomeShell(store: store)),
      (route) => false,
    );
  }

  IconData _icon(String key) => switch (key) {
    'quiz' => Icons.quiz_rounded,
    'shop' => Icons.storefront_rounded,
    _ => Icons.map_rounded,
  };

  Color _color(String key) => switch (key) {
    'quiz' => AppColors.orange,
    'shop' => AppColors.green,
    _ => AppColors.sky,
  };

  @override
  Widget build(BuildContext context) {
    final steps = store.config.tutorial;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 230,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFCDEBFF), AppColors.background],
                ),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          if (replay)
                            IconButton(
                              tooltip: 'ย้อนกลับ',
                              onPressed: () => Navigator.maybePop(context),
                              icon: const Icon(Icons.arrow_back_ios_new, size: 20, color: AppColors.ink),
                            )
                          else
                            const SizedBox(height: 48),
                          const Spacer(),
                        ],
                      ),
                      const Text(
                        'วิธีเล่นง่าย ๆ ใน 3 ขั้นตอน!',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: AppColors.ink),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'TUTORIAL & FIRST QUEST',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.4,
                          color: AppColors.muted.withValues(alpha: .85),
                        ),
                      ),
                      const SizedBox(height: 16),
                      for (var i = 0; i < steps.length; i++) ...[
                        _stepCard(i + 1, steps[i]),
                        const SizedBox(height: 12),
                      ],
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF6DC),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.gold.withValues(alpha: .55)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.card_giftcard_rounded, color: AppColors.goldDeep, size: 20),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                '+100 PTS ในชั่วโมงแรก! (โบนัสต้อนรับเข้าสู่กระเป๋าแล้ว)',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.ink.withValues(alpha: .88),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      GoldButton(
                        label: replay ? 'เข้าใจแล้ว' : 'เริ่มฐานแรกเลย!',
                        sublabel: replay ? 'GOT IT' : 'START FIRST QUEST',
                        height: 56,
                        onPressed: () => _startQuest(context),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepCard(int number, TutorialStep step) {
    final color = _color(step.icon);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.line),
        boxShadow: [
          BoxShadow(color: const Color(0x10003070), blurRadius: 14, offset: const Offset(0, 6)),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .14),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(_icon(step.icon), color: color, size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(color: AppColors.navy, shape: BoxShape.circle),
                      child: Text(
                        '$number',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        step.title,
                        style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: AppColors.ink),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  step.detail,
                  style: const TextStyle(fontSize: 12.5, height: 1.45, color: AppColors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
