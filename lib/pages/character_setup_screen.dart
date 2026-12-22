import 'package:flutter/material.dart';

import '../models/app_config.dart';
import '../services/game_store.dart';
import '../utils/app_colors.dart';
import '../widgets/avatar.dart';
import '../widgets/common.dart';
import 'tutorial_screen.dart';

/// หน้าสร้างอวาตาร์และตั้งเป้าหมายรายวัน (Character & Goal Setup)
class CharacterSetupScreen extends StatefulWidget {
  final GameStore store;

  const CharacterSetupScreen({super.key, required this.store});

  @override
  State<CharacterSetupScreen> createState() => _CharacterSetupScreenState();
}

class _CharacterSetupScreenState extends State<CharacterSetupScreen> {
  late final TextEditingController _name;
  late int _avatarIndex;
  late int _goalIndex;
  late bool _alerts;

  @override
  void initState() {
    super.initState();
    final store = widget.store;
    _name = TextEditingController(text: store.name.isNotEmpty ? store.name : 'น้องทักษิณ');
    _avatarIndex = store.avatarIndex;
    _goalIndex = store.goalIndex;
    _alerts = store.calorieAlerts;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _cycleAvatar(int delta) {
    final count = widget.store.config.avatars.length;
    if (count == 0) return;
    setState(() => _avatarIndex = (_avatarIndex + delta + count) % count);
  }

  void _ready() {
    widget.store.completeOnboarding(
      name: _name.text,
      avatarIndex: _avatarIndex,
      goalIndex: _goalIndex,
      calorieAlerts: _alerts,
    );
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => TutorialScreen(store: widget.store)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final config = widget.store.config;
    final avatar = config.avatarAt(_avatarIndex);
    final goals = config.goals;
    final goal = goals.isEmpty ? null : goals[_goalIndex.clamp(0, goals.length - 1)];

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
                  colors: [Color(0xFFBFE3FF), AppColors.background],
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
                          IconButton(
                            tooltip: 'ย้อนกลับ',
                            onPressed: () => Navigator.maybePop(context),
                            icon: const Icon(Icons.arrow_back_ios_new, size: 20, color: AppColors.ink),
                          ),
                          const Spacer(),
                        ],
                      ),
                      const Text(
                        'สร้างอวาตาร์ & ตั้งเป้าหมาย',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: AppColors.ink),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '(ตัวละคร / เสื้อผ้า / เป้าหมายวิ่ง)',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: AppColors.muted.withValues(alpha: .85)),
                      ),
                      const SizedBox(height: 14),
                      _avatarStage(avatar),
                      const SizedBox(height: 14),
                      _nameField(),
                      const SizedBox(height: 14),
                      if (goal != null) _goalCard(goal, goals),
                      const SizedBox(height: 12),
                      _alertCard(),
                      const SizedBox(height: 20),
                      GoldButton(
                        label: 'พร้อมแล้ว!',
                        sublabel: 'READY TO RUN',
                        height: 56,
                        onPressed: _ready,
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

  Widget _avatarStage(AvatarPreset avatar) {
    return Container(
      height: 252,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: Colors.white, width: 2),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFD5EDFF), Color(0xFFF2F9FF)],
        ),
        boxShadow: [
          BoxShadow(color: const Color(0x14003070), blurRadius: 18, offset: const Offset(0, 8)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // แสงเรืองหลังตัวละคร
          Container(
            width: 176,
            height: 176,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [Colors.white.withValues(alpha: .9), Colors.white.withValues(alpha: .0)],
              ),
            ),
          ),
          // พื้นstage
          Positioned(
            bottom: 42,
            child: Container(
              width: 190,
              height: 26,
              decoration: BoxDecoration(
                color: const Color(0xFF8FC6F2).withValues(alpha: .35),
                borderRadius: BorderRadius.circular(50),
              ),
            ),
          ),
          Transform.translate(
            offset: const Offset(0, 6),
            child: VoxelAvatar(preset: avatar, size: 158),
          ),
          Positioned(
            left: 12,
            child: _arrowButton(Icons.chevron_left_rounded, () => _cycleAvatar(-1)),
          ),
          Positioned(
            right: 12,
            child: _arrowButton(Icons.chevron_right_rounded, () => _cycleAvatar(1)),
          ),
          Positioned(
            bottom: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.line),
                boxShadow: [
                  BoxShadow(color: const Color(0x14003070), blurRadius: 8, offset: const Offset(0, 3)),
                ],
              ),
              child: Text(
                avatar.label,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.navy),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _arrowButton(IconData icon, VoidCallback onTap) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 3,
      shadowColor: const Color(0x33003070),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icon, color: AppColors.navy, size: 28),
        ),
      ),
    );
  }

  Widget _nameField() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          const Icon(Icons.badge_outlined, color: AppColors.navy, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _name,
              maxLength: 18,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.ink),
              decoration: const InputDecoration(
                labelText: 'ชื่อนักวิ่ง (Runner Name)',
                counterText: '',
                border: InputBorder.none,
                labelStyle: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.navy),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _goalCard(DailyGoal selected, List<DailyGoal> goals) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.line),
        boxShadow: [
          BoxShadow(color: const Color(0x10003070), blurRadius: 14, offset: const Offset(0, 5)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.track_changes_rounded, color: AppColors.goldDeep, size: 20),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'เป้าหมายการเดิน-วิ่ง (Daily Goal):',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: AppColors.ink),
                ),
              ),
            ],
          ),
          if (goals.length > 1)
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: AppColors.gold,
                inactiveTrackColor: AppColors.line,
                thumbColor: AppColors.goldDeep,
                overlayColor: AppColors.gold.withValues(alpha: .18),
                trackHeight: 7,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 11),
              ),
              child: Slider(
                value: _goalIndex.toDouble().clamp(0, (goals.length - 1).toDouble()),
                min: 0,
                max: (goals.length - 1).toDouble(),
                divisions: goals.length - 1,
                onChanged: (v) => setState(() => _goalIndex = v.round()),
              ),
            )
          else
            const SizedBox(height: 8),
          Row(
            children: [
              for (var i = 0; i < goals.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(child: _goalOption(goals[i], i == _goalIndex, () => setState(() => _goalIndex = i))),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'เป้าหมายที่เลือก: ${selected.subtitle}${selected.recommended ? ' · แนะนำสำหรับนิสิต' : ''}',
            style: const TextStyle(fontSize: 11.5, color: AppColors.muted, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _goalOption(DailyGoal goal, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFFF6DC) : const Color(0xFFF5F8FD),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? AppColors.gold : AppColors.line, width: selected ? 2 : 1),
        ),
        child: Column(
          children: [
            if (goal.recommended)
              Container(
                margin: const EdgeInsets.only(bottom: 4),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                decoration: BoxDecoration(color: AppColors.gold, borderRadius: BorderRadius.circular(8)),
                child: const Text(
                  'แนะนำ',
                  style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w900, color: AppColors.ink),
                ),
              ),
            Text(
              '${formatInt(goal.steps)} ก้าว',
              maxLines: 1,
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: AppColors.ink),
            ),
            const SizedBox(height: 2),
            Text(
              '${goal.kcal} kcal',
              maxLines: 1,
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.ink.withValues(alpha: .6)),
            ),
            const SizedBox(height: 2),
            Text(
              goal.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 9.5, color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _alertCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 8, 10, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3D6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.notifications_active_rounded, color: AppColors.goldDeep, size: 21),
          ),
          const SizedBox(width: 11),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'เปิดแจ้งเตือนแคลอรีอัตโนมัติ',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: AppColors.ink),
                ),
                Text(
                  '(Calorie Alerts)',
                  style: TextStyle(fontSize: 11, color: AppColors.muted),
                ),
              ],
            ),
          ),
          Switch(
            value: _alerts,
            onChanged: (v) => setState(() => _alerts = v),
            activeThumbColor: Colors.white,
            activeTrackColor: AppColors.gold,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: AppColors.line,
          ),
        ],
      ),
    );
  }
}
