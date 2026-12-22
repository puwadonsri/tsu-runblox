import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_config.dart';
import 'location_service.dart';

/// ข้อความแจ้งเตือนลอยระหว่างวิ่ง (เช่น ถึงฐานใหม่ / ครบเป้าหมาย)
class GameToast {
  final int id;

  /// flag | flame | trophy | gift | badge
  final String icon;
  final String title;
  final String message;
  final double? progress;

  const GameToast({
    required this.id,
    required this.icon,
    required this.title,
    required this.message,
    this.progress,
  });
}

/// คูปองรางวัลที่แลกจากร้านค้า ใช้แสดง QR ให้ร้านค้าสแกน
class Coupon {
  final String id;
  final String title;
  final String code;
  final int cost;
  final DateTime expiresAt;

  const Coupon({
    required this.id,
    required this.title,
    required this.code,
    required this.cost,
    required this.expiresAt,
  });

  factory Coupon.fromJson(Map<String, dynamic> json) {
    return Coupon(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      code: json['code'] as String? ?? '',
      cost: (json['cost'] as num?)?.toInt() ?? 0,
      expiresAt: DateTime.tryParse(json['expires'] as String? ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'code': code,
    'cost': cost,
    'expires': expiresAt.toIso8601String(),
  };
}

/// สถานะสัญญาณ GPS ระหว่างวิ่ง
enum GpsStatus { idle, locating, active, weakSignal, tooFast, mocked, simulated }

/// สถานะเกมทั้งหมด: โปรไฟล์ · คะแนน · ก้าว · แคลอรี · ฐานกิจกรรม · เหรียญ · คูปอง
///
/// เก็บข้อมูลในเครื่องด้วย SharedPreferences (ยังไม่มีระบบหลังบ้านจริง)
/// การนับก้าวจำลองจากการวิ่งในแอป เพื่อสาธิตกลไกเกมก่อนต่อ GPS/Health API
class GameStore extends ChangeNotifier {
  static const _profileKey = 'runblox.profile';
  static const _gameKey = 'runblox.game';

  /// 1 ก้าว ≈ 0.05 kcal และ 0.72 เมตร
  static const kcalPerStep = .05;
  static const metersPerStep = .72;

  /// 20 ก้าว = 1 PTS
  static const stepsPerPoint = 20;

  /// ตัวกรอง GPS: ความแม่นยำต้องไม่แย่กว่า 30 ม., ความเร็วไม่เกิน 20 กม./ชม.,
  /// และขยับน้อยกว่า 3 ม. ถือเป็นสัญญาณสั่น (ไม่นับ)
  static const maxAccuracyMeters = 30.0;
  static const maxSpeedMps = 20 / 3.6;
  static const minMoveMeters = 3.0;

  final AppConfig config;
  final SharedPreferences? _prefs;
  final LocationSource? _source;
  final Random _random = Random();

  // ---- โปรไฟล์ ----
  bool _signedIn = false;
  bool _isGuest = false;
  String _name = '';
  String _studentId = '';
  String _faculty = '';
  String _major = '';
  String _year = '';
  int _avatarIndex = 0;

  // ---- ตั้งค่า ----
  int _goalIndex = 2;
  bool _calorieAlerts = true;
  bool _shareWithFriends = true;
  bool _safetyAlert = true;

  // ---- ความคืบหน้า ----
  int _points = 0;
  int _steps = 0;
  double _kcal = 0;
  double _distanceMeters = 0;
  int _streak = 0;
  String _lastGoalDay = '';
  String _todayKey = '';
  int _todaySteps = 0;
  double _todayKcal = 0;
  double _stepPoints = 0;
  final Set<String> _completed = {};
  final Set<String> _badges = {};
  final List<Coupon> _coupons = [];
  int _runs = 0;
  bool _routeRewardClaimed = false;
  bool _welcomeBonusClaimed = false;

  // ---- สถานะชั่วคราว (ไม่ข้ามการปิดแอป) ----
  bool _running = false;
  int _runSteps = 0;
  int _ticks = 0;
  Timer? _timer;
  StreamSubscription<LocationFix>? _gpsSub;
  LocationFix? _lastFix;
  double _stepRemainder = 0;
  GpsStatus _gpsStatus = GpsStatus.idle;
  int _toastSeq = 0;
  GameToast? _toast;
  final List<GameToast> _toastQueue = [];

  GameStore._(this.config, this._prefs, this._source);

  /// [source] = แหล่ง GPS จริง; ถ้าเป็น null จะใช้ตัวจำลองก้าว (โหมดสาธิต/ทดสอบ)
  static Future<GameStore> load(AppConfig config, {LocationSource? source}) async {
    SharedPreferences? prefs;
    try {
      prefs = await SharedPreferences.getInstance();
    } catch (_) {
      // เก็บค่าในเครื่องไม่ได้ (เช่น เบราว์เซอร์ปิด storage) — ใช้งานต่อได้แต่ไม่จำค่า
    }
    final store = GameStore._(config, prefs, source);
    store._restore();
    return store;
  }

  // ---------- getters ----------
  bool get signedIn => _signedIn;
  bool get isGuest => _isGuest;
  String get name => _name;
  String get studentId => _studentId;
  String get faculty => _faculty;
  String get major => _major;
  String get year => _year;
  int get avatarIndex => _avatarIndex;
  AvatarPreset get avatar => config.avatarAt(_avatarIndex);

  int get goalIndex => _goalIndex;
  DailyGoal get goal => config.goalAt(_goalIndex);
  bool get calorieAlerts => _calorieAlerts;
  bool get shareWithFriends => _shareWithFriends;
  bool get safetyAlert => _safetyAlert;

  int get points => _points;
  int get steps => _steps;
  int get kcal => _kcal.round();
  double get distanceKm => _distanceMeters / 1000;
  double get distanceMeters => _distanceMeters;
  int get streakDays => _streak;
  int get todaySteps {
    _rolloverDay();
    return _todaySteps;
  }

  int get todayKcal {
    _rolloverDay();
    return _todayKcal.round();
  }

  double get goalProgress {
    _rolloverDay();
    return (_todayKcal / goal.kcal).clamp(0.0, 1.0);
  }

  Set<String> get completedIds => Set.unmodifiable(_completed);
  int get completedCount => _completed.length;
  int get totalCheckpoints => config.checkpoints.length;
  List<Coupon> get coupons => List.unmodifiable(_coupons);
  Set<String> get badgeIds => Set.unmodifiable(_badges);
  bool get routeRewardClaimed => _routeRewardClaimed;
  int get runs => _runs;

  bool get running => _running;
  GpsStatus get gpsStatus => _gpsStatus;
  bool get hasGps => _source != null;
  int get runSteps => _runSteps;
  int get runMeters => (_runSteps * metersPerStep).round();
  int get runKcal => (_runSteps * kcalPerStep).round();

  GameToast? get toast => _toast;

  /// ปิด toast ปัจจุบัน และแสดงรายการถัดไปในคิว (ถ้ามี)
  void clearToast() {
    final next = _toastQueue.isEmpty ? null : _toastQueue.removeAt(0);
    if (next == null && _toast == null) return;
    _toast = next;
    if (next != null) notifyListeners();
  }

  /// ฐานถัดไปที่ยังไม่ได้ผ่าน (เรียงตามลำดับฐาน)
  Checkpoint? get nextCheckpoint {
    for (final cp in config.checkpoints) {
      if (!_completed.contains(cp.id)) return cp;
    }
    return null;
  }

  bool isCheckpointUnlocked(Checkpoint cp) => _kcal >= cp.kcalRequired;
  bool isCheckpointCompleted(Checkpoint cp) => _completed.contains(cp.id);

  int kcalUntil(Checkpoint cp) => max(0, (cp.kcalRequired - _kcal).ceil());

  /// ความคืบหน้าระหว่างฐานก่อนหน้ากับฐาน [cp] (0–1)
  double progressTo(Checkpoint cp) {
    var prev = 0.0;
    for (final c in config.checkpoints) {
      if (c.no >= cp.no) break;
      prev = c.kcalRequired.toDouble();
    }
    final span = cp.kcalRequired - prev;
    if (span <= 0) return 1;
    return ((_kcal - prev) / span).clamp(0.0, 1.0);
  }

  /// ความคืบหน้ารวมของเส้นทาง (0–1) ใช้กับหมุดนักวิ่งบนแผนที่
  double get routeProgress {
    if (config.checkpoints.isEmpty) return 0;
    final last = config.checkpoints.last.kcalRequired;
    if (last <= 0) return 1;
    return (_kcal / last).clamp(0.0, 1.0);
  }

  // ---------- เริ่ม/จบรอบวิ่ง ----------
  /// เริ่มวิ่ง: ถ้ามีแหล่ง GPS จะวัดระยะทางจริง; [simulated] = true หรือไม่มี GPS ใช้ตัวจำลองก้าว
  void startRun({bool simulated = false}) {
    if (_running) return;
    _running = true;
    _runSteps = 0;
    _stepRemainder = 0;
    _lastFix = null;
    _runs += 1;
    if (_source == null || simulated) {
      _gpsStatus = GpsStatus.simulated;
      _checkBadges();
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(milliseconds: 600), (_) => _tick());
    } else {
      _gpsStatus = GpsStatus.locating;
      _beginGps(_source);
    }
    _save();
    notifyListeners();
  }

  Future<void> _beginGps(LocationSource source) async {
    LocationAccess access;
    try {
      access = await source.prepare();
    } catch (_) {
      access = LocationAccess.serviceOff;
    }
    if (!_running) return; // ผู้ใช้กดหยุดระหว่างรอขอสิทธิ์
    if (access != LocationAccess.granted) {
      _running = false;
      _runs = max(0, _runs - 1);
      _gpsStatus = GpsStatus.idle;
      final reason = switch (access) {
        LocationAccess.serviceOff => 'กรุณาเปิดบริการตำแหน่ง (GPS) ของอุปกรณ์',
        LocationAccess.deniedForever => 'สิทธิ์ตำแหน่งถูกปฏิเสธถาวร เปิดได้ที่ตั้งค่าของอุปกรณ์',
        _ => 'ต้องอนุญาตการเข้าถึงตำแหน่งเพื่อวัดระยะทางจริง',
      };
      _showToast('run', 'เริ่มวิ่งไม่ได้', '$reason หรือเลือกโหมดจำลอง (DEMO)');
      notifyListeners();
      return;
    }
    _checkBadges();
    await _gpsSub?.cancel();
    _gpsSub = source.fixes().listen(
      handleFix,
      onError: (_) {
        _gpsStatus = GpsStatus.weakSignal;
        notifyListeners();
      },
    );
    notifyListeners();
  }

  /// ประมวลผลตำแหน่งหนึ่งจุด: กรองสัญญาณแย่/ความเร็วผิดปกติ/ตำแหน่งปลอม แล้วแปลงระยะจริงเป็นก้าว
  @visibleForTesting
  void handleFix(LocationFix fix) {
    if (!_running) return;
    if (fix.isMocked) {
      _setGpsStatus(GpsStatus.mocked, 'ตรวจพบตำแหน่งจำลอง', 'ไม่นับระยะทางจากแอปจำลองตำแหน่ง');
      return;
    }
    if (fix.accuracy > maxAccuracyMeters) {
      _setGpsStatus(GpsStatus.weakSignal);
      return;
    }
    final last = _lastFix;
    if (last == null) {
      _lastFix = fix;
      _setGpsStatus(GpsStatus.active);
      return;
    }
    final meters = _haversine(last, fix);
    final seconds = fix.timestamp.difference(last.timestamp).inMilliseconds / 1000;
    if (seconds <= 0) return;
    if (meters / seconds > maxSpeedMps) {
      _setGpsStatus(
        GpsStatus.tooFast,
        'ความเร็วสูงเกินไป',
        'เกิน 20 กม./ชม. ไม่นับระยะทางช่วงนี้ (เดิน/วิ่งเท่านั้น)',
      );
      return;
    }
    _setGpsStatus(GpsStatus.active);
    if (meters < minMoveMeters) return; // สัญญาณสั่นขณะอยู่นิ่ง
    _lastFix = fix;
    _stepRemainder += meters / metersPerStep;
    final whole = _stepRemainder.floor();
    if (whole > 0) {
      _stepRemainder -= whole;
      addSteps(whole);
    }
  }

  void _setGpsStatus(GpsStatus status, [String? toastTitle, String? toastMessage]) {
    if (_gpsStatus == status) return;
    _gpsStatus = status;
    if (toastTitle != null) {
      _showToast('run', toastTitle, toastMessage ?? '');
    }
    notifyListeners();
  }

  static double _haversine(LocationFix a, LocationFix b) {
    const r = 6371000.0;
    double rad(double d) => d * pi / 180;
    final dLat = rad(b.latitude - a.latitude);
    final dLon = rad(b.longitude - a.longitude);
    final h = pow(sin(dLat / 2), 2) +
        cos(rad(a.latitude)) * cos(rad(b.latitude)) * pow(sin(dLon / 2), 2);
    return 2 * r * asin(min(1.0, sqrt(h)));
  }

  void _stopTracking() {
    _timer?.cancel();
    _timer = null;
    _gpsSub?.cancel();
    _gpsSub = null;
    _lastFix = null;
    _gpsStatus = GpsStatus.idle;
  }

  void stopRun() {
    if (!_running) return;
    _stopTracking();
    _running = false;
    if (_runSteps > 0) {
      _showToast('run', 'จบรอบวิ่ง!', '$runMeters เมตร · $runKcal kcal · เก็บแต้มเรียบร้อย');
    }
    _save();
    notifyListeners();
  }

  void _tick() {
    if (!_running) return;
    addSteps(7 + _random.nextInt(5));
    _ticks += 1;
    if (_ticks % 8 == 0) _save();
  }

  // ---------- ก้าว / แคลอรี / แต้ม ----------
  /// เพิ่มก้าวทีละหลายก้าว (เรียกจากตัวนับก้าวหรือโหมดจำลองการวิ่ง)
  void addSteps(int n) {
    if (n <= 0) return;
    _rolloverDay();
    final kcalBefore = _kcal;

    _steps += n;
    _todaySteps += n;
    _runSteps += n;
    _kcal += n * kcalPerStep;
    _todayKcal += n * kcalPerStep;
    _distanceMeters += n * metersPerStep;
    _stepPoints += n / stepsPerPoint;
    while (_stepPoints >= 1) {
      _stepPoints -= 1;
      _points += 1;
    }

    final todayBefore = _todayKcal - n * kcalPerStep;
    _checkGoal();
    _checkCheckpointUnlocks(kcalBefore);
    _checkBadges();
    _checkCalorieAlert(todayBefore);
    notifyListeners();
  }

  /// แจ้งเตือนทุก [calorieAlertStep] kcal ที่เผาผลาญในวันนี้ พร้อมเทียบกับอาหาร
  static const calorieAlertStep = 25;
  static const kcalPerPlate = 400.0;

  void _checkCalorieAlert(double todayBefore) {
    if (!_calorieAlerts) return;
    if (_todayKcal ~/ calorieAlertStep <= todayBefore ~/ calorieAlertStep) return;
    final milestone = (_todayKcal ~/ calorieAlertStep) * calorieAlertStep;
    final plates = milestone / kcalPerPlate;
    final food = plates >= .45 && plates < .6
        ? 'ครึ่งจาน'
        : plates < 1
        ? '${(plates * 100).round()}% ของจาน'
        : '${plates.toStringAsFixed(1)} จาน';
    final pct = (goalProgress * 100).round();
    _showToast(
      'flame',
      'Calorie Alert · เผาผลาญ $milestone kcal',
      'เท่ากับข้าวผัด$food · ถึงเป้าหมายวันนี้ $pct%',
      progress: goalProgress,
    );
  }

  void _rolloverDay() {
    final today = _dayKey();
    if (_todayKey == today) return;
    _todayKey = today;
    _todaySteps = 0;
    _todayKcal = 0;
    if (_lastGoalDay.isNotEmpty && _lastGoalDay != today && _lastGoalDay != _yesterdayKey()) {
      _streak = 0;
    }
  }

  void _checkGoal() {
    final today = _dayKey();
    if (_lastGoalDay == today) return;
    final target = goal;
    if (_todayKcal < target.kcal) return;
    _streak = _lastGoalDay == _yesterdayKey() ? _streak + 1 : 1;
    _lastGoalDay = today;
    _points += 50;
    _showToast(
      'trophy',
      'ครบเป้าหมายวันนี้!',
      '${target.kcal} kcal · รับ +50 PTS · ต่อเนื่อง $_streak วัน',
      progress: 1,
    );
    _checkBadges();
    _save();
  }

  void _checkCheckpointUnlocks(double kcalBefore) {
    for (final cp in config.checkpoints) {
      if (cp.kcalRequired > kcalBefore && cp.kcalRequired <= _kcal) {
        _showToast(
          'flag',
          'ถึงฐานที่ ${cp.no} แล้ว!',
          'แตะหมุดบนแผนที่เพื่อตอบคำถาม รับ ${cp.points} PTS',
        );
      }
    }
  }

  bool _badgeMet(String id) => switch (id) {
    'first_run' => _runs >= 1,
    'streak_5' => _streak >= 5,
    'distance_10' => _distanceMeters >= 10000,
    'all_checkpoints' => _completed.length >= config.checkpoints.length && config.checkpoints.isNotEmpty,
    'kcal_500' => _kcal >= 500,
    'quiz_master' => _completed.length >= 3,
    _ => false,
  };

  void _checkBadges() {
    final earned = <BadgeDef>[];
    for (final badge in config.badges) {
      if (_badges.contains(badge.id)) continue;
      if (_badgeMet(badge.id)) {
        _badges.add(badge.id);
        earned.add(badge);
      }
    }
    if (earned.isEmpty) return;
    _points += earned.length * 25;
    final last = earned.last;
    _showToast('badge', 'ปลดล็อกเหรียญ "${last.name}"!', '+25 PTS · ${last.detail}');
    _save();
  }

  // ---------- ฐานกิจกรรม / คำถาม ----------
  /// บันทึกว่าตอบคำถามฐานนี้ถูก และให้แต้ม (เรียกครั้งเดียวต่อฐาน)
  bool passQuiz(Checkpoint cp) {
    if (_completed.contains(cp.id) || !isCheckpointUnlocked(cp)) return false;
    _completed.add(cp.id);
    _points += cp.points;
    _showToast(
      'trophy',
      'ตอบถูก! +${cp.points} PTS',
      'ผ่านฐานที่ ${cp.no} · ${cp.name} แล้ว',
    );
    _checkBadges();
    _save();
    notifyListeners();
    return true;
  }

  bool claimRouteReward() {
    if (_routeRewardClaimed || config.checkpoints.isEmpty) return false;
    if (_completed.length < config.checkpoints.length) return false;
    _routeRewardClaimed = true;
    _points += 100;
    _showToast('gift', 'รับรางวัลเส้นทางครบ 5 ฐาน!', '+100 PTS เข้ากระเป๋าของคุณแล้ว');
    _save();
    notifyListeners();
    return true;
  }

  // ---------- ร้านค้า / คูปอง ----------
  Coupon? buy(ShopItem item) {
    if (_points < item.cost) return null;
    _points -= item.cost;
    final coupon = Coupon(
      id: '${item.id}_${DateTime.now().millisecondsSinceEpoch}',
      title: item.name,
      code: _newCouponCode(),
      cost: item.cost,
      expiresAt: DateTime.now().add(const Duration(days: 30)),
    );
    _coupons.insert(0, coupon);
    _save();
    notifyListeners();
    return coupon;
  }

  String _newCouponCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    String block() => String.fromCharCodes(
      List.generate(4, (_) => chars.codeUnitAt(_random.nextInt(chars.length))),
    );
    return 'TSU-${block()}-${block()}';
  }

