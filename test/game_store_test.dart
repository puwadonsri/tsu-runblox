import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tsu_runblox/models/app_config.dart';
import 'package:tsu_runblox/services/config_service.dart';
import 'package:tsu_runblox/services/game_store.dart';
import 'package:tsu_runblox/services/location_service.dart';

Future<GameStore> freshStore(AppConfig config) async {
  SharedPreferences.setMockInitialValues({});
  return GameStore.load(config);
}

class _FakeSource implements LocationSource {
  final LocationAccess access;
  _FakeSource([this.access = LocationAccess.granted]);
  @override
  Future<LocationAccess> prepare() async => access;
  @override
  Stream<LocationFix> fixes() => const Stream.empty();
}

final _t0 = DateTime(2026, 1, 1, 8);

/// จุดที่อยู่ห่างไปทางเหนือ [meters] เมตร (1 องศาละติจูด ≈ 111,195 ม.) เมื่อเวลาผ่านไป [sec] วินาที
LocationFix _fix(double meters, int sec, {double acc = 5, bool mocked = false}) => LocationFix(
  latitude: 7.6 + meters / 111195,
  longitude: 100.07,
  accuracy: acc,
  timestamp: _t0.add(Duration(seconds: sec)),
  isMocked: mocked,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppConfig config;

  setUpAll(() async {
    config = await ConfigService.load(force: true);
  });

  group('app_config.json', () {
    test('loads all content needed by the game', () {
      expect(config.app.name, 'TSU RunBlox');
      expect(config.faculties, hasLength(6));
      expect(config.goals.map((g) => g.steps), [2000, 5000, 8000]);
      expect(config.avatars, hasLength(5));
      expect(config.tutorial, hasLength(3));
      expect(config.checkpoints, hasLength(5));
      expect(config.shop, hasLength(4));
      expect(config.badges, hasLength(6));
      expect(config.leaderboard.map((g) => g.id), ['faculty', 'major', 'friends']);
    });

    test('checkpoints are sorted, unlockable in order and have valid quizzes', () {
      final cps = config.checkpoints;
      for (var i = 1; i < cps.length; i++) {
        expect(cps[i].kcalRequired, greaterThan(cps[i - 1].kcalRequired));
        expect(cps[i].no, greaterThan(cps[i - 1].no));
      }
      for (final cp in cps) {
        expect(cp.quiz, isNotNull, reason: '${cp.id} ต้องมีคำถาม');
        expect(cp.quiz!.choices.length, greaterThanOrEqualTo(2));
        expect(cp.quiz!.answer, inInclusiveRange(0, cp.quiz!.choices.length - 1));
        expect(cp.points, greaterThan(0));
      }
    });

    test('leaderboard entries all have positive scores', () {
      for (final group in config.leaderboard) {
        expect(group.entries, isNotEmpty);
        for (final e in group.entries) {
          expect(e.points, greaterThan(0));
          expect(e.name, isNotEmpty);
        }
      }
    });
  });

  group('GameStore', () {
    test('onboarding signs in and grants the welcome bonus once', () async {
      final store = await freshStore(config);
      expect(store.signedIn, isFalse);

      store.startSession(studentId: '6601234567', faculty: 'คณะวิทยาศาสตร์', major: 'วิทยาการคอมพิวเตอร์', year: 'ป.1', guest: false);
      store.completeOnboarding(name: 'เทส', avatarIndex: 1, goalIndex: 0, calorieAlerts: true);

      expect(store.signedIn, isTrue);
      expect(store.isGuest, isFalse);
      expect(store.name, 'เทส');
      expect(store.avatarIndex, 1);
      expect(store.goal.kcal, 100);
      expect(store.points, 100);
      expect(store.toast?.icon, 'gift');

      store.startSession(studentId: '6601234567', faculty: 'คณะวิทยาศาสตร์', major: 'วิทยาการคอมพิวเตอร์', year: 'ป.1', guest: false);
      store.completeOnboarding(name: 'เทส', avatarIndex: 1, goalIndex: 0, calorieAlerts: false);
      expect(store.points, 100, reason: 'โบนัสต้อนรับต้องได้ครั้งเดียว');
      store.dispose();
    });

    test('addSteps converts steps to kcal, distance and points', () async {
      final store = await freshStore(config);
      store.completeOnboarding(name: 'ก้าว', avatarIndex: 0, goalIndex: 2, calorieAlerts: true);

      store.addSteps(600);

      expect(store.steps, 600);
      expect(store.kcal, 30);
      expect(store.distanceMeters, closeTo(600 * .72, .001));
      expect(store.points, 130, reason: '100 โบนัส + 600/20 แต้ม');
      expect(store.isCheckpointUnlocked(config.checkpoints[0]), isTrue);
      expect(store.isCheckpointUnlocked(config.checkpoints[1]), isFalse);
      store.dispose();
    });

    test('quiz can be passed only once per checkpoint and only when unlocked', () async {
      final store = await freshStore(config);
      store.completeOnboarding(name: 'ควิซ', avatarIndex: 0, goalIndex: 2, calorieAlerts: true);

      final science = config.checkpoints[0];
      final dorm = config.checkpoints[1];

      expect(store.passQuiz(science), isFalse, reason: 'ยังไม่ผ่าน 30 kcal');
      store.addSteps(600);
      expect(store.passQuiz(dorm), isFalse, reason: 'ยังไม่ผ่าน 100 kcal');

      expect(store.passQuiz(science), isTrue);
      expect(store.points, 180);
      expect(store.completedCount, 1);
      expect(store.passQuiz(science), isFalse, reason: 'ห้ามรับแต้มซ้ำ');
      expect(store.points, 180);
      store.dispose();
    });

    test('reaching the daily goal awards +50 PTS and starts the streak', () async {
      final store = await freshStore(config);
      store.completeOnboarding(name: 'เป้าหมาย', avatarIndex: 0, goalIndex: 0, calorieAlerts: true);

      store.addSteps(1000);
      expect(store.streakDays, 0);
      expect(store.points, 150);

      store.addSteps(1000);
      expect(store.todaySteps, 2000);
      expect(store.todayKcal, 100);
      expect(store.goalProgress, 1);
      expect(store.streakDays, 1);
      expect(store.points, 250, reason: '100 โบนัส + 100 แต้มก้าว + 50 เป้าหมาย');
      expect(store.isCheckpointUnlocked(config.checkpoints[1]), isTrue);

      store.addSteps(100);
      expect(store.streakDays, 1);
      expect(store.points, 255, reason: 'เป้าหมายรายวันต้องไม่ให้ซ้ำ');
      store.dispose();
    });

    test('shop exchange deducts points and issues a coupon with QR code', () async {
      final store = await freshStore(config);
      store.completeOnboarding(name: 'ช้อป', avatarIndex: 0, goalIndex: 2, calorieAlerts: true);
      store.addSteps(4000);
      expect(store.points, 300);

      final tea = config.shop[0];
      final coupon = store.buy(tea);

      expect(coupon, isNotNull);
      expect(coupon!.title, tea.name);
      expect(coupon.code, startsWith('TSU-'));
      expect(coupon.cost, tea.cost);
      expect(store.points, 100);
      expect(store.coupons, hasLength(1));
      expect(store.buy(tea), isNull, reason: 'แต้มไม่พอ');
      expect(store.coupons, hasLength(1));
      store.dispose();
    });

    test('all checkpoints unlock the route reward, badges and the final reward', () async {
      final store = await freshStore(config);
      store.completeOnboarding(name: 'เส้นทาง', avatarIndex: 0, goalIndex: 2, calorieAlerts: true);

      final science = config.checkpoints[0];
      store.addSteps(science.kcalRequired * 20);
      expect(store.passQuiz(science), isTrue);
      expect(store.passQuiz(config.checkpoints[1]), isFalse, reason: 'ยังไม่ครบทุกฐาน');
      expect(store.claimRouteReward(), isFalse, reason: 'ยังไม่ครบทุกฐาน');

      for (final cp in config.checkpoints.skip(1)) {
        final remainingSteps = (cp.kcalRequired - store.kcal) * 20;
        expect(remainingSteps, greaterThanOrEqualTo(0));
        if (remainingSteps > 0) store.addSteps(remainingSteps);
        expect(store.isCheckpointUnlocked(cp), isTrue, reason: 'ฐาน ${cp.no} ต้องปลดล็อก');
        expect(store.passQuiz(cp), isTrue);
      }

      expect(store.completedCount, 5);
      expect(store.badgeIds, contains('all_checkpoints'));
      expect(store.badgeIds, contains('quiz_master'));

      final pointsBefore = store.points;
      expect(store.claimRouteReward(), isTrue);
      expect(store.points, pointsBefore + 100);
      expect(store.routeRewardClaimed, isTrue);
      expect(store.claimRouteReward(), isFalse);
      expect(store.points, pointsBefore + 100);
      store.dispose();
    });

    test('startRun records the first-run badge and stopRun ends the run', () async {
      final store = await freshStore(config);
      store.completeOnboarding(name: 'วิ่ง', avatarIndex: 0, goalIndex: 2, calorieAlerts: true);

      store.startRun();
      expect(store.running, isTrue);
      expect(store.runs, 1);
      expect(store.badgeIds, contains('first_run'));
      expect(store.points, 125, reason: '100 โบนัส + 25 เหรียญก้าวแรก');

      store.stopRun();
      expect(store.running, isFalse);
      store.dispose();
    });

    test('a different student or a guest starts from zero, the same student keeps progress', () async {
      final store = await freshStore(config);
      store.startSession(studentId: '6601234567', faculty: 'f', major: 'm', year: 'ป.1', guest: false);
      store.completeOnboarding(name: 'A', avatarIndex: 0, goalIndex: 0, calorieAlerts: true);
      store.addSteps(600);
      final pts = store.points;
      expect(pts, greaterThan(0));

      store.signOut();
      store.startSession(studentId: '6601234567', faculty: 'f', major: 'm', year: 'ป.1', guest: false);
      expect(store.points, pts);

      store.signOut();
      store.startSession(studentId: '', faculty: 'g', major: 'g', year: 'Guest', guest: true);
      expect(store.points, 0);
      expect(store.steps, 0);
      expect(store.coupons, isEmpty);
      store.dispose();
    });

    test('calorie alert toast fires per 25 kcal only when enabled, and toasts queue', () async {
      final store = await freshStore(config);
      store.completeOnboarding(name: 'A', avatarIndex: 0, goalIndex: 2, calorieAlerts: true);
      store.clearToast(); // welcome bonus
      store.addSteps(500); // 25 kcal
      expect(store.toast?.title, contains('Calorie Alert'));
      expect(store.toast?.progress, isNotNull);

      store.clearToast();
      store.calorieAlerts = false;
      store.addSteps(500);
      expect(store.toast?.title ?? '', isNot(contains('Calorie Alert')));
      while (store.toast != null) {
        expect(store.toast!.title, isNot(contains('Calorie Alert')));
        store.clearToast();
      }

      store.calorieAlerts = true;
      store.addSteps(8000); // goal + checkpoints + badges + calorie alert in one go
      final seen = <String>[];
      while (store.toast != null) {
        seen.add(store.toast!.title);
        store.clearToast();
      }
      expect(seen.length, greaterThan(1), reason: 'toast ต้องเข้าคิว ไม่ทับกัน');
      store.dispose();
    });

    test('GPS distance is converted to steps and filtered for accuracy, speed and mock locations', () async {
      SharedPreferences.setMockInitialValues({});
      final store = await GameStore.load(config, source: _FakeSource());
      store.startRun();
      await Future<void>.delayed(Duration.zero);
      expect(store.running, isTrue);

      store.handleFix(_fix(0, 0));
      store.handleFix(_fix(36, 10)); // 36 ม. ใน 10 วิ = 3.6 กม./ชม.
      expect(store.runMeters, closeTo(36, 1));
      expect(store.gpsStatus, GpsStatus.active);

      store.handleFix(_fix(500, 20)); // 46 ม./วินาที — วาร์ป
      expect(store.gpsStatus, GpsStatus.tooFast);
      expect(store.runMeters, closeTo(36, 1));

      store.handleFix(_fix(72, 30, acc: 80)); // สัญญาณอ่อน
      expect(store.gpsStatus, GpsStatus.weakSignal);
      expect(store.runMeters, closeTo(36, 1));

      store.handleFix(_fix(72, 40, mocked: true));
      expect(store.gpsStatus, GpsStatus.mocked);
      expect(store.runMeters, closeTo(36, 1));

      store.handleFix(_fix(37, 50)); // ขยับ 1 ม. = สัญญาณสั่น ไม่นับ
      expect(store.runMeters, closeTo(36, 1));

      store.handleFix(_fix(72, 60)); // กลับมาปกติ วัดต่อจากจุดล่าสุดที่นับ
      expect(store.gpsStatus, GpsStatus.active);
      expect(store.runMeters, closeTo(72, 1.5));
      expect(store.distanceMeters, closeTo(72, 1.5));
      store.dispose();
    });

    test('GPS permission denied stops the run without counting it', () async {
      SharedPreferences.setMockInitialValues({});
      final store = await GameStore.load(config, source: _FakeSource(LocationAccess.denied));
      store.startRun();
      await Future<void>.delayed(Duration.zero);
      expect(store.running, isFalse);
      expect(store.runs, 0);
      expect(store.toast?.title, 'เริ่มวิ่งไม่ได้');
      store.dispose();
    });

    test('progress persists across store reloads and signOut only clears the session flag', () async {
      SharedPreferences.setMockInitialValues({});
      final first = await GameStore.load(config);
      first.startSession(studentId: '6601234567', faculty: 'คณะวิทยาศาสตร์', major: 'วิทยาการคอมพิวเตอร์', year: 'ป.1', guest: false);
      first.completeOnboarding(name: 'บันทึก', avatarIndex: 2, goalIndex: 1, calorieAlerts: false);
      first.addSteps(600);
      first.passQuiz(config.checkpoints[0]);
      final expectedPoints = first.points;
      first.dispose();

      final reloaded = await GameStore.load(config);
      expect(reloaded.signedIn, isTrue);
      expect(reloaded.name, 'บันทึก');
      expect(reloaded.avatarIndex, 2);
      expect(reloaded.goalIndex, 1);
      expect(reloaded.calorieAlerts, isFalse);
      expect(reloaded.steps, 600);
      expect(reloaded.points, expectedPoints);
      expect(reloaded.completedIds, contains(config.checkpoints[0].id));

      reloaded.signOut();
      expect(reloaded.signedIn, isFalse);
      expect(reloaded.points, expectedPoints, reason: 'ข้อมูลเกมยังอยู่หลังออกจากระบบ');
      reloaded.dispose();

      final afterSignOut = await GameStore.load(config);
      expect(afterSignOut.signedIn, isFalse);
      expect(afterSignOut.points, expectedPoints);
      afterSignOut.dispose();
    });

    test('guest session completes onboarding without requiring faculty data', () async {
      final store = await freshStore(config);
      store.startSession(studentId: '', faculty: '', major: '', year: '', guest: true);
      expect(store.isGuest, isTrue);
      expect(store.signedIn, isFalse);

      store.completeOnboarding(name: 'ผู้เยี่ยมชม', avatarIndex: 99, goalIndex: 99, calorieAlerts: true);
      expect(store.signedIn, isTrue);
      expect(store.isGuest, isTrue);
      expect(store.avatarIndex, config.avatars.length - 1, reason: 'index ถูก clamp');
      expect(store.goalIndex, config.goals.length - 1);
      store.dispose();
    });
  });
}
