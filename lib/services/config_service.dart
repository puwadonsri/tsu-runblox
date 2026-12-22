import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/app_config.dart';

/// โหลด `assets/config/app_config.json` ครั้งเดียวแล้วแคชไว้
class ConfigService {
  static AppConfig? _cache;

  static Future<AppConfig> load({bool force = false}) async {
    final cached = _cache;
    if (cached != null && !force) return cached;
    final raw = await rootBundle.loadString('assets/config/app_config.json');
    final config = AppConfig.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    _cache = config;
    return config;
  }
}
