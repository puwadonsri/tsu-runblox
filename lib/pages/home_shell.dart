import 'package:flutter/material.dart';

import '../services/game_store.dart';
import '../utils/app_colors.dart';
import '../widgets/about_dialog.dart';
import '../widgets/avatar.dart';
import '../widgets/brand.dart';
import '../widgets/common.dart';
import 'leaderboard_screen.dart';
import 'map_screen.dart';
import 'profile_screen.dart';
import 'route_screen.dart';
import 'shop_screen.dart';
import 'tutorial_screen.dart';
import 'welcome_screen.dart';

/// โครงหน้าจอหลักหลังเข้าสู่ระบบ: แผนที่ · เส้นทาง · อันดับ · โปรไฟล์
class HomeShell extends StatefulWidget {
  final GameStore store;

  const HomeShell({super.key, required this.store});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _index = 0;

  GameStore get _store => widget.store;

  void _goTo(int index) {
    if (index == _index) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _index = index);
  }

  void _push(Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  void _openShop() {
    _scaffoldKey.currentState?.closeDrawer();
    _push(ShopScreen(store: _store));
  }

  void _openTutorial() {
    _scaffoldKey.currentState?.closeDrawer();
    _push(TutorialScreen(store: _store, replay: true));
  }

  void _openAbout() {
    _scaffoldKey.currentState?.closeDrawer();
    showAboutRunBlox(context, _store.config.app);
  }

  Future<void> _logout() async {
    _scaffoldKey.currentState?.closeDrawer();
    final ok = await showConfirmDialog(
      context,
      title: 'ออกจากระบบ?',
      message: 'ข้อมูลการวิ่ง แต้ม และคูปองจะถูกบันทึกไว้ในเครื่องนี้\nคุณสามารถเข้าสู่ระบบอีกครั้งเพื่อเล่นต่อได้',
      confirmLabel: 'ออกจากระบบ',
      destructive: true,
    );
    if (!ok || !mounted) return;
    _signOut();
  }

  void _signOut() {
    _store.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => WelcomeScreen(store: _store)),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _index != 0) _goTo(0);
      },
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: AppColors.night,
        drawer: _buildDrawer(context),
        drawerEnableOpenDragGesture: false,
        body: NightBackdrop(
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                Expanded(
                  child: IndexedStack(
                    index: _index,
                    children: [
                      MapScreen(
                        store: _store,
                        onOpenShop: _openShop,
                        onOpenMenu: () => _scaffoldKey.currentState?.openDrawer(),
                      ),
                      RouteScreen(store: _store),
                      LeaderboardScreen(store: _store),
                      ProfileScreen(
                        store: _store,
                        onOpenShop: _openShop,
                        onReplayTutorial: _openTutorial,
                        onSignedOut: _signOut,
                      ),
                    ],
                  ),
                ),
                _buildNavBar(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavBar() {
    final items = <({IconData icon, String label})>[
      (icon: Icons.map_rounded, label: 'แผนที่'),
      (icon: Icons.route_rounded, label: 'เส้นทาง'),
      (icon: Icons.emoji_events_rounded, label: 'อันดับ'),
      (icon: Icons.person_rounded, label: 'โปรไฟล์'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF081A35),
        border: Border(top: BorderSide(color: Colors.white.withValues(alpha: .07))),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: .35), blurRadius: 16, offset: const Offset(0, -4)),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: _NavButton(
                    icon: items[i].icon,
                    label: items[i].label,
                    selected: _index == i,
                    onTap: () => _goTo(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;

    return Drawer(
      backgroundColor: const Color(0xFF0B2144),
      width: 300,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            padding: EdgeInsets.fromLTRB(20, topInset + 24, 20, 20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF143C73), Color(0xFF0B2144)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const RunBloxLogo(width: 150, onDark: true),
                const SizedBox(height: 12),
                Row(
                  children: [
                    AvatarBubble(
                      preset: _store.avatar,
                      size: 42,
                      background: Colors.white.withValues(alpha: .1),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _store.name.isEmpty ? 'นักวิ่ง TSU' : _store.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _store.faculty.isEmpty ? 'TSU RunBlox' : _store.faculty,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: .55)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.monetization_on_rounded, size: 15, color: AppColors.gold),
                    const SizedBox(width: 4),
                    Text(
                      '${formatInt(_store.points)} PTS',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.goldLight),
                    ),
                    const SizedBox(width: 12),
                    const Icon(Icons.local_fire_department_rounded, size: 15, color: AppColors.orange),
                    const SizedBox(width: 4),
                    Text(
                      '${_store.streakDays} วัน',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white.withValues(alpha: .78)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          _drawerItem(Icons.storefront_rounded, 'ร้านค้าแลกรางวัล', 'Rewards Shop', _openShop),
          _drawerItem(Icons.help_outline_rounded, 'วิธีเล่น 3 ขั้นตอน', 'Tutorial', _openTutorial),
          _drawerItem(Icons.info_outline_rounded, 'เกี่ยวกับ TSU RunBlox', 'About', _openAbout),
          const _DrawerDivider(),
          _drawerItem(
            Icons.logout_rounded,
            'ออกจากระบบ',
            'Logout',
            _logout,
            color: const Color(0xFFFF9A8A),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Text(
              'TSU RunBlox v${_store.config.app.version}\n${_store.config.app.campus}',
              style: TextStyle(fontSize: 10.5, height: 1.5, color: Colors.white.withValues(alpha: .35)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title, String subtitle, VoidCallback onTap, {Color color = Colors.white}) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: color.withValues(alpha: color == Colors.white ? .08 : .16),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, size: 20, color: color == Colors.white ? AppColors.goldLight : color),
      ),
      title: Text(
        title,
        style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: color == Colors.white ? Colors.white : color),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(fontSize: 10.5, color: Colors.white.withValues(alpha: .45)),
      ),
      trailing: Icon(Icons.chevron_right_rounded, size: 20, color: Colors.white.withValues(alpha: .35)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 1),
    );
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.gold : Colors.white.withValues(alpha: .5);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: selected ? AppColors.gold.withValues(alpha: .18) : Colors.transparent,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: selected ? AppColors.gold.withValues(alpha: .45) : Colors.transparent,
              ),
            ),
            child: Icon(icon, size: 21, color: color),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              color: selected ? AppColors.goldLight : color,
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawerDivider extends StatelessWidget {
  const _DrawerDivider();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
      child: Divider(height: 1, color: Colors.white.withValues(alpha: .08)),
    );
  }
}