  // ---------- โปรไฟล์ / การเข้าสู่ระบบ ----------
  void startSession({
    required String studentId,
    required String faculty,
    required String major,
    required String year,
    required bool guest,
  }) {
    // ผู้เล่นคนใหม่ (หรือ Guest) เริ่มจากศูนย์ ไม่รับแต้ม/คูปองของคนก่อนหน้า
    if (guest || studentId != _studentId) _resetProgress();
    _studentId = studentId;
    _faculty = faculty;
    _major = major;
    _year = year;
    _isGuest = guest;
    _name = guest ? 'ผู้เยี่ยมชม' : '';
    _signedIn = false;
    _save();
    notifyListeners();
  }

  void _resetProgress() {
    _points = 0;
    _steps = 0;
    _kcal = 0;
    _distanceMeters = 0;
    _streak = 0;
    _lastGoalDay = '';
    _todayKey = _dayKey();
    _todaySteps = 0;
    _todayKcal = 0;
    _stepPoints = 0;
    _completed.clear();
    _badges.clear();
    _coupons.clear();
    _runs = 0;
    _routeRewardClaimed = false;
    _welcomeBonusClaimed = false;
    _toast = null;
    _toastQueue.clear();
  }

  /// ปิดการตั้งค่าตัวละครและเริ่มเล่นครั้งแรก พร้อมโบนัสต้อนรับ +100 PTS
  void completeOnboarding({
    required String name,
    required int avatarIndex,
    required int goalIndex,
    required bool calorieAlerts,
  }) {
    _name = name.trim().isEmpty ? 'นักวิ่ง TSU' : name.trim();
    _avatarIndex = config.avatars.isEmpty ? 0 : avatarIndex.clamp(0, config.avatars.length - 1);
    _goalIndex = config.goals.isEmpty ? 0 : goalIndex.clamp(0, config.goals.length - 1);
    _calorieAlerts = calorieAlerts;
    _signedIn = true;
    if (!_welcomeBonusClaimed) {
      _welcomeBonusClaimed = true;
      _points += 100;
      _showToast('gift', 'ยินดีต้อนรับนักวิ่งใหม่!', 'รับ +100 PTS โบนัสชั่วโมงแรก');
    }
    _save();
    notifyListeners();
  }

