import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/app_config.dart';
import '../utils/app_colors.dart';

/// อวาตาร์สไตล์บล็อก (voxel) วาดด้วย CustomPainter
class VoxelAvatar extends StatefulWidget {
  final AvatarPreset preset;
  final double size;
  final bool animate;
  final bool running;
  final bool glasses;
  final bool formal;

  const VoxelAvatar({
    super.key,
    required this.preset,
    this.size = 120,
    this.animate = true,
    this.running = false,
    this.glasses = false,
    this.formal = false,
  });

  @override
  State<VoxelAvatar> createState() => _VoxelAvatarState();
}

class _VoxelAvatarState extends State<VoxelAvatar> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: widget.running ? 700 : 1700),
  );

  @override
  void initState() {
    super.initState();
    if (widget.animate) _controller.repeat();
  }

  @override
  void didUpdateWidget(VoxelAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.running != oldWidget.running) {
      _controller.duration = Duration(milliseconds: widget.running ? 700 : 1700);
    }
    if (widget.animate && !_controller.isAnimating) _controller.repeat();
    if (!widget.animate && _controller.isAnimating) _controller.stop();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget paint(double t) => CustomPaint(
          painter: _AvatarPainter(
            preset: widget.preset,
            running: widget.running,
            glasses: widget.glasses,
            formal: widget.formal,
            t: t,
          ),
        );

    if (!widget.animate) {
      return SizedBox(
        width: widget.size,
        height: widget.size * 1.3,
        child: paint(.25),
      );
    }
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => SizedBox(
        width: widget.size,
        height: widget.size * 1.3,
        child: paint(_controller.value),
      ),
    );
  }
}

/// อวาตาร์อาจารย์ผู้ดูแลฐานกิจกรรม
const professorPreset = AvatarPreset(
  id: 'professor',
  label: 'อาจารย์',
  skin: Color(0xFFE8B48C),
  hair: Color(0xFFB9BEC6),
  style: 'prof',
  shirt: Color(0xFF6B4F35),
  pants: Color(0xFF3B2E24),
  shoes: Color(0xFF2B2B2B),
  backpack: Color(0x00000000),
);

class _AvatarPainter extends CustomPainter {
  final AvatarPreset preset;
  final double t;
  final bool running;
  final bool glasses;
  final bool formal;

