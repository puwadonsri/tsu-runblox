import 'package:flutter/material.dart';

import '../models/app_config.dart';
import '../services/game_store.dart';
import '../utils/app_colors.dart';
import '../widgets/common.dart';
import 'quiz_sheet.dart';

/// หน้าเส้นทางของกิจกรรม (Route & Quest Tracker)
class RouteScreen extends StatelessWidget {
  final GameStore store;

  const RouteScreen({super.key, required this.store});

  static const _icons = [
    Icons.science_rounded,
    Icons.hotel_rounded,
    Icons.menu_book_rounded,
    Icons.restaurant_rounded,
    Icons.account_balance_rounded,
  ];

  static const _colors = [
    Color(0xFFE86A4A),
    Color(0xFFE9A23B),
    Color(0xFF4F86D8),
    Color(0xFFE2703A),
    Color(0xFF5A7FC0),
  ];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final checkpoints = store.config.checkpoints;
        final completed = store.completedCount;
        final total = checkpoints.length;
        final allDone = total > 0 && completed >= total;

        return ListView(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 16),
          children: [
            const SectionTitle(title: 'เส้นทางของกิจกรรม', subtitle: 'ROUTE PROGRESS'),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: StatPill(
                    icon: Icons.local_fire_department_rounded,
                    text: '${store.streakDays} Days',
                    color: AppColors.gold,
                    filled: true,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: StatPill(
                    icon: Icons.monetization_on_rounded,
                    text: '${formatInt(store.points)} PTS',
                    color: AppColors.goldLight,
                    filled: true,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: StatPill(
                    icon: Icons.bolt_rounded,
                    text: '${formatInt(store.kcal)} kcal',
                    color: AppColors.orange,
                    filled: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            DarkCard(
              padding: const EdgeInsets.fromLTRB(12, 14, 12, 6),
              child: checkpoints.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'ยังไม่มีฐานกิจกรรมในเส้นทาง',
                        style: TextStyle(color: Colors.white.withValues(alpha: .6)),
                      ),
                    )
                  : Column(
                      children: [
                        for (var i = 0; i < checkpoints.length; i++) _tile(context, i, checkpoints[i]),
                      ],
                    ),
            ),
            const SizedBox(height: 14),
            _rewardCard(context, completed, total, allDone),
          ],
        );
      },
    );
  }

  Widget _tile(BuildContext context, int index, Checkpoint cp) {
    final completed = store.isCheckpointCompleted(cp);
    final unlocked = store.isCheckpointUnlocked(cp);
    final last = index == store.config.checkpoints.length - 1;
    final color = _colors[index % _colors.length];
    final icon = _icons[index % _icons.length];

    final String statusText;
    final Color statusColor;
    if (completed) {
      statusText = '✓ ผ่านแล้ว · +${cp.points} PTS';
      statusColor = AppColors.green;
    } else if (unlocked) {
      statusText = 'พร้อมทำแบบทดสอบ · รับ ${cp.points} PTS';
      statusColor = AppColors.gold;
    } else {
      statusText = 'ต้องเผาผลาญอีก ${formatInt(store.kcalUntil(cp))} kcal';
      statusColor = Colors.white.withValues(alpha: .5);
    }

    return InkWell(
      onTap: () => openCheckpoint(context, store, cp),
      borderRadius: BorderRadius.circular(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 52,
            child: Column(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: completed || unlocked ? color : const Color(0xFF1B355F),
                        border: Border.all(
                          color: completed
                              ? AppColors.green
                              : unlocked
                              ? Colors.white
                              : Colors.white.withValues(alpha: .18),
                          width: completed ? 2.6 : 2,
                        ),
                        boxShadow: completed || unlocked
                            ? [
                                BoxShadow(
                                  color: color.withValues(alpha: .4),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ]
                            : null,
                      ),
                      child: Icon(
                        icon,
                        color: completed || unlocked ? Colors.white : Colors.white.withValues(alpha: .35),
                        size: 24,
                      ),
                    ),
                    if (completed)
                      Positioned(
                        right: -3,
                        bottom: -3,
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: AppColors.green,
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0xFF0C2347), width: 2),
                          ),
                          child: const Icon(Icons.check_rounded, color: Colors.white, size: 12),
                        ),
                      )
                    else if (!unlocked)
                      Positioned(
                        right: -3,
                        bottom: -3,
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: const Color(0xFF24426E),
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0xFF0C2347), width: 2),
                          ),
                          child: Icon(Icons.lock_rounded, color: Colors.white.withValues(alpha: .6), size: 11),
                        ),
                      ),
                  ],
                ),
                if (!last)
                  _DashedConnector(
                    height: 40,
                    color: completed ? AppColors.green.withValues(alpha: .65) : Colors.white.withValues(alpha: .16),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 10 : 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'ฐานที่ ${cp.no}',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: .8,
                          color: AppColors.goldLight.withValues(alpha: .9),
                        ),
                      ),
                      const Spacer(),
                      if (unlocked && !completed)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                          decoration: BoxDecoration(
                            color: AppColors.orange.withValues(alpha: .2),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.orange.withValues(alpha: .6)),
                          ),
                          child: const Text(
                            'ทำแบบทดสอบ',
                            style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: AppColors.orange),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    cp.name,
                    style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: Colors.white, height: 1.25),
                  ),
                  if (cp.detail.isNotEmpty) ...[
                    const SizedBox(height: 1),
                    Text(
                      cp.detail,
                      style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: .5)),
                    ),
                  ],
                  const SizedBox(height: 5),
                  Text(
                    statusText,
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: statusColor),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _rewardCard(BuildContext context, int completed, int total, bool allDone) {
    final claimed = store.routeRewardClaimed;
    final ratio = total == 0 ? 0.0 : (completed / total).clamp(0.0, 1.0);

    return DarkCard(
      glow: allDone && !claimed,
      borderColor: AppColors.gold.withValues(alpha: .55),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: .18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.card_giftcard_rounded, color: AppColors.gold, size: 24),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'รางวัลเส้นทางวันนี้',
                      style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: Colors.white),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'รับ +100 PTS เมื่อผ่านครบ $total ฐาน',
                      style: TextStyle(fontSize: 11.5, color: Colors.white.withValues(alpha: .6)),
                    ),
                  ],
                ),
              ),
              Text(
                '$completed/$total',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.goldLight),
              ),
            ],
          ),
          const SizedBox(height: 10),
          GameProgressBar(value: ratio, color: AppColors.gold),
          const SizedBox(height: 12),
          if (allDone)
            GoldButton(
              label: claimed ? 'รับรางวัลแล้ว' : 'รับรางวัลเส้นทาง +100 PTS',
              sublabel: claimed ? 'CLAIMED' : 'CLAIM ROUTE REWARD',
              height: 48,
              fontSize: 15,
              onPressed: claimed ? null : () => store.claimRouteReward(),
            )
          else
            Text(
              'ผ่านแล้ว $completed จาก $total ฐาน · วิ่งต่ออีกนิดเพื่อรับรางวัล!',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.goldLight),
            ),
        ],
      ),
    );
  }
}

class _DashedConnector extends StatelessWidget {
  final double height;
  final Color color;

  const _DashedConnector({required this.height, required this.color});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(2, height),
      painter: _DashPainter(color),
    );
  }
}

class _DashPainter extends CustomPainter {
  final Color color;

  const _DashPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    var y = 4.0;
    while (y < size.height - 3) {
      canvas.drawLine(Offset(1, y), Offset(1, y + 5), paint);
      y += 10;
    }
  }

  @override
  bool shouldRepaint(_DashPainter oldDelegate) => oldDelegate.color != color;
}
