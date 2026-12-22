import 'dart:ui';

/// ตัวแบบข้อมูลของ `assets/config/app_config.json`
///
/// อ่านค่าแบบไม่ throw: ถ้าคีย์ใดหายไปจะใช้ค่า default เพื่อให้ผู้ดูแล
/// แก้ไฟล์ config ด้วยมือได้โดยไม่ทำให้แอปพัง
class AppConfig {
  final AppSettings app;
  final List<Faculty> faculties;
  final List<DailyGoal> goals;
  final List<AvatarPreset> avatars;
  final List<TutorialStep> tutorial;
  final List<Checkpoint> checkpoints;
  final List<ShopItem> shop;
  final List<BadgeDef> badges;
  final List<LeaderboardGroup> leaderboard;

  const AppConfig({
    required this.app,
    required this.faculties,
    required this.goals,
    required this.avatars,
    required this.tutorial,
    required this.checkpoints,
    required this.shop,
    required this.badges,
    required this.leaderboard,
  });

  factory AppConfig.fromJson(Map<String, dynamic> json) {
    final checkpoints = _list(json['checkpoints'])
        .map(Checkpoint.fromJson)
        .where((c) => c.id.isNotEmpty)
        .toList()
      ..sort((a, b) => a.no.compareTo(b.no));

    var goals = _list(json['goals']).map(DailyGoal.fromJson).toList();
    if (goals.isEmpty) {
      goals = const [
        DailyGoal(steps: 2000, kcal: 100, title: 'เริ่มต้นเบา ๆ', subtitle: '2,000 ก้าว · 100 kcal'),
        DailyGoal(steps: 5000, kcal: 250, title: 'สม่ำเสมอ', subtitle: '5,000 ก้าว · 250 kcal'),
        DailyGoal(steps: 8000, kcal: 400, title: 'แนะนำ', subtitle: '8,000 ก้าว · 400 kcal', recommended: true),
      ];
    }

    var avatars = _list(json['avatars']).map(AvatarPreset.fromJson).toList();
    if (avatars.isEmpty) {
      avatars = const [
        AvatarPreset(
          id: 'student_blue',
          label: 'ชุดนิสิตน้ำเงิน',
          skin: Color(0xFFF2C49B),
          hair: Color(0xFF2F231C),
          style: 'short',
          shirt: Color(0xFF1F5FBF),
          pants: Color(0xFF16294A),
          shoes: Color(0xFFF2F5F9),
          backpack: Color(0xFFF7B733),
        ),
      ];
    }

    return AppConfig(
      app: AppSettings.fromJson(_obj(json['app'])),
      faculties: _list(json['faculties']).map(Faculty.fromJson).toList(),
      goals: goals,
      avatars: avatars,
      tutorial: _list(json['tutorial']).map(TutorialStep.fromJson).toList(),
      checkpoints: checkpoints,
      shop: _list(json['shop']).map(ShopItem.fromJson).toList(),
      badges: _list(json['badges']).map(BadgeDef.fromJson).toList(),
      leaderboard: _list(json['leaderboard']).map(LeaderboardGroup.fromJson).toList(),
    );
  }

  Checkpoint? checkpointById(String id) {
    for (final c in checkpoints) {
      if (c.id == id) return c;
    }
    return null;
  }

  DailyGoal goalAt(int index) =>
      goals.isEmpty ? const DailyGoal(steps: 5000, kcal: 250, title: 'สม่ำเสมอ', subtitle: '') : goals[index.clamp(0, goals.length - 1)];

  AvatarPreset avatarAt(int index) =>
      avatars.isEmpty ? AppConfig.fallbackAvatar : avatars[index.clamp(0, avatars.length - 1)];

  static const fallbackAvatar = AvatarPreset(
    id: 'runner',
    label: 'นักวิ่ง',
    skin: Color(0xFFF2C49B),
    hair: Color(0xFF2F231C),
    style: 'short',
    shirt: Color(0xFF1F5FBF),
    pants: Color(0xFF16294A),
    shoes: Color(0xFFF2F5F9),
    backpack: Color(0xFFF7B733),
  );
}