  void signOut() {
    _stopTracking();
    _running = false;
    _signedIn = false;
    _save();
    notifyListeners();
  }

  set calorieAlerts(bool value) {
    _calorieAlerts = value;
    _save();
    notifyListeners();
  }

  set shareWithFriends(bool value) {
    _shareWithFriends = value;
    _save();
    notifyListeners();
  }

  set safetyAlert(bool value) {
    _safetyAlert = value;
    _save();
    notifyListeners();
  }

  // ---------- ตัวช่วยภายใน ----------
  String _dayKey([DateTime? date]) {
    final d = date ?? DateTime.now();
    return '${d.year}-${d.month}-${d.day}';
  }

  String _yesterdayKey() => _dayKey(DateTime.now().subtract(const Duration(days: 1)));

  void _showToast(String icon, String title, String message, {double? progress}) {
    final toast = GameToast(
      id: ++_toastSeq,
      icon: icon,
      title: title,
      message: message,
      progress: progress,
    );
    if (_toast == null) {
      _toast = toast;
    } else {
      // เหตุการณ์หลายอย่างพร้อมกัน — เข้าคิวแสดงทีละอัน (เก็บไม่เกิน 5 รายการ)
      if (_toastQueue.length >= 5) _toastQueue.removeAt(0);
      _toastQueue.add(toast);
    }
  }

