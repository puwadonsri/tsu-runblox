import 'package:flutter/material.dart';

import '../models/app_config.dart';
import '../utils/app_colors.dart';
import 'common.dart';

/// หน้าต่างเกี่ยวกับแอป TSU RunBlox
Future<void> showAboutRunBlox(BuildContext context, AppSettings app) async {
  await showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 30),
      child: Container(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF17396D), Color(0xFF0C2347)],
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.cardLine),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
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
                  child: const Icon(Icons.directions_run_rounded, color: AppColors.gold, size: 24),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        app.name,
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800),
                      ),
                      Text(
                        'เวอร์ชัน ${app.version}',
                        style: TextStyle(color: Colors.white.withValues(alpha: .55), fontSize: 11.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              '${app.tagline}\n${app.campus}',
              style: TextStyle(color: Colors.white.withValues(alpha: .8), fontSize: 13.5, height: 1.5),
            ),
            const SizedBox(height: 10),
            Text(
              'เกมวิ่งสะสมแต้มเพื่อสุขภาพสำหรับนิสิตมหาวิทยาลัยทักษิณ '
              'เก็บก้าวในรั้ววิทยาเขต ผ่านฐานกิจกรรม ตอบคำถามวิชาเอก และแลกของรางวัลจากคณะและร้านค้าในมหาวิทยาลัย\n\n'
              'ข้อมูลการวิ่งถูกเก็บไว้ในเครื่องนี้ · ตัวนับก้าวเป็นโหมดจำลองสำหรับสาธิต',
              style: TextStyle(color: Colors.white.withValues(alpha: .55), fontSize: 12, height: 1.5),
            ),
            const SizedBox(height: 16),
            GoldButton(label: 'ปิด', height: 44, radius: 12, fontSize: 15, onPressed: () => Navigator.pop(ctx)),
          ],
        ),
      ),
    ),
  );
}