class AppSettings {
  final String name;
  final String campus;
  final String tagline;
  final String robloxNote;
  final String version;

  const AppSettings({
    required this.name,
    required this.campus,
    required this.tagline,
    required this.robloxNote,
    required this.version,
  });

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      name: _str(json['name'], 'TSU RunBlox'),
      campus: _str(json['campus'], 'มหาวิทยาลัยทักษิณ วิทยาเขตพัทลุง'),
      tagline: _str(json['tagline'], 'วิ่ง-เดิน เก็บแต้ม ลุ้นรางวัล'),
      robloxNote: _str(json['robloxNote'], ''),
      version: _str(json['version'], '1.0.0'),
    );
  }
}

class Faculty {
  final String name;
  final List<String> majors;

  const Faculty({required this.name, required this.majors});

  factory Faculty.fromJson(Map<String, dynamic> json) {
    return Faculty(
      name: _str(json['name'], ''),
      majors: _strings(json['majors']),
    );
  }
}

class DailyGoal {
  final int steps;
  final int kcal;
  final String title;
  final String subtitle;
  final bool recommended;

  const DailyGoal({
    required this.steps,
    required this.kcal,
    required this.title,
    required this.subtitle,
    this.recommended = false,
  });

  factory DailyGoal.fromJson(Map<String, dynamic> json) {
    return DailyGoal(
      steps: _num(json['steps'], 5000).round(),
      kcal: _num(json['kcal'], 250).round(),
      title: _str(json['title'], ''),
      subtitle: _str(json['subtitle'], ''),
      recommended: json['recommended'] as bool? ?? false,
    );
  }
}

class AvatarPreset {
  final String id;
  final String label;
  final Color skin;
  final Color hair;

  /// short | bob | buzz | prof
  final String style;
  final Color shirt;
  final Color pants;
  final Color shoes;
  final Color backpack;

  const AvatarPreset({
    required this.id,
    required this.label,
    required this.skin,
    required this.hair,
    required this.style,
    required this.shirt,
    required this.pants,
    required this.shoes,
    required this.backpack,
  });

  factory AvatarPreset.fromJson(Map<String, dynamic> json) {
    return AvatarPreset(
      id: _str(json['id'], 'runner'),
      label: _str(json['label'], 'นักวิ่ง'),
      skin: _parseHexColor(_str(json['skin'], '#F2C49B')),
      hair: _parseHexColor(_str(json['hair'], '#2F231C')),
      style: _str(json['style'], 'short'),
      shirt: _parseHexColor(_str(json['shirt'], '#1F5FBF')),
      pants: _parseHexColor(_str(json['pants'], '#16294A')),
      shoes: _parseHexColor(_str(json['shoes'], '#F2F5F9')),
      backpack: _parseHexColor(_str(json['backpack'], '#F7B733')),
    );
  }
}

class TutorialStep {
  /// map | quiz | shop
  final String icon;
  final String title;
  final String detail;

  const TutorialStep({required this.icon, required this.title, required this.detail});

  factory TutorialStep.fromJson(Map<String, dynamic> json) {
    return TutorialStep(
      icon: _str(json['icon'], 'map'),
      title: _str(json['title'], ''),
      detail: _str(json['detail'], ''),
    );
  }
}

class Checkpoint {
  final String id;
  final int no;
  final String name;
  final String detail;

  /// ตำแหน่งบนแผนที่แบบสัดส่วน 0–1
  final double x;
  final double y;

  /// แคลอรีสะสมขั้นต่ำที่ทำให้ฐานนี้ปลดล็อก
  final int kcalRequired;
  final int points;
  final QuizQuestion? quiz;

  const Checkpoint({
    required this.id,
    required this.no,
    required this.name,
    required this.detail,
    required this.x,
    required this.y,
    required this.kcalRequired,
    required this.points,
    required this.quiz,
  });

