import 'package:flutter/material.dart';

import '../models/app_config.dart';
import '../services/game_store.dart';
import '../utils/app_colors.dart';
import '../widgets/avatar.dart';
import '../widgets/common.dart';

/// หน้าอันดับและเหรียญตราความสำเร็จ (Leaderboard & Badges)
class LeaderboardScreen extends StatefulWidget {
  final GameStore store;

  const LeaderboardScreen({super.key, required this.store});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  int _tab = 0;

  GameStore get _store => widget.store;

  String _heading(LeaderboardGroup group) {
    switch (group.id) {
      case 'faculty':
        return !_store.isGuest && _store.faculty.isNotEmpty
            ? 'อันดับ${_store.faculty}'
            : 'อันดับคณะในมหาวิทยาลัย';
      case 'major':
        return !_store.isGuest && _store.major.isNotEmpty
            ? 'อันดับสาขา${_store.major}'
            : 'อันดับสาขาวิชา';
      case 'friends':
        return 'อันดับกลุ่มเพื่อน';
      default:
        return 'อันดับ${group.label}';
    }
  }

  List<LeaderboardEntry> _entriesFor(LeaderboardGroup group) {
    final store = _store;
    final user = LeaderboardEntry(
      name: store.name.isEmpty ? 'คุณ' : store.name,
      year: store.isGuest ? 'Guest' : (store.year.isEmpty ? 'นิสิต' : store.year),
      faculty: store.isGuest
          ? 'โหมดทดลอง'
          : store.major.isNotEmpty
          ? 'สาขา${store.major}'
          : store.faculty.isNotEmpty
          ? store.faculty
          : 'นักวิ่ง TSU',
      points: store.points,
      kcal: store.kcal,
      isUser: true,
    );
    final list = [...group.entries, user];
    list.sort((a, b) => b.points.compareTo(a.points));
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final groups = _store.config.leaderboard;
        final badges = _store.config.badges;
        final earned = badges.where((b) => _store.badgeIds.contains(b.id)).length;

        return ListView(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 16),
          children: [
            const SectionTitle(title: 'อันดับ & ความสำเร็จ', subtitle: 'LEADERBOARD & BADGES'),
            const SizedBox(height: 10),
            if (groups.isNotEmpty) ...[
              Row(
                children: [
                  for (var i = 0; i < groups.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(child: _tabButton(context, i, groups[i].label)),
                  ],
                ],
              ),
              const SizedBox(height: 14),
            ],
            if (groups.isEmpty)
              _emptyCard('ยังไม่มีข้อมูลอันดับ')
            else
              ..._groupSection(context, groups[_tab.clamp(0, groups.length - 1)]),
            const SizedBox(height: 18),
            SectionTitle(
              title: 'เหรียญและความสำเร็จ',
              subtitle: 'BADGES · ปลดล็อกแล้ว $earned/${badges.length}',
              trailing: Text(
                '+25 PTS / เหรียญ',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.goldLight.withValues(alpha: .8),
                ),
              ),
            ),
            const SizedBox(height: 10),
            if (badges.isEmpty)
              _emptyCard('ยังไม่มีเหรียญในระบบ')
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: badges.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisExtent: 132,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemBuilder: (context, i) => _badgeTile(badges[i], _store.badgeIds.contains(badges[i].id)),
              ),
          ],
        );
      },
    );
  }

  Widget _tabButton(BuildContext context, int index, String label) {
    final selected = _tab == index;
    return GestureDetector(
      onTap: () => setState(() => _tab = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: selected
              ? const LinearGradient(colors: [AppColors.goldLight, AppColors.gold])
              : null,
          color: selected ? null : Colors.white.withValues(alpha: .06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? Colors.white.withValues(alpha: .6) : Colors.white.withValues(alpha: .12),
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppColors.gold.withValues(alpha: .35),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: selected ? AppColors.ink : Colors.white.withValues(alpha: .72),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _groupSection(BuildContext context, LeaderboardGroup group) {
    final entries = _entriesFor(group);
    return [
      Row(
        children: [
          Expanded(
            child: Text(
              _heading(group),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.white, height: 1.25),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.gold.withValues(alpha: .14),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.gold.withValues(alpha: .35)),
            ),
            child: Text(
              'อันดับของคุณ #${entries.indexWhere((e) => e.isUser) + 1}',
              style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: AppColors.goldLight),
            ),
          ),
        ],
      ),
      const SizedBox(height: 10),
      for (var i = 0; i < entries.length; i++) _row(entries[i], i + 1),
    ];
  }

  Widget _row(LeaderboardEntry entry, int rank) {
    final medal = switch (rank) {
      1 => AppColors.gold,
      2 => AppColors.silver,
      3 => AppColors.bronze,
      _ => null,
    };
    final preset = entry.isUser
        ? _store.avatar
        : _store.config.avatarAt(entry.name.codeUnits.fold<int>(0, (a, b) => a + b));

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: entry.isUser ? AppColors.gold.withValues(alpha: .13) : Colors.white.withValues(alpha: .055),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: entry.isUser ? AppColors.gold.withValues(alpha: .65) : Colors.white.withValues(alpha: .08),
          width: entry.isUser ? 1.4 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: medal != null ? medal.withValues(alpha: .22) : Colors.white.withValues(alpha: .07),
            ),
            child: medal != null
                ? Icon(Icons.emoji_events_rounded, size: 17, color: medal)
                : Text(
                    '$rank',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: Colors.white.withValues(alpha: .7),
                    ),
                  ),
          ),
          const SizedBox(width: 8),
          AvatarBubble(
            preset: preset,
            size: 40,
            background: medal != null ? medal.withValues(alpha: .22) : AppColors.softBlue.withValues(alpha: .9),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        entry.isUser ? '${entry.name} (คุณ)' : entry.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: Colors.white),
                      ),
                    ),
                    if (entry.isUser) ...[
                      const SizedBox(width: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                        decoration: BoxDecoration(
                          color: AppColors.gold,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'YOU',
                          style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w900, color: AppColors.ink, letterSpacing: .5),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  [entry.year, entry.faculty].where((s) => s.isNotEmpty).join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 10.5, color: Colors.white.withValues(alpha: .5)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${formatInt(entry.points)} PTS',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: entry.isUser ? AppColors.goldLight : AppColors.gold,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                '${formatInt(entry.kcal)} kcal',
                style: TextStyle(fontSize: 10.5, color: Colors.white.withValues(alpha: .5)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _badgeTile(BadgeDef badge, bool unlocked) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
      decoration: BoxDecoration(
        gradient: unlocked
            ? LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.goldLight.withValues(alpha: .26),
                  AppColors.gold.withValues(alpha: .10),
                ],
              )
            : null,
        color: unlocked ? null : Colors.white.withValues(alpha: .045),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: unlocked ? AppColors.gold.withValues(alpha: .65) : Colors.white.withValues(alpha: .08),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: unlocked
                  ? const LinearGradient(colors: [AppColors.goldLight, AppColors.gold])
                  : null,
              color: unlocked ? null : Colors.white.withValues(alpha: .07),
              boxShadow: unlocked
                  ? [
                      BoxShadow(
                        color: AppColors.gold.withValues(alpha: .4),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            child: Icon(
              _badgeIcon(badge.icon),
              size: 24,
              color: unlocked ? AppColors.ink : Colors.white.withValues(alpha: .3),
            ),
          ),
          const SizedBox(height: 7),
          Text(
            badge.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: unlocked ? Colors.white : Colors.white.withValues(alpha: .55),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            unlocked ? badge.detail : 'ยังไม่ปลดล็อก',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 9.5,
              height: 1.25,
              color: unlocked ? AppColors.goldLight.withValues(alpha: .9) : Colors.white.withValues(alpha: .35),
            ),
          ),
        ],
      ),
    );
  }

  IconData _badgeIcon(String icon) => switch (icon) {
    'run' => Icons.directions_run_rounded,
    'flame' => Icons.local_fire_department_rounded,
    'compass' => Icons.explore_rounded,
    'map' => Icons.map_rounded,
    'fire' => Icons.whatshot_rounded,
    'quiz' => Icons.psychology_rounded,
    _ => Icons.military_tech_rounded,
  };

  Widget _emptyCard(String text) {
    return DarkCard(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: Text(text, style: TextStyle(color: Colors.white.withValues(alpha: .55), fontSize: 12.5)),
      ),
    );
  }
}
