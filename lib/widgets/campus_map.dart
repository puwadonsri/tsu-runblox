import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/app_config.dart';
import '../utils/app_colors.dart';
import 'avatar.dart';

/// แผนที่วิทยาเขตแบบภาพประกอบ พร้อมหมุดฐานกิจกรรมและตำแหน่งนักวิ่ง
class CampusMapView extends StatefulWidget {
  final List<Checkpoint> checkpoints;
  final Set<String> completedIds;
  final int kcal;
  final bool running;
  final AvatarPreset avatar;
  final void Function(Checkpoint checkpoint) onTapCheckpoint;

  const CampusMapView({
    super.key,
    required this.checkpoints,
    required this.completedIds,
    required this.kcal,
    required this.running,
    required this.avatar,
    required this.onTapCheckpoint,
  });

  @override
  State<CampusMapView> createState() => _CampusMapViewState();
}

class _CampusMapViewState extends State<CampusMapView> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1700),
  )..repeat();

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  Offset _playerPosition(Size size) {
    final cps = widget.checkpoints;
    if (cps.isEmpty) return Offset(size.width / 2, size.height / 2);
    var point = Offset(cps.first.x, cps.first.y);
    if (widget.kcal >= cps.last.kcalRequired) {
      point = Offset(cps.last.x, cps.last.y);
    } else {
      for (var i = 0; i < cps.length - 1; i++) {
        final a = cps[i];
        final b = cps[i + 1];
        if (widget.kcal >= a.kcalRequired && widget.kcal < b.kcalRequired) {
          final span = b.kcalRequired - a.kcalRequired;
          final t = span <= 0 ? 1.0 : ((widget.kcal - a.kcalRequired) / span).clamp(0.0, 1.0);
          point = Offset.lerp(Offset(a.x, a.y), Offset(b.x, b.y), t)!;
          break;
        }
      }
    }
    return Offset(point.dx * size.width, point.dy * size.height);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        final player = _playerPosition(size);
        Checkpoint? current;
        for (final cp in widget.checkpoints) {
          if (!widget.completedIds.contains(cp.id)) {
            current = cp;
            break;
          }
        }

        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: CustomPaint(painter: _CampusPainter(widget.checkpoints)),
            ),
            for (final cp in widget.checkpoints)
              Positioned(
                left: cp.x * size.width - 42,
                top: cp.y * size.height - 26,
                width: 84,
                child: _CheckpointMarker(
                  checkpoint: cp,
                  completed: widget.completedIds.contains(cp.id),
                  unlocked: widget.kcal >= cp.kcalRequired,
                  current: current?.id == cp.id,
                  pulse: _pulse,
                  onTap: () => widget.onTapCheckpoint(cp),
                ),
              ),
            Positioned(
              left: player.dx - 26,
              top: player.dy - 40,
              child: _PlayerMarker(
                avatar: widget.avatar,
                running: widget.running,
                locked: current == null,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CheckpointMarker extends StatelessWidget {
  final Checkpoint checkpoint;
  final bool completed;
  final bool unlocked;
  final bool current;
  final Animation<double> pulse;
  final VoidCallback onTap;

  const _CheckpointMarker({
    required this.checkpoint,
    required this.completed,
    required this.unlocked,
    required this.current,
    required this.pulse,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final pin = Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: completed
            ? const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.goldLight, AppColors.gold, AppColors.goldDeep],
              )
            : unlocked
            ? const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFFA45C), AppColors.orange],
              )
            : const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF2C4C7C), Color(0xFF17335D)],
              ),
        border: Border.all(
          color: completed || unlocked ? Colors.white : Colors.white.withValues(alpha: .28),
          width: 2.4,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .25),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(
        completed
            ? Icons.check_rounded
            : unlocked
            ? Icons.flag_rounded
            : Icons.lock_rounded,
        color: completed || unlocked ? Colors.white : Colors.white.withValues(alpha: .5),
        size: 23,
      ),
    );

    final label = Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: completed || unlocked ? Colors.white : const Color(0xCC0B2144),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: completed || unlocked ? Colors.white : Colors.white.withValues(alpha: .18),
        ),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: .18), blurRadius: 5, offset: const Offset(0, 2)),
        ],
      ),
      child: Text(
        'ฐานที่ ${checkpoint.no}',
        maxLines: 1,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          color: completed || unlocked ? AppColors.ink : Colors.white.withValues(alpha: .72),
        ),
      ),
    );

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 46,
            height: 46,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                if (current && unlocked)
                  AnimatedBuilder(
                    animation: pulse,
                    builder: (context, child) => Transform.scale(
                      scale: 1 + pulse.value * .55,
                      child: Opacity(
                        opacity: (1 - pulse.value) * .55,
                        child: Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.orange.withValues(alpha: .55),
                          ),
                        ),
                      ),
                    ),
                  ),
                pin,
              ],
            ),
          ),
          label,
        ],
      ),
    );
  }
}

