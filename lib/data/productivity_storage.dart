import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/productivity_models.dart';

class ProductivityStorage {
  ProductivityStorage(this.preferences, {required this.accountId});

  final SharedPreferences preferences;
  final String accountId;
  String get _key => 'productivity_${accountId}_v1';

  ProductivityData load() {
    final raw = preferences.getString(_key);
    if (raw == null) return _defaults();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return _defaults();
      final categories = _list(decoded['categories'], ActivityCategory.fromMap);
      final activities = _list(decoded['activities'], ActivityItem.fromMap);
      final targets = _list(decoded['targets'], ProductivityTarget.fromMap);
      final sessions = _list(decoded['sessions'], PomodoroSessionRecord.fromMap);
      return ProductivityData(categories: categories, activities: activities, targets: targets, sessions: sessions);
    } catch (_) {
      return _defaults();
    }
  }

  Future<void> save(ProductivityData data) async {
    final saved = await preferences.setString(_key, jsonEncode({
      'categories': data.categories.map((item) => item.toMap()).toList(),
      'activities': data.activities.map((item) => item.toMap()).toList(),
      'targets': data.targets.map((item) => item.toMap()).toList(),
      'sessions': data.sessions.map((item) => item.toMap()).toList(),
    }));
    if (!saved) throw PlatformException(code: 'PREFERENCES_WRITE_FAILED', message: 'Penyimpanan lokal menolak perubahan.');
  }

  List<T> _list<T>(dynamic value, T? Function(dynamic) parser) {
    if (value is! List) return [];
    return value.map<T?>(parser).whereType<T>().toList();
  }

  ProductivityData _defaults() => const ProductivityData(categories: [
    ActivityCategory(id: 'learn', name: 'Belajar', colorValue: 0xFFC8372D),
    ActivityCategory(id: 'task', name: 'Mengerjakan tugas', colorValue: 0xFF55785B),
    ActivityCategory(id: 'read', name: 'Membaca', colorValue: 0xFF496B85),
    ActivityCategory(id: 'work', name: 'Bekerja', colorValue: 0xFF8A5A44),
  ]);
}
