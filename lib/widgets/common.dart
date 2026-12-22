import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import 'brand.dart';

/// ตัวเลขคั่นหลักพัน เช่น 1240 → 1,240
String formatInt(int value) {
  final negative = value < 0;
  final digits = value.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return negative ? '-$buffer' : buffer.toString();
}

const _thaiMonths = [
  'ม.ค.', 'ก.พ.', 'มี.ค.', 'เม.ย.', 'พ.ค.', 'มิ.ย.',
  'ก.ค.', 'ส.ค.', 'ก.ย.', 'ต.ค.', 'พ.ย.', 'ธ.ค.',
];

/// วันที่แบบไทย เช่น 31 ธ.ค. 69
String formatThaiDate(DateTime date) {
  final year = ((date.year + 543) % 100).toString().padLeft(2, '0');
  return '${date.day} ${_thaiMonths[date.month - 1]} $year';
}

/// โครงหน้าจอในเกม: พื้นหลังกลางคืน + SafeArea + แถบหัว/เนื้อหา
class GameScaffold extends StatelessWidget {
  final Widget? header;
  final Widget child;
  final Widget? bottomBar;

  const GameScaffold({super.key, this.header, required this.child, this.bottomBar});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.night,
      body: NightBackdrop(
        child: SafeArea(
          bottom: bottomBar != null,
          child: Column(
            children: [
              ?header,
              Expanded(child: child),
              ?bottomBar,
            ],
          ),
        ),
      ),
    );
  }
}

/// แถบหัวเรื่องแบบเข้ม ใช้กับหน้าย่อยในเกม
class TopBar extends StatelessWidget {
  final VoidCallback? onBack;
  final String? titleText;
  final String? subtitle;
  final Widget? title;
  final List<Widget> actions;
  final bool center;

  const TopBar({
    super.key,
    this.onBack,
    this.titleText,
    this.subtitle,
    this.title,
    this.actions = const [],
    this.center = false,
  });

  @override
  Widget build(BuildContext context) {
    final titleWidget =
        title ??
        Column(
          crossAxisAlignment: center ? CrossAxisAlignment.center : CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              titleText ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800),
            ),
            if (subtitle != null && subtitle!.isNotEmpty)
              Text(
                subtitle!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.white.withValues(alpha: .6), fontSize: 11.5),
              ),
          ],
        );

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 12, 6),
      child: SizedBox(
        height: 54,
        child: Row(
          children: [
            if (onBack != null)
              IconButton(
                tooltip: 'ย้อนกลับ',
                onPressed: onBack,
                icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                color: Colors.white,
              )
            else
              const SizedBox(width: 8),
            Expanded(
              child: center
                  ? Center(child: titleWidget)
                  : Align(alignment: Alignment.centerLeft, child: titleWidget),
            ),
            ...actions,
          ],
        ),
      ),
    );
  }
}

class GameIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final String tooltip;
  final Color color;

  const GameIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.tooltip = '',
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: 21),
      color: color,
      style: IconButton.styleFrom(
        backgroundColor: Colors.white.withValues(alpha: .08),
        side: BorderSide(color: Colors.white.withValues(alpha: .12)),
      ),
    );
  }
}

/// ปุ่มหลักสีทอง ใช้เป็น CTA ของทุกหน้าจอ
class GoldButton extends StatelessWidget {
  final String label;
  final String? sublabel;
  final IconData? icon;
  final VoidCallback? onPressed;
  final double height;
  final double radius;
  final bool expand;
  final double fontSize;

  const GoldButton({
    super.key,
    required this.label,
    this.sublabel,
    this.icon,
    this.onPressed,
    this.height = 54,
    this.radius = 16,
    this.expand = true,
    this.fontSize = 17,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: fontSize + 5, color: AppColors.ink),
          const SizedBox(width: 10),
        ],
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: sublabel == null
                ? Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w800, color: AppColors.ink),
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w800, color: AppColors.ink, height: 1.2),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        sublabel!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: .6,
                          color: AppColors.ink.withValues(alpha: .62),
                          height: 1.1,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );

    return Opacity(
      opacity: enabled ? 1 : .45,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          boxShadow: [
            BoxShadow(
              color: AppColors.gold.withValues(alpha: enabled ? .35 : .1),
              blurRadius: 18,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.goldLight, AppColors.gold, AppColors.goldDeep],
                stops: [0, .55, 1],
              ),
              border: Border.all(color: const Color(0xFFFFF0C0), width: 1.4),
            ),
            child: InkWell(
              onTap: onPressed,
              borderRadius: BorderRadius.circular(radius),
              child: SizedBox(
                height: height,
                width: expand ? double.infinity : null,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: expand ? 16 : 26),
                  child: content,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class DarkCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;
  final double radius;
  final VoidCallback? onTap;
  final bool glow;

  const DarkCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.borderColor,
    this.radius = 18,
    this.onTap,
    this.glow = false,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: glow
            ? [
                BoxShadow(
                  color: AppColors.gold.withValues(alpha: .18),
                  blurRadius: 22,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Material(
        color: color ?? Colors.white.withValues(alpha: .065),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: BorderSide(color: borderColor ?? Colors.white.withValues(alpha: .10)),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class StatPill extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  final bool filled;

  const StatPill({
    super.key,
    required this.icon,
    required this.text,
    required this.color,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: filled ? color.withValues(alpha: .16) : Colors.white.withValues(alpha: .07),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: color.withValues(alpha: .35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 5),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                text,
                style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class GameProgressBar extends StatelessWidget {
  final double value;
  final Color color;
  final double height;
  final Color? track;

  const GameProgressBar({
    super.key,
    required this.value,
    this.color = AppColors.gold,
    this.height = 8,
    this.track,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.clamp(0.0, 1.0)),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      builder: (context, animated, _) => ClipRRect(
        borderRadius: BorderRadius.circular(height),
        child: Stack(
          children: [
            Container(
              height: height,
              color: track ?? Colors.white.withValues(alpha: .12),
            ),
            FractionallySizedBox(
              widthFactor: animated,
              child: Container(
                height: height,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color.withValues(alpha: .75), color],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;

  const SectionTitle({super.key, required this.title, this.subtitle, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 3),
                Text(
                  subtitle!,
                  style: TextStyle(color: Colors.white.withValues(alpha: .55), fontSize: 12),
                ),
              ],
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

class StatTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String value;
  final String label;

  const StatTile({
    super.key,
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: .09)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 7),
          FittedBox(
            child: Text(
              value,
              style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(color: Colors.white.withValues(alpha: .55), fontSize: 11),
          ),
        ],
      ),
    );
  }
}

/// กล่องข้อความยืนยันแบบธีมเกม
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'ยืนยัน',
  String cancelLabel = 'ยกเลิก',
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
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
            Text(
              title,
              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            Text(
              message,
              style: TextStyle(color: Colors.white.withValues(alpha: .75), fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: Text(
                      cancelLabel,
                      style: TextStyle(color: Colors.white.withValues(alpha: .65), fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GoldButton(
                    label: confirmLabel,
                    height: 44,
                    radius: 12,
                    fontSize: 15,
                    onPressed: () => Navigator.pop(ctx, true),
                  ),
                ),
              ],
            ),
            if (destructive) const SizedBox(height: 2),
          ],
        ),
      ),
    ),
  );
  return result ?? false;
}
