import 'dart:async';

import 'package:flutter/material.dart';

import '../models/app_config.dart';
import '../services/game_store.dart';
import '../utils/app_colors.dart';
import '../widgets/avatar.dart';
import '../widgets/common.dart';

/// เปิดรายละเอียดฐานกิจกรรม: ล็อก / พร้อมทำแบบทดสอบ / ผ่านแล้ว
Future<void> openCheckpoint(BuildContext context, GameStore store, Checkpoint cp) async {
  if (store.isCheckpointCompleted(cp)) {
    await _showStatusSheet(context, store, cp);
    return;
  }
  if (!store.isCheckpointUnlocked(cp)) {
    await _showStatusSheet(context, store, cp);
    return;
  }
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: .55),
    constraints: const BoxConstraints(maxWidth: 520),
    builder: (_) => QuizSheet(store: store, checkpoint: cp),
  );
}

Widget _sheetShell(Widget child) {
  return Container(
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF1A3F75), Color(0xFF0A1F42)],
      ),
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      border: Border.all(color: AppColors.cardLine.withValues(alpha: .7)),
    ),
    child: SafeArea(top: false, child: child),
  );
}

Widget _grabber() {
  return Center(
    child: Container(
      width: 42,
      height: 4,
      margin: const EdgeInsets.only(top: 10, bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .25),
        borderRadius: BorderRadius.circular(4),
      ),
    ),
  );
}