class _PlayerMarker extends StatelessWidget {
  final AvatarPreset avatar;
  final bool running;
  final bool locked;

  const _PlayerMarker({required this.avatar, required this.running, required this.locked});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            border: Border.all(color: locked ? AppColors.green : AppColors.gold, width: 3),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: .3), blurRadius: 10, offset: const Offset(0, 4)),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Align(
            alignment: const Alignment(0, .62),
            child: VoxelAvatar(preset: avatar, size: 42, running: running),
          ),
        ),
        Transform.translate(
          offset: const Offset(0, -2),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
            decoration: BoxDecoration(
              color: AppColors.green,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white, width: 1.4),
            ),
            child: const Text(
              'GPS',
              style: TextStyle(fontSize: 7.5, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: .5),
            ),
          ),
        ),
      ],
    );
  }
}

class _CampusPainter extends CustomPainter {
  final List<Checkpoint> checkpoints;

  const _CampusPainter(this.checkpoints);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final unit = math.min(size.width, size.height);

    // พื้นสนามหญ้า
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFD6EFC0), Color(0xFFB4DF9C), Color(0xFF9DD189)],
        ).createShader(rect),
    );

    // หย่อมหญ้าสีอ่อน
    final patch = Paint()..color = const Color(0x33F3FFE2);
    canvas.drawOval(Rect.fromCenter(center: Offset(size.width * .18, size.height * .18), width: size.width * .34, height: size.height * .2), patch);
    canvas.drawOval(Rect.fromCenter(center: Offset(size.width * .84, size.height * .72), width: size.width * .3, height: size.height * .18), patch);

    // สระน้ำ
    final pondCenter = Offset(size.width * .52, size.height * .48);
    final pondRect = Rect.fromCenter(center: pondCenter, width: size.width * .2, height: size.height * .13);
    canvas.drawOval(pondRect.inflate(unit * .012), Paint()..color = const Color(0xFFD9F1FA));
    canvas.drawOval(pondRect, Paint()..color = const Color(0xFF7FC9EC));
    canvas.drawOval(
      Rect.fromCenter(center: pondCenter.translate(-unit * .02, -unit * .012), width: size.width * .12, height: size.height * .06),
      Paint()..color = const Color(0xFFA6DDF6).withValues(alpha: .8),
    );

    // เส้นทางวิ่งวนรอบฐานกิจกรรม
    final points = [
      for (final cp in checkpoints) Offset(cp.x * size.width, cp.y * size.height),
    ];
    if (points.length >= 2) {
      final path = _loopPath(points);
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = unit * .075
          ..strokeJoin = StrokeJoin.round
          ..color = const Color(0xFFE3D2A6),
      );
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = unit * .06
          ..strokeJoin = StrokeJoin.round
          ..color = const Color(0xFFF7EDD2),
      );
      _dashedPath(
        canvas,
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = Colors.white.withValues(alpha: .8),
      );
    }

    // อาคารประกอบฉาก
    final extras = [
      (0.47, 0.28, 0, const Color(0xFF6E9BD8)),
      (0.42, 0.84, 1, const Color(0xFFE9A23B)),
      (0.72, 0.82, 0, const Color(0xFFE2703A)),
      (0.13, 0.79, 1, const Color(0xFF5A7FC0)),
      (0.90, 0.14, 0, const Color(0xFF4F86D8)),
      (0.68, 0.56, 1, const Color(0xFFE86A4A)),
    ];
    for (final (x, y, style, roof) in extras) {
      _building(canvas, Offset(size.width * x, size.height * y), unit, roof, style);
    }

    // อาคารประจำฐานกิจกรรม
    const roofs = [
      Color(0xFFE86A4A),
      Color(0xFFE9A23B),
      Color(0xFF4F86D8),
      Color(0xFFE2703A),
      Color(0xFF5A7FC0),
    ];
    for (var i = 0; i < checkpoints.length; i++) {
      final cp = checkpoints[i];
      final center = Offset(cp.x * size.width, cp.y * size.height - unit * .115);
      _building(canvas, center, unit, roofs[i % roofs.length], i % 5);
    }

    // ต้นไม้
    final random = math.Random(7);
    for (var i = 0; i < 26; i++) {
      final x = random.nextDouble();
      final y = random.nextDouble();
      if ((Offset(x, y) - const Offset(.52, .48)).distance < .13) continue;
      var tooClose = false;
      for (final cp in checkpoints) {
        if ((Offset(x, y) - Offset(cp.x, cp.y)).distance < .09) tooClose = true;
      }
      if (tooClose) continue;
      _tree(canvas, Offset(x * size.width, y * size.height), unit * (.55 + random.nextDouble() * .5));
    }

    // ดอกไม้เล็ก ๆ
    final flower = Paint()..color = Colors.white.withValues(alpha: .7);
    final random2 = math.Random(21);
    for (var i = 0; i < 18; i++) {
      canvas.drawCircle(
        Offset(random2.nextDouble() * size.width, random2.nextDouble() * size.height),
        1.6,
        flower,
      );
    }
  }

  Path _loopPath(List<Offset> pts) {
    final n = pts.length;
    final path = Path();
    final start = Offset((pts[n - 1].dx + pts[0].dx) / 2, (pts[n - 1].dy + pts[0].dy) / 2);
    path.moveTo(start.dx, start.dy);
    for (var i = 0; i < n; i++) {
      final p = pts[i];
      final next = pts[(i + 1) % n];
      final mid = Offset((p.dx + next.dx) / 2, (p.dy + next.dy) / 2);
      path.quadraticBezierTo(p.dx, p.dy, mid.dx, mid.dy);
    }
    path.close();
    return path;
  }

  void _dashedPath(Canvas canvas, Path path, Paint paint) {
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + 6), paint);
        distance += 15;
      }
    }
  }

  void _tree(Canvas canvas, Offset center, double scale) {
    canvas.drawOval(
      Rect.fromCenter(center: center.translate(2, 8), width: 26 * scale, height: 9 * scale),
      Paint()..color = Colors.black.withValues(alpha: .10),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: center.translate(0, 6), width: 5 * scale, height: 16 * scale),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFF8A5A3B),
    );
    canvas.drawCircle(center.translate(-5 * scale, -2 * scale), 11 * scale, Paint()..color = const Color(0xFF5CAE63));
    canvas.drawCircle(center.translate(6 * scale, 0), 9 * scale, Paint()..color = const Color(0xFF47984F));
    canvas.drawCircle(center.translate(0, -8 * scale), 9 * scale, Paint()..color = const Color(0xFF69BA6F));
  }

  void _building(Canvas canvas, Offset center, double unit, Color roof, int style) {
    final w = unit * .13;
    final h = unit * .085;
    final body = Rect.fromCenter(center: center.translate(0, h * .18), width: w, height: h);

    canvas.drawOval(
      Rect.fromCenter(center: center.translate(3, h * .72), width: w * 1.05, height: h * .34),
      Paint()..color = Colors.black.withValues(alpha: .10),
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(body, Radius.circular(unit * .012)),
      Paint()..color = const Color(0xFFFFF7E6),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(body.left, body.bottom - h * .22, w, h * .22),
        Radius.circular(unit * .01),
      ),
      Paint()..color = const Color(0xFFF2E6CE),
    );

    switch (style) {
      case 1:
        // หลังคาแบนพร้อมป้าย
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(body.left - w * .05, body.top - h * .18, w * 1.1, h * .22),
            Radius.circular(unit * .008),
          ),
          Paint()..color = roof,
        );
        canvas.drawRect(
          Rect.fromLTWH(body.center.dx - w * .14, body.top - h * .34, w * .28, h * .18),
          Paint()..color = roof.withValues(alpha: .75),
        );
      case 2:
        // โดม
        canvas.drawArc(
          Rect.fromLTWH(body.left + w * .12, body.top - h * .62, w * .76, h * .8),
          math.pi,
          math.pi,
          true,
          Paint()..color = roof,
        );
        canvas.drawRect(
          Rect.fromLTWH(body.left + w * .2, body.top - h * .14, w * .6, h * .1),
          Paint()..color = roof.withValues(alpha: .8),
        );
      case 3:
        // กันสาดลายทาง
        final awning = Rect.fromLTWH(body.left + w * .06, body.top - h * .1, w * .88, h * .2);
        canvas.drawRect(awning, Paint()..color = roof);
        final stripe = Paint()..color = Colors.white.withValues(alpha: .75);
        for (var i = 0; i < 5; i++) {
          canvas.drawRect(
            Rect.fromLTWH(awning.left + awning.width * (i * 2 + 1) / 10, awning.top, awning.width / 10, awning.height),
            stripe,
          );
        }
      case 4:
        // หน้าจั่วเสา
        final roofPath = Path()
          ..moveTo(body.left - w * .07, body.top)
          ..lineTo(body.center.dx, body.top - h * .46)
          ..lineTo(body.right + w * .07, body.top)
          ..close();
        canvas.drawPath(roofPath, Paint()..color = roof);
        final column = Paint()..color = Colors.white.withValues(alpha: .9);
        for (var i = 0; i < 4; i++) {
          final x = body.left + w * .18 + (w * .64 / 3) * i;
          canvas.drawRect(Rect.fromLTWH(x, body.top, w * .05, h * .6), column);
        }
      default:
        // หลังคาจั่ว
        final roofPath = Path()
          ..moveTo(body.left - w * .08, body.top + h * .06)
          ..lineTo(body.center.dx, body.top - h * .5)
          ..lineTo(body.right + w * .08, body.top + h * .06)
          ..close();
        canvas.drawPath(roofPath, Paint()..color = roof);
        canvas.drawPath(
          roofPath,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2
            ..color = Colors.black.withValues(alpha: .08),
        );
    }

    // หน้าต่างและประตู
    final window = Paint()..color = const Color(0xFFBFE1F5);
    for (var row = 0; row < 2; row++) {
      for (var col = 0; col < 3; col++) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              body.left + w * (.14 + col * .28),
              body.top + h * (.3 + row * .3),
              w * .16,
              h * .18,
            ),
            const Radius.circular(1.5),
          ),
          window,
        );
      }
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(body.center.dx - w * .09, body.bottom - h * .32, w * .18, h * .32),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFF9A7B5A),
    );
  }

  @override
  bool shouldRepaint(_CampusPainter oldDelegate) => oldDelegate.checkpoints != checkpoints;
}
