import 'package:flutter/material.dart';

import '../models/app_config.dart';
import '../services/game_store.dart';
import '../utils/app_colors.dart';
import '../widgets/common.dart';
import '../widgets/coupon.dart';

/// หน้าร้านค้าแลกรางวัล (Rewards Shop)
class ShopScreen extends StatelessWidget {
  final GameStore store;

  const ShopScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final items = store.config.shop;
        final coupons = store.coupons;

        return GameScaffold(
          header: TopBar(
            onBack: () => Navigator.of(context).maybePop(),
            titleText: 'ร้านค้าแลกรางวัล',
            subtitle: 'REWARDS SHOP',
            actions: [
              _CouponButton(count: coupons.length, onTap: () => _openCouponList(context)),
              const SizedBox(width: 4),
            ],
          ),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 22),
            children: [
              _balanceCard(context, coupons.length),
              const SizedBox(height: 16),
              const SectionTitle(
                title: 'ของรางวัลในมหาวิทยาลัย',
                subtitle: 'แลกด้วยแต้มที่สะสมได้ · รับคูปอง QR ทันที',
              ),
              const SizedBox(height: 10),
              if (items.isEmpty)
                _emptyCard('ยังไม่มีของรางวัลในร้านค้า')
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    final columns = width >= 760 ? 4 : width >= 540 ? 3 : 2;
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: items.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        mainAxisExtent: 216,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemBuilder: (context, i) => _itemCard(context, items[i]),
                    );
                  },
                ),
              const SizedBox(height: 14),
              _tipCard(),
            ],
          ),
        );
      },
    );
  }

  Widget _balanceCard(BuildContext context, int couponCount) {
    return DarkCard(
      glow: true,
      borderColor: AppColors.gold.withValues(alpha: .55),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.gold.withValues(alpha: .18),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(Icons.monetization_on_rounded, color: AppColors.gold, size: 27),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'แต้มคงเหลือ',
                  style: TextStyle(fontSize: 11.5, color: Colors.white.withValues(alpha: .6)),
                ),
                const SizedBox(height: 1),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${formatInt(store.points)} PTS',
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.goldLight),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: () => _openCouponList(context),
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.gold.withValues(alpha: .14),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.gold.withValues(alpha: .45)),
              ),
              child: Column(
                children: [
                  const Icon(Icons.confirmation_number_rounded, color: AppColors.goldLight, size: 20),
                  const SizedBox(height: 3),
                  Text(
                    'คูปอง $couponCount ใบ',
                    style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: AppColors.goldLight),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _itemCard(BuildContext context, ShopItem item) {
    final affordable = store.points >= item.cost;
    final missing = item.cost - store.points;

    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .06),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: .1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 62,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: item.color.withValues(alpha: .18),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: item.color.withValues(alpha: .28)),
            ),
            child: Text(item.emoji, style: const TextStyle(fontSize: 32)),
          ),
          const SizedBox(height: 9),
          Text(
            item.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.white),
          ),
          const SizedBox(height: 3),
          Expanded(
            child: Text(
              item.detail,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 10.5, height: 1.3, color: Colors.white.withValues(alpha: .55)),
            ),
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              const Icon(Icons.monetization_on_rounded, size: 14, color: AppColors.gold),
              const SizedBox(width: 3),
              Flexible(
                child: Text(
                  '${formatInt(item.cost)} PTS',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: AppColors.goldLight),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          GoldButton(
            label: affordable ? 'แลกเลย' : 'แต้มไม่พอ',
            height: 34,
            radius: 11,
            fontSize: 12.5,
            onPressed: affordable ? () => _buy(context, item) : null,
          ),
          if (!affordable) ...[
            const SizedBox(height: 4),
            Text(
              'ขาดอีก ${formatInt(missing)} PTS',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: Colors.white.withValues(alpha: .45)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _tipCard() {
    return DarkCard(
      padding: const EdgeInsets.all(13),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.sky.withValues(alpha: .18),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.qr_code_2_rounded, color: AppColors.sky, size: 21),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'หลังแลกสำเร็จ ระบบจะออกคูปองพร้อม QR ให้ทันที นำไปแสดงที่ร้านค้าหรือหน่วยงานในมหาวิทยาลัยภายใน 30 วัน',
              style: TextStyle(fontSize: 11.5, height: 1.45, color: Colors.white.withValues(alpha: .62)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyCard(String text) {
    return DarkCard(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: Text(text, style: TextStyle(color: Colors.white.withValues(alpha: .55), fontSize: 12.5)),
      ),
    );
  }

  Future<void> _buy(BuildContext context, ShopItem item) async {
    final ok = await showConfirmDialog(
      context,
      title: 'แลก "${item.name}"?',
      message:
          'ใช้ ${formatInt(item.cost)} PTS จากแต้มคงเหลือ ${formatInt(store.points)} PTS\n'
          'รับคูปอง 1 ใบ · ใช้ได้ภายใน 30 วัน\n'
          'แต้มคงเหลือหลังแลก: ${formatInt(store.points - item.cost)} PTS',
      confirmLabel: 'ยืนยันการแลก',
    );
    if (!ok || !context.mounted) return;
    final coupon = store.buy(item);
    if (coupon == null || !context.mounted) return;
    await showCouponTicket(context, coupon);
  }

  void _openCouponList(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: .62),
      constraints: const BoxConstraints(maxWidth: 460),
      builder: (sheetCtx) {
        return ListenableBuilder(
          listenable: store,
          builder: (sheetCtx, _) {
            final coupons = store.coupons;
            return Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.paddingOf(sheetCtx).bottom),
              child: Container(
                constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(sheetCtx).height * .72),
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF17396D), Color(0xFF0C2347)],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.cardLine),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .25),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.confirmation_number_rounded, color: AppColors.gold, size: 22),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'คูปองของฉัน',
                            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Colors.white),
                          ),
                        ),
                        Text(
                          '${coupons.length} ใบ',
                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.goldLight),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (coupons.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 26),
                        child: Column(
                          children: [
                            Icon(
                              Icons.confirmation_number_outlined,
                              size: 44,
                              color: Colors.white.withValues(alpha: .3),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'ยังไม่มีคูปอง',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white.withValues(alpha: .75)),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'สะสมแต้มแล้วแลกของรางวัลเพื่อรับคูปอง QR',
                              style: TextStyle(fontSize: 11.5, color: Colors.white.withValues(alpha: .5)),
                            ),
                          ],
                        ),
                      )
                    else
                      Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          padding: EdgeInsets.zero,
                          itemCount: coupons.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (_, i) {
                            final coupon = coupons[i];
                            return Material(
                              color: Colors.white.withValues(alpha: .06),
                              borderRadius: BorderRadius.circular(16),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: () {
                                  Navigator.of(sheetCtx).pop();
                                  showCouponTicket(context, coupon);
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 40,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          color: AppColors.gold.withValues(alpha: .16),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: const Icon(Icons.qr_code_2_rounded, color: AppColors.goldLight, size: 22),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              coupon.title,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: Colors.white),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '${coupon.code} · ถึง ${formatThaiDate(coupon.expiresAt)}',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(fontSize: 10.5, color: Colors.white.withValues(alpha: .55)),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      const Icon(Icons.chevron_right_rounded, color: Colors.white54, size: 20),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () => Navigator.of(sheetCtx).pop(),
                      child: Text(
                        'ปิด',
                        style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: Colors.white.withValues(alpha: .7)),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _CouponButton extends StatelessWidget {
  final int count;
  final VoidCallback onTap;

  const _CouponButton({required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: AppColors.gold.withValues(alpha: .14),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.gold.withValues(alpha: .45)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.confirmation_number_rounded, color: AppColors.goldLight, size: 17),
            const SizedBox(width: 5),
            Text(
              '$count',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.goldLight),
            ),
          ],
        ),
      ),
    );
  }
}

/// แสดงคูปองรางวัลพร้อม QR ในหน้าต่างล่าง
Future<void> showCouponTicket(BuildContext context, Coupon coupon) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: .65),
    constraints: const BoxConstraints(maxWidth: 420),
    builder: (sheetCtx) {
      return Padding(
        padding: EdgeInsets.fromLTRB(18, 0, 18, 14 + MediaQuery.paddingOf(sheetCtx).bottom),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CouponTicket(coupon: coupon),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => Navigator.of(sheetCtx).pop(),
                child: Text(
                  'ปิด',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white.withValues(alpha: .8)),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
