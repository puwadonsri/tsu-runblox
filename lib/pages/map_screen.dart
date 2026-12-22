import 'dart:async';

import 'package:flutter/material.dart';

import '../models/app_config.dart';
import '../services/game_store.dart';
import '../utils/app_colors.dart';
import '../widgets/brand.dart';
import '../widgets/campus_map.dart';
import '../widgets/common.dart';
import 'quiz_sheet.dart';

/// หน้าแผนที่วิทยาเขตและปุ่มเริ่มวิ่ง (Campus Map & Checkpoints)
class MapScreen extends StatefulWidget {
  final GameStore store;
  final VoidCallback onOpenShop;
  final VoidCallback onOpenMenu;

  const MapScreen({
    super.key,
    required this.store,
    required this.onOpenShop,
    required this.onOpenMenu,
  });

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GameToast? _toast;
  Timer? _toastTimer;

  GameStore get _store => widget.store;

  @override
  void initState() {
    super.initState();
    _store.addListener(_onStoreChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final pending = _store.toast;
      if (pending != null) _showToast(pending);
    });
  }

  @override
  void dispose() {
    _store.removeListener(_onStoreChanged);
    _toastTimer?.cancel();
    super.dispose();
  }

  void _onStoreChanged() {
    final toast = _store.toast;
    if (toast == null || toast.id == _toast?.id) return;
    _showToast(toast);
  }

  void _showToast(GameToast toast) {
    _toastTimer?.cancel();
    if (!mounted) return;
    setState(() => _toast = toast);
    _toastTimer = Timer(const Duration(seconds: 4), () {
      // clearToast จะดึง toast ถัดไปในคิวมาแสดงผ่าน _onStoreChanged
      if (_store.toast?.id == toast.id) _store.clearToast();
      if (mounted && _toast?.id == toast.id) setState(() => _toast = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) => Column(
        children: [
          _header(),
          _statsRow(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(color: Colors.white.withValues(alpha: .9), width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: .3),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: CampusMapView(
                        checkpoints: _store.config.checkpoints,
                        completedIds: _store.completedIds,
                        kcal: _store.kcal,
                        running: _store.running,
                        avatar: _store.avatar,
                        onTapCheckpoint: (cp) => openCheckpoint(context, _store, cp),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    left: 10,
                    right: 10,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 260),
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween(begin: const Offset(0, -.25), end: Offset.zero).animate(animation),
                          child: child,
                        ),
                      ),
                      child: _toast == null
                          ? const SizedBox.shrink()
                          : _ToastCard(key: ValueKey(_toast!.id), toast: _toast!),
                    ),
                  ),
                ],
              ),
            ),
          ),
          _runPanel(),
        ],
      ),
    );
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 12, 2),
      child: Row(
        children: [
          GameIconButton(icon: Icons.menu_rounded, onPressed: widget.onOpenMenu, tooltip: 'เมนู'),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const RunBloxLogo(width: 126, onDark: true),
                const SizedBox(height: 3),
                Text(
                  _store.config.app.campus,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 9, color: Colors.white.withValues(alpha: .55)),
                ),
              ],
            ),
          ),
          GameIconButton(icon: Icons.storefront_rounded, onPressed: widget.onOpenShop, tooltip: 'ร้านค้า'),
        ],
      ),
    );
  }

  Widget _statsRow() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 2),
      child: Row(
        children: [
          Expanded(
            child: StatPill(
              icon: Icons.local_fire_department_rounded,
              text: '${_store.streakDays} Days',
              color: AppColors.gold,
              filled: true,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: StatPill(
              icon: Icons.monetization_on_rounded,
              text: '${formatInt(_store.points)} PTS',
              color: AppColors.goldLight,
              filled: true,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: StatPill(
              icon: Icons.bolt_rounded,
              text: '${formatInt(_store.kcal)} kcal',
              color: AppColors.orange,
              filled: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _runPanel() {
    final store = _store;
    final next = store.nextCheckpoint;

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
      child: DarkCard(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        color: const Color(0xCC0B2144),
        borderColor: Colors.white.withValues(alpha: .12),
        radius: 22,
        child: store.running ? _runningHud(store, next) : _idlePanel(store, next),
      ),
    );
  }

  Widget _idlePanel(GameStore store, Checkpoint? next) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.green.withValues(alpha: .16),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.my_location_rounded, color: AppColors.green, size: 19),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'เดิน/วิ่งในรั้ววิทยาเขตได้ (GPS)',
                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: Colors.white),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    store.hasGps
                        ? 'วัดระยะทางจริงด้วย GPS · ไม่นับเมื่อเร็วเกิน 20 กม./ชม.'
                        : 'โหมดสาธิต · ไม่มี GPS ใช้ตัวจำลองก้าว',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 10.5, color: Colors.white.withValues(alpha: .55)),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (next != null) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  'ฐานถัดไป: ฐานที่ ${next.no} · ${next.name}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'อีก ${formatInt(store.kcalUntil(next))} kcal',
                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: AppColors.goldLight),
              ),
            ],
          ),
          const SizedBox(height: 6),
          GameProgressBar(value: store.progressTo(next)),
          const SizedBox(height: 10),
        ] else ...[
          const Row(
            children: [
              Icon(Icons.verified_rounded, color: AppColors.gold, size: 18),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'ผ่านครบทุกฐานแล้ว! ยังวิ่งสะสมแต้มต่อได้เรื่อย ๆ',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.goldLight),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
        ],
        Row(
          children: [
            Expanded(
              child: GoldButton(
                label: 'เริ่มวิ่ง',
                sublabel: 'START RUN',
                icon: Icons.directions_run_rounded,
                height: 54,
                onPressed: store.startRun,
              ),
            ),
            const SizedBox(width: 10),
            _shopButton(),
          ],
        ),
        if (store.hasGps)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => store.startRun(simulated: true),
              icon: const Icon(Icons.science_rounded, size: 14, color: AppColors.orange),
              label: const Text(
                'ลองโหมดจำลอง (DEMO) — ไม่ใช้ GPS',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.orange),
              ),
            ),
          ),
        const SizedBox(height: 9),
        _goalRow(store),
      ],
    );
  }

  Widget _runningHud(GameStore store, Checkpoint? next) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(child: _liveStat('ก้าว', formatInt(store.runSteps), Icons.directions_walk_rounded, AppColors.gold)),
            _hudDivider(),
            Expanded(child: _liveStat('เมตร', formatInt(store.runMeters), Icons.straighten_rounded, AppColors.sky)),
            _hudDivider(),
            Expanded(child: _liveStat('kcal', formatInt(store.runKcal), Icons.local_fire_department_rounded, AppColors.orange)),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(color: _gpsColor(store.gpsStatus), shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                _gpsLabel(store.gpsStatus),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: _gpsColor(store.gpsStatus)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (next != null) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  'ฐานถัดไป: ฐานที่ ${next.no} · ${next.name}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'อีก ${formatInt(store.kcalUntil(next))} kcal',
                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: AppColors.goldLight),
              ),
            ],
          ),
          const SizedBox(height: 6),
          GameProgressBar(value: store.progressTo(next)),
          const SizedBox(height: 10),
        ],
        Row(
          children: [
            Expanded(
              child: GoldButton(
                label: 'หยุดพัก',
                sublabel: 'PAUSE RUN',
                icon: Icons.pause_rounded,
                height: 54,
                onPressed: store.stopRun,
              ),
            ),
            const SizedBox(width: 10),
            _shopButton(),
          ],
        ),
        const SizedBox(height: 9),
        _goalRow(store),
      ],
    );
  }

  Color _gpsColor(GpsStatus s) => switch (s) {
    GpsStatus.active => AppColors.green,
    GpsStatus.simulated => AppColors.orange,
    GpsStatus.locating || GpsStatus.weakSignal => AppColors.goldLight,
    GpsStatus.tooFast || GpsStatus.mocked => AppColors.red,
    GpsStatus.idle => Colors.white54,
  };

  String _gpsLabel(GpsStatus s) => switch (s) {
    GpsStatus.active => 'กำลังวิ่ง · GPS ปกติ',
    GpsStatus.simulated => 'กำลังวิ่ง · โหมดจำลอง (DEMO)',
    GpsStatus.locating => 'กำลังค้นหาสัญญาณ GPS…',
    GpsStatus.weakSignal => 'สัญญาณ GPS อ่อน · ออกไปที่โล่งแจ้ง',
    GpsStatus.tooFast => 'เร็วเกิน 20 กม./ชม. · ไม่นับระยะ',
    GpsStatus.mocked => 'ตรวจพบตำแหน่งจำลอง · ไม่นับระยะ',
    GpsStatus.idle => 'พร้อมวิ่ง',
  };

  Widget _hudDivider() => Container(
    width: 1,
    height: 32,
    color: Colors.white.withValues(alpha: .1),
  );

  Widget _liveStat(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800),
        ),
        Text(
          label,
          style: TextStyle(color: Colors.white.withValues(alpha: .55), fontSize: 10),
        ),
      ],
    );
  }

  Widget _goalRow(GameStore store) {
    final goal = store.goal;
    final percent = (store.goalProgress * 100).round();
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'เป้าหมายวันนี้ ${formatInt(store.todayKcal)} / ${formatInt(goal.kcal)} kcal ($percent%)',
                style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: Colors.white.withValues(alpha: .62)),
              ),
              const SizedBox(height: 4),
              GameProgressBar(value: store.goalProgress, color: AppColors.green, height: 5),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Icon(
          store.goalProgress >= 1 ? Icons.emoji_events_rounded : Icons.track_changes_rounded,
          size: 18,
          color: store.goalProgress >= 1 ? AppColors.gold : Colors.white.withValues(alpha: .45),
        ),
      ],
    );
  }

  Widget _shopButton() {
    return Material(
      color: Colors.white.withValues(alpha: .08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.gold.withValues(alpha: .55)),
      ),
      child: InkWell(
        onTap: widget.onOpenShop,
        borderRadius: BorderRadius.circular(16),
        child: const SizedBox(
          width: 54,
          height: 54,
          child: Icon(Icons.storefront_rounded, color: AppColors.gold, size: 24),
        ),
      ),
    );
  }
}

class _ToastCard extends StatelessWidget {
  final GameToast toast;

  const _ToastCard({super.key, required this.toast});

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (toast.icon) {
      'flag' => (Icons.flag_rounded, AppColors.gold),
      'trophy' => (Icons.emoji_events_rounded, AppColors.gold),
      'gift' => (Icons.card_giftcard_rounded, AppColors.green),
      'badge' => (Icons.military_tech_rounded, AppColors.goldLight),
      'run' => (Icons.directions_run_rounded, AppColors.sky),
      _ => (Icons.local_fire_department_rounded, AppColors.orange),
    };

    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF27406B), Color(0xFF11294F)]),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: .65), width: 1.4),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: .35), blurRadius: 16, offset: const Offset(0, 6)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: color.withValues(alpha: .18), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  toast.title,
                  style: TextStyle(color: color, fontSize: 13.5, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 2),
                Text(
                  toast.message,
                  style: TextStyle(color: Colors.white.withValues(alpha: .8), fontSize: 11.5, height: 1.3),
                ),
                if (toast.progress != null) ...[
                  const SizedBox(height: 6),
                  GameProgressBar(value: toast.progress!, color: color, height: 6),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
