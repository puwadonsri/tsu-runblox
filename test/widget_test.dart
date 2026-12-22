import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tsu_runblox/main.dart';
import 'package:tsu_runblox/pages/shop_screen.dart';
import 'package:tsu_runblox/services/config_service.dart';
import 'package:tsu_runblox/services/game_store.dart';

/// เดินหน้าเฟรมแบบกำหนดเวลาเอง เพราะหน้าในเกมมีอนิเมชันวนซ้ำ (pumpAndSettle จะค้าง)
Future<void> advance(WidgetTester tester, [int ms = 450]) async {
  await tester.pump();
  await tester.pump(Duration(milliseconds: ms));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> usePhoneScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('splash → welcome → guest onboarding → home tabs work end to end', (tester) async {
    await usePhoneScreen(tester);

    await tester.pumpWidget(const TSURunBloxApp());
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1600));
    await advance(tester, 600);
    expect(find.text('เริ่มผจญภัย'), findsOneWidget);
    expect(find.text('GET STARTED'), findsOneWidget);

    await tester.tap(find.text('เริ่มผจญภัย'));
    await advance(tester, 600);
    expect(find.text('เข้าสู่ระบบนิสิต ม.ทักษิณ'), findsOneWidget);

    final guestButton = find.text('เข้าสู่ระบบฐานะผู้เยี่ยมชม (Guest Mode)');
    await tester.ensureVisible(guestButton);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(guestButton);
    await advance(tester, 600);
    expect(find.text('สร้างอวาตาร์ & ตั้งเป้าหมาย'), findsOneWidget);

    final readyButton = find.text('พร้อมแล้ว!');
    await tester.ensureVisible(readyButton);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(readyButton);
    await advance(tester, 600);
    expect(find.text('วิธีเล่นง่าย ๆ ใน 3 ขั้นตอน!'), findsOneWidget);

    final startButton = find.text('เริ่มฐานแรกเลย!');
    await tester.ensureVisible(startButton);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(startButton);
    await advance(tester, 700);

    for (final label in ['แผนที่', 'เส้นทาง', 'อันดับ', 'โปรไฟล์']) {
      expect(find.text(label), findsOneWidget, reason: 'มีแท็บ $label');
    }

    await tester.tap(find.text('เส้นทาง'));
    await advance(tester);
    expect(find.text('เส้นทางของกิจกรรม'), findsOneWidget);
    expect(find.text('รางวัลเส้นทางวันนี้'), findsOneWidget);

    await tester.tap(find.text('อันดับ'));
    await advance(tester);
    expect(find.text('อันดับ & ความสำเร็จ'), findsOneWidget);
    expect(find.text('เหรียญและความสำเร็จ'), findsOneWidget);

    await tester.tap(find.text('โปรไฟล์'));
    await advance(tester);
    expect(find.text('โปรไฟล์ & ตั้งค่าความปลอดภัย'), findsOneWidget);

    final firstSwitch = find.byType(Switch).first;
    await tester.ensureVisible(firstSwitch);
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.widget<Switch>(firstSwitch).value, isTrue);
    await tester.tap(firstSwitch);
    await advance(tester);
    expect(tester.widget<Switch>(firstSwitch).value, isFalse);

    await tester.tap(find.text('แผนที่'));
    await advance(tester);
    expect(find.text('เริ่มวิ่ง'), findsOneWidget);

    // ปล่อยเวลาให้ toast ของ MapScreen หมดอายุและยกเลิก Timer ก่อนจบเทส
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
  });

  testWidgets('shop exchange shows confirm dialog, issues coupon ticket and deducts points', (tester) async {
    await usePhoneScreen(tester);
    final config = await ConfigService.load();
    final store = await GameStore.load(config);
    store.startSession(studentId: '', faculty: 'ผู้เยี่ยมชม', major: 'โหมดทดลองเล่น', year: 'Guest', guest: true);
    store.completeOnboarding(name: 'ช้อป', avatarIndex: 0, goalIndex: 2, calorieAlerts: true);
    store.addSteps(4000);
    expect(store.points, 300);

    await tester.pumpWidget(MaterialApp(home: ShopScreen(store: store)));
    await advance(tester);

    expect(find.text('ร้านค้าแลกรางวัล'), findsOneWidget);
    expect(find.text('300 PTS'), findsWidgets);
    final exchangeButton = find.text('แลกเลย').first;

    await tester.tap(exchangeButton);
    await advance(tester, 350);
    expect(find.textContaining('แลก "ชาอ่อนวลคาเฟ่"?'), findsOneWidget);

    await tester.tap(find.text('ยืนยันการแลก'));
    await advance(tester, 500);

    expect(store.points, 100, reason: '300 - 200 แต้ม');
    expect(store.coupons, hasLength(1));
    expect(find.text('คูปองของฉัน'), findsOneWidget);
    expect(find.textContaining('TSU-'), findsWidgets);
    expect(find.text('100 PTS'), findsWidgets);
  });
}
