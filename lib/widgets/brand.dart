import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../utils/app_colors.dart';

/// โลโก้ TSU RUNBLOX — ตัวอักษร 3 มิติ สีทองขอบน้ำเงิน
class RunBloxLogo extends StatelessWidget {
  final double width;
  final bool onDark;
  final bool showTsu;

  const RunBloxLogo({super.key, this.width = 280, this.onDark = false, this.showTsu = true});

  @override
  Widget build(BuildContext context) {
    final tsuFill = onDark ? Colors.white : AppColors.navy;
    final tsuOutline = onDark ? AppColors.night : Colors.white;
    return Semantics(
      label: 'TSU RunBlox',
      excludeSemantics: true,
      child: SizedBox(
        width: width,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showTsu)
              FittedBox(
                fit: BoxFit.scaleDown,
                child: _LayeredText(
                  text: 'TSU',
                  fontSize: width * .30,
                  fill: tsuFill,
                  outline: tsuOutline,
                  shadow: onDark ? const Color(0xFF04101F) : const Color(0x33003070),
                  goldFill: false,
                ),
              ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: _LayeredText(
                text: 'RUNBLOX',
                fontSize: width * .235,
                fill: Colors.white,
                outline: onDark ? const Color(0xFF08203F) : AppColors.navy,
                shadow: onDark ? const Color(0xFF04101F) : const Color(0x55003070),
                goldFill: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LayeredText extends StatelessWidget {
  final String text;
  final double fontSize;
  final Color fill;
  final Color outline;
  final Color shadow;
  final bool goldFill;

  const _LayeredText({
    required this.text,
    required this.fontSize,
    required this.fill,
    required this.outline,
    required this.shadow,
    required this.goldFill,
  });

  @override
  Widget build(BuildContext context) {
    final base = TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w900,
      letterSpacing: fontSize * .015,
      height: 1.02,
    );
    final fillText = Text(text, style: base.copyWith(color: fill));
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Transform.translate(
          offset: Offset(0, fontSize * .075),
          child: Text(text, style: base.copyWith(color: shadow)),
        ),
        Text(
          text,
          style: base.copyWith(
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = fontSize * .075
              ..strokeJoin = StrokeJoin.round
              ..color = outline,
          ),
        ),
        if (goldFill)
          ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (rect) => const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFFF5CC), Color(0xFFFBD05C), Color(0xFFF7B733), Color(0xFFD98E04)],
              stops: [0, .38, .72, 1],
            ).createShader(rect),
            child: fillText,
          )
        else
          fillText,
      ],
    );
  }
}

/// ไอคอน Roblox ขนาดเล็ก (สี่เหลี่ยมมนเอียงมีรูตรงกลาง)
class RobloxMark extends StatelessWidget {
  final double size;
  final Color color;

  const RobloxMark({super.key, this.size = 18, this.color = Colors.white});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _RobloxPainter(color),
    );
  }
}

class _RobloxPainter extends CustomPainter {
  final Color color;

  const _RobloxPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    canvas.save();
    canvas.translate(s / 2, s / 2);
    canvas.rotate(-.26);
    final outer = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: s * .78, height: s * .78),
      Radius.circular(s * .18),
    );
    final inner = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: s * .28, height: s * .28),
      Radius.circular(s * .04),
    );
    final path = Path()
      ..fillType = PathFillType.evenOdd
      ..addRRect(outer)
      ..addRRect(inner);
    canvas.drawPath(path, Paint()..color = color);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RobloxPainter oldDelegate) => oldDelegate.color != color;
}

/// พื้นหลังโทนกลางคืนพร้อมดาวและแสงเรืองรอง ใช้กับหน้าจอในเกม
class NightBackdrop extends StatelessWidget {
  final Widget child;

  const NightBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF061226), AppColors.navy, Color(0xFF0E2F60)],
        ),
      ),
      child: CustomPaint(painter: const _NightPainter(), child: child),
    );
  }
}

class _NightPainter extends CustomPainter {
  const _NightPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    final goldGlow = Paint()
      ..shader = RadialGradient(
        colors: [const Color(0x2EF7B733), const Color(0x00F7B733)],
      ).createShader(Rect.fromCircle(center: Offset(size.width * .85, size.height * .12), radius: size.width * .75));
    canvas.drawRect(rect, goldGlow);

    final blueGlow = Paint()
      ..shader = RadialGradient(
        colors: [const Color(0x2E2E86F5), const Color(0x002E86F5)],
      ).createShader(Rect.fromCircle(center: Offset(size.width * .05, size.height * .85), radius: size.width * .8));
    canvas.drawRect(rect, blueGlow);

    final random = math.Random(11);
    final star = Paint()..color = Colors.white;
    for (var i = 0; i < 46; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height * .75;
      final r = .6 + random.nextDouble() * 1.5;
      star.color = Colors.white.withValues(alpha: .12 + random.nextDouble() * .38);
      canvas.drawCircle(Offset(x, y), r, star);
    }
  }

  @override
  bool shouldRepaint(_NightPainter oldDelegate) => false;
}

/// พื้นหลังโทนกลางวัน (ฟ้า + เมฆ + แดด) ใช้กับหน้าจอเริ่มต้น
class DayBackdrop extends StatelessWidget {
  final Widget child;

  const DayBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2E8FE0), Color(0xFF6FBDF4), Color(0xFFE4F5FF)],
          stops: [0, .52, 1],
        ),
      ),
      child: CustomPaint(painter: const _DayPainter(), child: child),
    );
  }
}

class _DayPainter extends CustomPainter {
  const _DayPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final sunCenter = Offset(size.width * .82, size.height * .14);
    final sun = Paint()
      ..shader = RadialGradient(
        colors: [const Color(0x88FFF4C4), const Color(0x00FFF4C4)],
      ).createShader(Rect.fromCircle(center: sunCenter, radius: size.width * .45));
    canvas.drawRect(Offset.zero & size, sun);
    canvas.drawCircle(sunCenter, size.width * .055, Paint()..color = const Color(0x99FFF9E3));

    final cloud = Paint()..color = Colors.white.withValues(alpha: .55);
    void puff(double cx, double cy, double s) {
      canvas.drawCircle(Offset(cx, cy), 22 * s, cloud);
      canvas.drawCircle(Offset(cx + 20 * s, cy + 6 * s), 16 * s, cloud);
      canvas.drawCircle(Offset(cx - 20 * s, cy + 6 * s), 15 * s, cloud);
      canvas.drawCircle(Offset(cx + 6 * s, cy - 12 * s), 15 * s, cloud);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, cy + 12 * s), width: 76 * s, height: 22 * s),
        cloud,
      );
    }

    puff(size.width * .16, size.height * .16, 1.0);
    puff(size.width * .58, size.height * .07, .7);
    puff(size.width * .92, size.height * .30, .55);
    puff(size.width * .08, size.height * .42, .5);
  }

  @override
  bool shouldRepaint(_DayPainter oldDelegate) => false;
}