  factory Checkpoint.fromJson(Map<String, dynamic> json) {
    return Checkpoint(
      id: _str(json['id'], ''),
      no: _num(json['no'], 1).round(),
      name: _str(json['name'], 'ฐานกิจกรรม'),
      detail: _str(json['detail'], ''),
      x: _num(json['x'], .5).clamp(0.0, 1.0),
      y: _num(json['y'], .5).clamp(0.0, 1.0),
      kcalRequired: _num(json['kcalRequired'], 100).round(),
      points: _num(json['points'], 50).round(),
      quiz: json['quiz'] is Map<String, dynamic> ? QuizQuestion.fromJson(_obj(json['quiz'])) : null,
    );
  }
}

class QuizQuestion {
  final String question;
  final List<String> choices;
  final int answer;
  final String explain;

  const QuizQuestion({
    required this.question,
    required this.choices,
    required this.answer,
    required this.explain,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    return QuizQuestion(
      question: _str(json['question'], ''),
      choices: _strings(json['choices']),
      answer: _num(json['answer'], 0).round(),
      explain: _str(json['explain'], ''),
    );
  }
}

class ShopItem {
  final String id;
  final String name;
  final String detail;
  final int cost;
  final String emoji;
  final Color color;

  const ShopItem({
    required this.id,
    required this.name,
    required this.detail,
    required this.cost,
    required this.emoji,
    required this.color,
  });

  factory ShopItem.fromJson(Map<String, dynamic> json) {
    return ShopItem(
      id: _str(json['id'], ''),
      name: _str(json['name'], 'ของรางวัล'),
      detail: _str(json['detail'], ''),
      cost: _num(json['cost'], 100).round(),
      emoji: _str(json['emoji'], '🎁'),
      color: _parseHexColor(_str(json['color'], '#F7B733')),
    );
  }
}

class BadgeDef {
  final String id;
  final String name;
  final String detail;

  /// run | flame | compass | map | fire | quiz
  final String icon;

  const BadgeDef({required this.id, required this.name, required this.detail, required this.icon});

  factory BadgeDef.fromJson(Map<String, dynamic> json) {
    return BadgeDef(
      id: _str(json['id'], ''),
      name: _str(json['name'], 'เหรียญ'),
      detail: _str(json['detail'], ''),
      icon: _str(json['icon'], 'run'),
    );
  }
}

class LeaderboardGroup {
  final String id;
  final String label;
  final List<LeaderboardEntry> entries;

  const LeaderboardGroup({required this.id, required this.label, required this.entries});

  factory LeaderboardGroup.fromJson(Map<String, dynamic> json) {
    return LeaderboardGroup(
      id: _str(json['id'], ''),
      label: _str(json['label'], 'อันดับ'),
      entries: _list(json['entries']).map(LeaderboardEntry.fromJson).toList(),
    );
  }
}

class LeaderboardEntry {
  final String name;
  final String year;
  final String faculty;
  final int points;
  final int kcal;
  final bool isUser;

  const LeaderboardEntry({
    required this.name,
    required this.year,
    required this.faculty,
    required this.points,
    required this.kcal,
    this.isUser = false,
  });

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      name: _str(json['name'], 'นักวิ่ง'),
      year: _str(json['year'], ''),
      faculty: _str(json['faculty'], ''),
      points: _num(json['points'], 0).round(),
      kcal: _num(json['kcal'], 0).round(),
    );
  }
}

// ---------- ตัวช่วยอ่าน JSON แบบไม่ throw ----------
Map<String, dynamic> _obj(Object? value) =>
    value is Map<String, dynamic> ? value : const <String, dynamic>{};

List<Map<String, dynamic>> _list(Object? value) =>
    value is List ? value.whereType<Map<String, dynamic>>().toList() : const <Map<String, dynamic>>[];

List<String> _strings(Object? value) =>
    value is List ? value.whereType<String>().toList() : const <String>[];

String _str(Object? value, String fallback) =>
    value is String && value.isNotEmpty ? value : fallback;

double _num(Object? value, double fallback) => value is num ? value.toDouble() : fallback;

Color _parseHexColor(String hex) {
  var value = hex.replaceFirst('#', '');
  if (value.length == 6) value = 'FF$value';
  return Color(int.tryParse(value, radix: 16) ?? 0xFF0D47A1);
}
