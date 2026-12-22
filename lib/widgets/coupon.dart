import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../services/game_store.dart';
import '../utils/app_colors.dart';
import 'common.dart';

/// คูปองรางวัลพร้อม QR สำหรับให้ร้านค้าสแกน
class CouponTicket extends StatelessWidget {
  final Coupon coupon;

  const CouponTicket({super.key, required this.coupon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: .25), blurRadius: 30, offset: const Offset(0, 12)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.confirmation_number_rounded, color: AppColors.goldDeep, size: 20),
              const SizedBox(width: 8),
              const Flexible(
                child: Text(
                  'คูปองของฉัน',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.ink),
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  '(MY COUPON)',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.muted.withValues(alpha: .8)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            coupon.title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.ink),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.line, width: 1.4),
            ),
            child: QrView(data: coupon.code, size: 148),
          ),
          const SizedBox(height: 12),
          Text(
            coupon.code,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              letterSpacing: 2.2,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: 210,
            height: 34,
            child: CustomPaint(painter: _BarcodePainter(coupon.code)),
          ),
          const SizedBox(height: 10),
          Text(
            'แสดงคูปองนี้ที่ร้านค้า · ใช้ได้ถึง ${formatThaiDate(coupon.expiresAt)}',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11.5, color: AppColors.muted, height: 1.4),
          ),
          const SizedBox(height: 2),
          Text(
            'ใช้ ${formatInt(coupon.cost)} PTS ในการแลก',
            style: const TextStyle(fontSize: 11, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

/// QR แบบจำลอง (สร้างลายจากรหัสคูปองแบบคงที่) เพื่อสาธิตหน้าจอ
class QrView extends StatelessWidget {
  final String data;
  final double size;

  const QrView({super.key, required this.data, this.size = 148});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.square(size), painter: _QrPainter(data));
  }
}

class _QrPainter extends CustomPainter {
  final String data;

  const _QrPainter(this.data);

  @override
  void paint(Canvas canvas, Size size) {
    const modules = 25;
    final cell = size.width / modules;
    final random = math.Random(_stableHash(data));
    final black = Paint()..color = const Color(0xFF101820);
    final white = Paint()..color = Colors.white;

    canvas.drawRect(Offset.zero & size, white);

    bool inFinder(int x, int y) {
      final topLeft = x < 8 && y < 8;
      final topRight = x >= modules - 8 && y < 8;
      final bottomLeft = x < 8 && y >= modules - 8;
      return topLeft || topRight || bottomLeft;
    }

    void drawModule(int x, int y) {
      canvas.drawRect(
        Rect.fromLTWH(x * cell + cell * .08, y * cell + cell * .08, cell * .84, cell * .84),
        black,
      );
    }

    for (var y = 0; y < modules; y++) {
      for (var x = 0; x < modules; x++) {
        if (inFinder(x, y)) continue;
        // แถบ timing ให้ดูสมจริง
        if (x == 6 || y == 6) {
          if ((x + y).isEven) drawModule(x, y);
          continue;
        }
        if (random.nextDouble() < .44) drawModule(x, y);
      }
    }

    void finder(int x, int y) {
      canvas.drawRect(Rect.fromLTWH(x * cell, y * cell, cell * 7, cell * 7), black);
      canvas.drawRect(Rect.fromLTWH((x + 1) * cell, (y + 1) * cell, cell * 5, cell * 5), white);
      canvas.drawRect(Rect.fromLTWH((x + 2) * cell, (y + 2) * cell, cell * 3, cell * 3), black);
    }

    finder(0, 0);
    finder(modules - 7, 0);
    finder(0, modules - 7);
  }

  @override
  bool shouldRepaint(_QrPainter oldDelegate) => oldDelegate.data != data;
}

int _stableHash(String text) {
  var hash = 17;
  for (final unit in text.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  return hash;
}

class _BarcodePainter extends CustomPainter {
  final String data;

  const _BarcodePainter(this.data);

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(_stableHash(data) + 3);
    final paint = Paint()..color = const Color(0xFF101820);
    var x = 0.0;
    while (x < size.width - 2) {
      final width = 1.0 + random.nextInt(3);
      final gap = 1.0 + random.nextInt(2);
      canvas.drawRect(Rect.fromLTWH(x, 0, width, size.height), paint);
      x += width + gap;
    }
  }

  @override
  bool shouldRepaint(_BarcodePainter oldDelegate) => oldDelegate.data != data;
}