Future<void> _showStatusSheet(BuildContext context, GameStore store, Checkpoint cp) async {
  final completed = store.isCheckpointCompleted(cp);
  final unlocked = store.isCheckpointUnlocked(cp);
  final remaining = store.kcalUntil(cp);
  final progress = store.progressTo(cp);
  final quiz = cp.quiz;

  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: .55),
    constraints: const BoxConstraints(maxWidth: 520),
    builder: (ctx) => _sheetShell(
      SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _grabber(),
            Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: completed
                        ? AppColors.gold.withValues(alpha: .2)
                        : unlocked
                        ? AppColors.orange.withValues(alpha: .2)
                        : Colors.white.withValues(alpha: .07),
                    border: Border.all(
                      color: completed
                          ? AppColors.gold
                          : unlocked
                          ? AppColors.orange
                          : Colors.white.withValues(alpha: .2),
                      width: 1.6,
                    ),
                  ),
                  child: Icon(
                    completed
                        ? Icons.verified_rounded
                        : unlocked
                        ? Icons.flag_rounded
                        : Icons.lock_rounded,
                    color: completed
                        ? AppColors.gold
                        : unlocked
                        ? AppColors.orange
                        : Colors.white.withValues(alpha: .5),
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ฐานที่ ${cp.no}',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: .8,
                          color: AppColors.goldLight.withValues(alpha: .9),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        cp.name,
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Colors.white),
                      ),
                      if (cp.detail.isNotEmpty)
                        Text(
                          cp.detail,
                          style: TextStyle(fontSize: 11.5, color: Colors.white.withValues(alpha: .55)),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (completed) ...[
              DarkCard(
                color: AppColors.green.withValues(alpha: .12),
                borderColor: AppColors.green.withValues(alpha: .45),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle_rounded, color: AppColors.green, size: 24),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'ผ่านฐานนี้แล้ว · รับ +${cp.points} PTS เรียบร้อย',
                        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
              if (quiz != null) ...[
                const SizedBox(height: 12),
                Text(
                  'คำถาม: ${quiz.question}',
                  style: TextStyle(fontSize: 12.5, height: 1.45, color: Colors.white.withValues(alpha: .78)),
                ),
                const SizedBox(height: 6),
                if (quiz.explain.isNotEmpty)
                  Text(
                    'เฉลย: ${quiz.explain}',
                    style: TextStyle(fontSize: 12, height: 1.45, color: AppColors.goldLight.withValues(alpha: .85)),
                  ),
              ],
              const SizedBox(height: 18),
              GoldButton(label: 'เยี่ยมมาก! ปิดหน้านี้', sublabel: 'CONTINUE', onPressed: () => Navigator.pop(ctx)),
            ] else ...[
              DarkCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.lock_clock_rounded, color: AppColors.orange, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'ต้องเผาผลาญอีก ${formatInt(remaining)} kcal เพื่อปลดล็อกฐานนี้',
                            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    GameProgressBar(value: progress, color: AppColors.orange),
                    const SizedBox(height: 8),
                    Text(
                      'เผาผลาญแล้ว ${formatInt(store.kcal)} / ${formatInt(cp.kcalRequired)} kcal · รับรางวัล ${cp.points} PTS เมื่อตอบคำถามถูก',
                      style: TextStyle(fontSize: 11.5, height: 1.4, color: Colors.white.withValues(alpha: .6)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              GoldButton(
                label: 'วิ่งเก็บแคลอรีต่อ',
                sublabel: 'KEEP RUNNING',
                icon: Icons.directions_run_rounded,
                onPressed: () => Navigator.pop(ctx),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

/// แบบทดสอบวิชาเอกประจำฐานกิจกรรม (Major Quiz Modal)
class QuizSheet extends StatefulWidget {
  final GameStore store;
  final Checkpoint checkpoint;

  const QuizSheet({super.key, required this.store, required this.checkpoint});

  @override
  State<QuizSheet> createState() => _QuizSheetState();
}

class _QuizSheetState extends State<QuizSheet> {
  int? _selected;
  bool _passed = false;
  bool _wrong = false;
  static const _totalSeconds = 12 * 60;
  int _seconds = _totalSeconds;
  bool _expired = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_seconds <= 1) {
        _timer?.cancel();
        setState(() {
          _seconds = 0;
          _expired = true;
        });
        return;
      }
      setState(() => _seconds -= 1);
    });
  }

  void _retry() {
    setState(() {
      _seconds = _totalSeconds;
      _expired = false;
      _wrong = false;
      _selected = null;
    });
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _submit() {
    final quiz = widget.checkpoint.quiz;
    if (quiz == null || _selected == null || _expired) return;
    if (_selected == quiz.answer) {
      widget.store.passQuiz(widget.checkpoint);
      _timer?.cancel();
      setState(() {
        _passed = true;
        _wrong = false;
      });
    } else {
      setState(() => _wrong = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cp = widget.checkpoint;
    final quiz = cp.quiz;
    final minutes = (_seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (_seconds % 60).toString().padLeft(2, '0');

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .9),
        child: _sheetShell(
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _grabber(),
                Row(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: .1),
                        border: Border.all(color: AppColors.gold.withValues(alpha: .6), width: 1.6),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Align(
                        alignment: const Alignment(0, .72),
                        child: VoxelAvatar(preset: professorPreset, size: 56, glasses: true, formal: true),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ฐานที่ ${cp.no}: ${cp.name}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: Colors.white, height: 1.25),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'คำถามวิชาเอก (MAJOR QUIZ)',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: .8,
                              color: AppColors.goldLight.withValues(alpha: .9),
                            ),
                          ),
                          const SizedBox(height: 4),
                          _timerPill(minutes, secs),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (_passed) _successView(cp) else ..._quizView(cp, quiz),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _timerPill(String minutes, String secs) {
    final low = !_passed && !_expired && _seconds <= 60;
    final color = _passed
        ? AppColors.green
        : (_expired || low)
        ? AppColors.red
        : Colors.white.withValues(alpha: .75);
    final label = _passed
        ? 'ตอบถูกแล้ว!'
        : _expired
        ? 'หมดเวลา'
        : 'เหลือเวลา $minutes:$secs นาที';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: .5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_passed ? Icons.check_circle_rounded : Icons.timer_outlined, size: 13, color: color),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: color)),
        ],
      ),
    );
  }

  List<Widget> _quizView(Checkpoint cp, QuizQuestion? quiz) {
    if (quiz == null) {
      return [
        Text(
          'ถึงฐานนี้แล้ว! แตะปุ่มด้านล่างเพื่อรับแต้ม ${cp.points} PTS',
          style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.4),
        ),
        const SizedBox(height: 16),
        GoldButton(
          label: 'รับแต้ม +${cp.points} PTS',
          sublabel: 'CLAIM REWARD',
          onPressed: () {
            widget.store.passQuiz(cp);
            setState(() => _passed = true);
          },
        ),
      ];
    }

    return [
      DarkCard(
        padding: const EdgeInsets.all(14),
        color: Colors.white.withValues(alpha: .07),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: AppColors.gold.withValues(alpha: .2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.question_mark_rounded, color: AppColors.gold, size: 17),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                quiz.question,
                style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: Colors.white, height: 1.45),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      for (var i = 0; i < quiz.choices.length; i++) ...[
        _choiceTile(i, quiz.choices[i]),
        const SizedBox(height: 9),
      ],
      if (_wrong)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              const Icon(Icons.error_outline_rounded, size: 16, color: AppColors.red),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'ยังไม่ถูกต้อง ลองเลือกคำตอบใหม่อีกครั้ง!',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.red.withValues(alpha: .95)),
                ),
              ),
            ],
          ),
        ),
      if (_expired)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: DarkCard(
            color: AppColors.red.withValues(alpha: .12),
            borderColor: AppColors.red.withValues(alpha: .5),
            child: Row(
              children: [
                const Icon(Icons.timer_off_rounded, color: AppColors.red, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'หมดเวลาแล้ว! กดลองใหม่เพื่อเริ่มจับเวลาและตอบอีกครั้ง',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Colors.white.withValues(alpha: .9)),
                  ),
                ),
              ],
            ),
          ),
        ),
      const SizedBox(height: 4),
      if (_expired)
        GoldButton(label: 'ลองใหม่', sublabel: 'TRY AGAIN', icon: Icons.refresh_rounded, onPressed: _retry)
      else
        GoldButton(
          label: 'ส่งคำตอบ',
          sublabel: 'SUBMIT ANSWER',
          onPressed: _selected == null ? null : _submit,
        ),
      const SizedBox(height: 10),
      Text(
        '+${cp.points} PTS & ปลดล็อกเส้นทางถัดไป!',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.goldLight.withValues(alpha: .9)),
      ),
    ];
  }

  Widget _choiceTile(int index, String text) {
    final selected = _selected == index;
    final letter = String.fromCharCode(65 + index);
    return GestureDetector(
      onTap: _expired
          ? null
          : () => setState(() {
              _selected = index;
              _wrong = false;
            }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? AppColors.gold.withValues(alpha: .16) : Colors.white.withValues(alpha: .055),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: _wrong && selected
                ? AppColors.red
                : selected
                ? AppColors.gold
                : Colors.white.withValues(alpha: .12),
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? AppColors.gold : Colors.white.withValues(alpha: .1),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Text(
                letter,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: selected ? AppColors.ink : Colors.white.withValues(alpha: .85),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                  color: Colors.white.withValues(alpha: selected ? 1 : .86),
                ),
              ),
            ),
            if (selected)
              const Icon(Icons.check_circle_rounded, color: AppColors.gold, size: 19),
          ],
        ),
      ),
    );
  }

  Widget _successView(Checkpoint cp) {
    final explain = cp.quiz?.explain ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DarkCard(
          color: AppColors.green.withValues(alpha: .14),
          borderColor: AppColors.green.withValues(alpha: .5),
          child: Column(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: const BoxDecoration(color: AppColors.green, shape: BoxShape.circle),
                child: const Icon(Icons.check_rounded, color: Colors.white, size: 34),
              ),
              const SizedBox(height: 10),
              Text(
                'ตอบถูก! รับ +${cp.points} PTS',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.white),
              ),
              const SizedBox(height: 4),
              Text(
                'ปลดล็อกฐานที่ ${cp.no} · ${cp.name} เรียบร้อย',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12.5, color: Colors.white.withValues(alpha: .72)),
              ),
            ],
          ),
        ),
        if (explain.isNotEmpty) ...[
          const SizedBox(height: 12),
          DarkCard(
            padding: const EdgeInsets.all(13),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.lightbulb_rounded, color: AppColors.goldLight, size: 19),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    explain,
                    style: TextStyle(fontSize: 12.5, height: 1.45, color: Colors.white.withValues(alpha: .8)),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        GoldButton(
          label: 'รับรางวัล',
          sublabel: 'CLAIM REWARD',
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }
}