  const _AvatarPainter({
    required this.preset,
    required this.t,
    this.running = false,
    this.glasses = false,
    this.formal = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 100;
    final logicalHeight = size.height / scale;
    canvas.save();
    canvas.scale(scale);

    // เงาใต้เท้า
    canvas.drawOval(
      Rect.fromCenter(center: Offset(50, logicalHeight - 4), width: 58, height: 9),
      Paint()..color = const Color(0x33000000),
    );

    final bob = running
        ? math.sin(t * math.pi * 4) * 2.4
        : math.sin(t * math.pi * 2) * 1.0;
    canvas.translate(0, bob);

    final skinPaint = Paint()..color = preset.skin;
    final hairPaint = Paint()..color = preset.hair;
    final shirtPaint = Paint()..color = preset.shirt;
    final pantsPaint = Paint()..color = preset.pants;
    final shoesPaint = Paint()..color = preset.shoes;

    final swing = running ? math.sin(t * math.pi * 4) * 3.2 : 0.0;

    void drawLeg(double x, double dy) {
      canvas.save();
      canvas.translate(0, dy);
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, 96, 16, 27), const Radius.circular(5)),
        pantsPaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x - 3, 118, 22, 9), const Radius.circular(4)),
        shoesPaint,
      );
      canvas.restore();
    }

    drawLeg(29, -swing);
    drawLeg(55, swing);

    // กระเป๋าเป้ด้านหลัง
    if (preset.backpack.a > 0) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(68, 62, 16, 28), const Radius.circular(6)),
        Paint()..color = preset.backpack,
      );
    }

    void drawArm(double x, double dy) {
      canvas.save();
      canvas.translate(0, dy);
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, 62, 13, 31), const Radius.circular(6)),
        shirtPaint,
      );
      canvas.drawCircle(Offset(x + 6.5, 94), 5.2, skinPaint);
      canvas.restore();
    }

    drawArm(13, swing * .8);
    drawArm(74, -swing * .8);

    // ลำตัว
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(25, 57, 50, 47), const Radius.circular(12)),
      shirtPaint,
    );
    // เงาชายเสื้อ
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(27, 94, 46, 8), const Radius.circular(4)),
      Paint()..color = Colors.black.withValues(alpha: .10),
    );

    // คอเสื้อ
    final collar = Path()
      ..moveTo(43, 57)
      ..lineTo(57, 57)
      ..lineTo(50, 69)
      ..close();
    canvas.drawPath(collar, Paint()..color = Colors.white);
    if (formal) {
      canvas.drawRect(const Rect.fromLTWH(47.5, 64, 5, 18), Paint()..color = const Color(0xFF8C1C2B));
      canvas.drawPath(
        Path()
          ..moveTo(47, 63)
          ..lineTo(53, 63)
          ..lineTo(50, 58)
          ..close(),
        Paint()..color = const Color(0xFFA52436),
      );
    }

    // หู
    canvas.drawCircle(const Offset(31.5, 39), 3.6, skinPaint);
    canvas.drawCircle(const Offset(68.5, 39), 3.6, skinPaint);

    // หัว
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(32, 18, 36, 40), const Radius.circular(11)),
      skinPaint,
    );

    // ทรงผม
    switch (preset.style) {
      case 'buzz':
        canvas.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(31, 13, 38, 15), const Radius.circular(8)),
          hairPaint,
        );
      case 'bob':
        canvas.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(28, 9, 44, 25), const Radius.circular(12)),
          hairPaint,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(28, 24, 8, 23), const Radius.circular(4)),
          hairPaint,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(64, 24, 8, 23), const Radius.circular(4)),
          hairPaint,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(33, 15, 34, 9), const Radius.circular(5)),
          Paint()..color = preset.hair.withValues(alpha: .85),
        );
      case 'prof':
        canvas.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(29, 20, 8, 15), const Radius.circular(3)),
          hairPaint,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(63, 20, 8, 15), const Radius.circular(3)),
          hairPaint,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(33, 11, 34, 9), const Radius.circular(4)),
          hairPaint,
        );
      default:
        canvas.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(30, 11, 40, 21), const Radius.circular(10)),
          hairPaint,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(30, 25, 6, 13), const Radius.circular(3)),
          hairPaint,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(64, 25, 6, 13), const Radius.circular(3)),
          hairPaint,
        );
    }

    // ตา
    final eyePaint = Paint()..color = const Color(0xFF25201C);
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(39.5, 36, 6, 8), const Radius.circular(2.6)),
      eyePaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(54.5, 36, 6, 8), const Radius.circular(2.6)),
      eyePaint,
    );
    final glint = Paint()..color = Colors.white.withValues(alpha: .85);
    canvas.drawCircle(const Offset(41.6, 38), 1.3, glint);
    canvas.drawCircle(const Offset(56.6, 38), 1.3, glint);

    // คิ้ว
    final browPaint = Paint()
      ..color = preset.hair
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(39, 33.5), const Offset(45, 32.5), browPaint);
    canvas.drawLine(const Offset(55, 32.5), const Offset(61, 33.5), browPaint);

    // แก้ม
    final blush = Paint()..color = const Color(0xFFFF8A80).withValues(alpha: .35);
    canvas.drawOval(Rect.fromCenter(center: const Offset(36.5, 46), width: 7, height: 4), blush);
    canvas.drawOval(Rect.fromCenter(center: const Offset(63.5, 46), width: 7, height: 4), blush);

    // ปากยิ้ม
    canvas.drawArc(
      Rect.fromLTWH(44, 44, 12, 8),
      math.pi * .15,
      math.pi * .7,
      false,
      Paint()
        ..color = const Color(0xFF5B3A2E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.7
        ..strokeCap = StrokeCap.round,
    );

    if (glasses) {
      final frame = Paint()
        ..color = const Color(0xFF2C2C2C)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6;
      final lens = Paint()..color = Colors.white.withValues(alpha: .18);
      final leftLens = RRect.fromRectAndRadius(const Rect.fromLTWH(37, 33.5, 12, 10.5), const Radius.circular(3));
      final rightLens = RRect.fromRectAndRadius(const Rect.fromLTWH(51, 33.5, 12, 10.5), const Radius.circular(3));
      canvas.drawRRect(leftLens, lens);
      canvas.drawRRect(rightLens, lens);
      canvas.drawRRect(leftLens, frame);
      canvas.drawRRect(rightLens, frame);
      canvas.drawLine(const Offset(49, 38), const Offset(51, 38), frame);
      canvas.drawLine(const Offset(37, 37), const Offset(33, 36), frame);
      canvas.drawLine(const Offset(63, 37), const Offset(67, 36), frame);
      // หนวดอาจารย์
      if (preset.style == 'prof') {
        canvas.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(43, 47.5, 14, 3.6), const Radius.circular(2)),
          Paint()..color = preset.hair,
        );
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(_AvatarPainter oldDelegate) {
    return oldDelegate.t != t ||
        oldDelegate.running != running ||
        oldDelegate.glasses != glasses ||
        oldDelegate.formal != formal ||
        oldDelegate.preset != preset;
  }
}

/// อวาตาร์ในวงกลม ใช้ในลิสต์ผู้อันดับและโปรไฟล์
class AvatarBubble extends StatelessWidget {
  final AvatarPreset preset;
  final double size;
  final Color background;

  const AvatarBubble({
    super.key,
    required this.preset,
    this.size = 44,
    this.background = AppColors.softBlue,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      clipBehavior: Clip.antiAlias,
      child: Align(
        alignment: const Alignment(0, .55),
        child: VoxelAvatar(preset: preset, size: size * .78, animate: false),
      ),
    );
  }
}
