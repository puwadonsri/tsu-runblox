import 'package:flutter/material.dart';

import '../services/game_store.dart';
import '../utils/app_colors.dart';
import '../widgets/about_dialog.dart';
import '../widgets/avatar.dart';
import '../widgets/common.dart';

/// หน้าโปรไฟล์และการตั้งค่า (Profile & Settings)
class ProfileScreen extends StatelessWidget {
  final GameStore store;
  final VoidCallback onOpenShop;
  final VoidCallback onReplayTutorial;
  final VoidCallback onSignedOut;

  const ProfileScreen({
    super.key,
    required this.store,
    required this.onOpenShop,
    required this.onReplayTutorial,
    required this.onSignedOut,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final app = store.config.app;
        final badges = store.config.badges.where((b) => store.badgeIds.contains(b.id)).length;
        final subtitleParts = [
          if (store.year.isNotEmpty) store.year,
          if (!store.isGuest && store.major.isNotEmpty) 'สาขา${store.major}',
        ];

        return ListView(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 22),
          children: [
            const SectionTitle(title: 'โปรไฟล์ & ตั้งค่าความปลอดภัย', subtitle: 'PROFILE & SETTINGS'),
            const SizedBox(height: 10),
            DarkCard(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  AvatarBubble(
                    preset: store.avatar,
                    size: 68,
                    background: Colors.white.withValues(alpha: .1),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                store.name.isEmpty ? 'นักวิ่ง TSU' : store.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white),
                              ),
                            ),
                            if (store.isGuest) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.sky.withValues(alpha: .2),
                                  borderRadius: BorderRadius.circular(9),
                                  border: Border.all(color: AppColors.sky.withValues(alpha: .5)),
                                ),
                                child: const Text(
                                  'GUEST',
                                  style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w900, color: AppColors.skyLight),
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (subtitleParts.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitleParts.join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: .72)),
                          ),
                        ],
                        if (store.faculty.isNotEmpty) ...[
                          const SizedBox(height: 1),
                          Text(
                            store.faculty,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: .5)),
                          ),
                        ],
                        const SizedBox(height: 4),
                        Text(
                          'เป้าหมายวันนี้ ${store.goal.subtitle} · เหรียญ $badges/${store.config.badges.length}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AppColors.goldLight),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: StatTile(
                    icon: Icons.monetization_on_rounded,
                    color: AppColors.gold,
                    value: formatInt(store.points),
                    label: 'แต้มสะสม (PTS)',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: StatTile(
                    icon: Icons.straighten_rounded,
                    color: AppColors.sky,
                    value: '${store.distanceKm.toStringAsFixed(1)} km',
                    label: 'ระยะทางรวม',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: StatTile(
                    icon: Icons.local_fire_department_rounded,
                    color: AppColors.orange,
                    value: formatInt(store.kcal),
                    label: 'แคลอรีรวม',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: StatTile(
                    icon: Icons.directions_walk_rounded,
                    color: AppColors.green,
                    value: formatInt(store.steps),
                    label: 'ก้าวสะสม',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: StatTile(
                    icon: Icons.flag_rounded,
                    color: AppColors.goldLight,
                    value: '${store.completedCount}/${store.totalCheckpoints}',
                    label: 'ฐานที่ผ่านแล้ว',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: StatTile(
                    icon: Icons.calendar_month_rounded,
                    color: AppColors.orange,
                    value: '${store.streakDays} วัน',
                    label: 'วิ่งต่อเนื่อง',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const SectionTitle(title: 'การตั้งค่า & ความปลอดภัย', subtitle: 'SAFETY & SETTINGS'),
            const SizedBox(height: 8),
            DarkCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: [
                  _antiSpoofRow(context),
                  const _CardDivider(),
                  _switchRow(
                    icon: Icons.notifications_active_rounded,
                    color: AppColors.gold,
                    title: 'แจ้งเตือนแคลอรีอัตโนมัติ',
                    subtitle: 'Calorie Alert · แจ้งเตือนเมื่อเผาผลาญถึงเป้าหมาย',
                    value: store.calorieAlerts,
                    onChanged: (v) => store.calorieAlerts = v,
                  ),
                  const _CardDivider(),
                  _switchRow(
                    icon: Icons.share_rounded,
                    color: AppColors.sky,
                    title: 'แชร์ให้กับเพื่อน',
                    subtitle: 'Share · แสดงอันดับของฉันในกลุ่มเพื่อน (สาธิต)',
                    value: store.shareWithFriends,
                    onChanged: (v) => store.shareWithFriends = v,
                  ),
                  const _CardDivider(),
                  _switchRow(
                    icon: Icons.health_and_safety_rounded,
                    color: AppColors.green,
                    title: 'ความปลอดภัย: ข้อความฉุกเฉิน',
                    subtitle: 'Safety Alert · แจ้งเตือนทีมฉุกเฉิน (สาธิต ไม่ส่งจริง)',
                    value: store.safetyAlert,
                    onChanged: (v) => store.safetyAlert = v,
                  ),
                  const _CardDivider(),
                  _linkRow(
                    icon: Icons.storefront_rounded,
                    color: AppColors.gold,
                    title: 'ร้านค้าแลกรางวัล',
                    subtitle: 'Rewards Shop · แลกของรางวัลด้วยแต้ม',
                    onTap: onOpenShop,
                  ),
                  const _CardDivider(),
                  _linkRow(
                    icon: Icons.help_outline_rounded,
                    color: AppColors.sky,
                    title: 'วิธีเล่น & ภารกิจแรก',
                    subtitle: 'Tutorial · ทบทวนวิธีเล่น 3 ขั้นตอน',
                    onTap: onReplayTutorial,
                  ),
                  const _CardDivider(),
                  _linkRow(
                    icon: Icons.info_outline_rounded,
                    color: Colors.white70,
                    title: 'เกี่ยวกับ ${app.name}',
                    subtitle: 'เวอร์ชัน ${app.version} · ${app.campus}',
                    onTap: () => showAboutRunBlox(context, app),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => _logout(context),
              icon: const Icon(Icons.logout_rounded, size: 19),
              label: const Text('บันทึกข้อมูลและออกจากระบบ (LOGOUT)'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFFF9A8A),
                backgroundColor: AppColors.red.withValues(alpha: .12),
                minimumSize: const Size.fromHeight(50),
                side: BorderSide(color: AppColors.red.withValues(alpha: .55)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                textStyle: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: Text(
                '${app.name} v${app.version} · ${app.campus}',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 10.5, color: Colors.white.withValues(alpha: .4)),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _iconBox(IconData icon, Color color) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: color.withValues(alpha: .18),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }

  Widget _antiSpoofRow(BuildContext context) {
    return InkWell(
      onTap: () => _showAntiSpoofInfo(context),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
        child: Row(
          children: [
            _iconBox(Icons.gpp_good_rounded, AppColors.green),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'ป้องกันการโกง GPS',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.white),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'วัดระยะด้วย GPS จริง · ตัดความเร็วเกิน 20 กม./ชม. และตำแหน่งจำลอง',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 10.5, height: 1.3, color: Colors.white.withValues(alpha: .5)),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.green.withValues(alpha: .16),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.green.withValues(alpha: .45)),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.verified_rounded, size: 14, color: AppColors.green),
                  SizedBox(width: 3),
                  Text(
                    'เปิดใช้งาน',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.green),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _switchRow({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 7, 8, 7),
      child: Row(
        children: [
          _iconBox(icon, color),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.white),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 10.5, height: 1.3, color: Colors.white.withValues(alpha: .5)),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.ink,
            activeTrackColor: AppColors.gold,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: Colors.white.withValues(alpha: .16),
          ),
        ],
      ),
    );
  }

  Widget _linkRow({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
        child: Row(
          children: [
            _iconBox(icon, color),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.white),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 10.5, color: Colors.white.withValues(alpha: .5)),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right_rounded, color: Colors.white54, size: 21),
          ],
        ),
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    final ok = await showConfirmDialog(
      context,
      title: 'ออกจากระบบ?',
      message: 'ข้อมูลการวิ่ง แต้ม และคูปองจะถูกบันทึกไว้ในเครื่องนี้\nคุณสามารถเข้าสู่ระบบอีกครั้งเพื่อเล่นต่อได้',
      confirmLabel: 'ออกจากระบบ',
      cancelLabel: 'ยกเลิก',
      destructive: true,
    );
    if (!ok) return;
    store.signOut();
    onSignedOut();
  }

  Future<void> _showAntiSpoofInfo(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF0E2A55),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.gpp_good_rounded, color: AppColors.green),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'ป้องกันการโกง GPS',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Colors.white),
              ),
            ),
          ],
        ),
        content: Text(
          'ระยะทางวัดจาก GPS ของอุปกรณ์ แล้วแปลงเป็นก้าว (1 ก้าว ≈ 0.72 ม.)\n\n'
          '• ไม่นับจุดที่สัญญาณคลาดเคลื่อนเกิน 30 ม.\n'
          '• ไม่นับช่วงที่ความเร็วเกิน 20 กม./ชม. หรือกระโดดตำแหน่งผิดปกติ\n'
          '• ไม่นับตำแหน่งจากแอปจำลองตำแหน่ง (ตรวจได้บน Android)\n'
          '• ยังไม่ตรวจว่าอยู่ในพื้นที่มหาวิทยาลัย และยังไม่ใช้ Health API\n'
          '• โหมดจำลอง (DEMO) บนหน้าแผนที่ไม่ใช้ GPS และนับก้าวสุ่มเพื่อทดสอบเกม',
          style: TextStyle(fontSize: 12.5, height: 1.55, color: Colors.white.withValues(alpha: .78)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'เข้าใจแล้ว',
              style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.goldLight),
            ),
          ),
        ],
      ),
    );
  }
}

class _CardDivider extends StatelessWidget {
  const _CardDivider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 14,
      endIndent: 14,
      color: Colors.white.withValues(alpha: .07),
    );
  }
}