  void _restore() {
    Map<String, dynamic>? profile;
    Map<String, dynamic>? game;
    try {
      final rawProfile = _prefs?.getString(_profileKey);
      if (rawProfile != null) profile = jsonDecode(rawProfile) as Map<String, dynamic>;
      final rawGame = _prefs?.getString(_gameKey);
      if (rawGame != null) game = jsonDecode(rawGame) as Map<String, dynamic>;
    } catch (_) {
      // ข้อมูลเสียหาย — เริ่มใหม่ด้วยค่า default
    }

    if (profile != null) {
      _signedIn = profile['signedIn'] as bool? ?? false;
      _isGuest = profile['guest'] as bool? ?? false;
      _name = profile['name'] as String? ?? '';
      _studentId = profile['studentId'] as String? ?? '';
      _faculty = profile['faculty'] as String? ?? '';
      _major = profile['major'] as String? ?? '';
      _year = profile['year'] as String? ?? '';
      _avatarIndex = (profile['avatar'] as num?)?.toInt() ?? 0;
      _goalIndex = (profile['goal'] as num?)?.toInt() ?? (config.goals.length - 1);
      _calorieAlerts = profile['calorieAlerts'] as bool? ?? true;
      _shareWithFriends = profile['share'] as bool? ?? true;
      _safetyAlert = profile['safetyAlert'] as bool? ?? true;
    }

    if (game != null) {
      _points = (game['points'] as num?)?.toInt() ?? 0;
      _steps = (game['steps'] as num?)?.toInt() ?? 0;
      _kcal = (game['kcal'] as num?)?.toDouble() ?? 0;
      _distanceMeters = (game['distance'] as num?)?.toDouble() ?? 0;
      _streak = (game['streak'] as num?)?.toInt() ?? 0;
      _lastGoalDay = game['lastGoalDay'] as String? ?? '';
      _todayKey = game['day'] as String? ?? '';
      _todaySteps = (game['todaySteps'] as num?)?.toInt() ?? 0;
      _todayKcal = (game['todayKcal'] as num?)?.toDouble() ?? 0;
      _stepPoints = (game['stepPoints'] as num?)?.toDouble() ?? 0;
      _completed.addAll((game['completed'] as List?)?.whereType<String>() ?? const []);
      _badges.addAll((game['badges'] as List?)?.whereType<String>() ?? const []);
      _coupons.addAll(
        ((game['coupons'] as List?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(Coupon.fromJson),
      );
      _runs = (game['runs'] as num?)?.toInt() ?? 0;
      _routeRewardClaimed = game['routeReward'] as bool? ?? false;
      _welcomeBonusClaimed = game['welcomeBonus'] as bool? ?? false;
    }

    _todayKey = _todayKey.isEmpty ? _dayKey() : _todayKey;
    _rolloverDay();
    if (config.avatars.isNotEmpty) {
      _avatarIndex = _avatarIndex.clamp(0, config.avatars.length - 1);
    } else {
      _avatarIndex = 0;
    }
    if (config.goals.isNotEmpty) {
      _goalIndex = _goalIndex.clamp(0, config.goals.length - 1);
    } else {
      _goalIndex = 0;
    }
  }

  void _save() {
    final prefs = _prefs;
    if (prefs == null) return;
    try {
      prefs.setString(
        _profileKey,
        jsonEncode({
          'signedIn': _signedIn,
          'guest': _isGuest,
          'name': _name,
          'studentId': _studentId,
          'faculty': _faculty,
          'major': _major,
          'year': _year,
          'avatar': _avatarIndex,
          'goal': _goalIndex,
          'calorieAlerts': _calorieAlerts,
          'share': _shareWithFriends,
          'safetyAlert': _safetyAlert,
        }),
      );
      prefs.setString(
        _gameKey,
        jsonEncode({
          'points': _points,
          'steps': _steps,
          'kcal': _kcal,
          'distance': _distanceMeters,
          'streak': _streak,
          'lastGoalDay': _lastGoalDay,
          'day': _todayKey,
          'todaySteps': _todaySteps,
          'todayKcal': _todayKcal,
          'stepPoints': _stepPoints,
          'completed': _completed.toList(),
          'badges': _badges.toList(),
          'coupons': _coupons.map((c) => c.toJson()).toList(),
          'runs': _runs,
          'routeReward': _routeRewardClaimed,
          'welcomeBonus': _welcomeBonusClaimed,
        }),
      );
    } catch (_) {
      // เขียนไม่สำเร็จ — เกมยังเล่นต่อได้ในหน่วยความจำ
    }
  }

  @override
  void dispose() {
    _stopTracking();
    super.dispose();
  }
}
