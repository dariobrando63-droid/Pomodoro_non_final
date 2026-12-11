import 'package:flutter/foundation.dart';

import '../../data/models/productivity_models.dart';
import '../../data/productivity_storage.dart';

class ProductivityController extends ChangeNotifier {
  ProductivityController({required this.storage}) : _data = storage.load();

  final ProductivityStorage storage;
  ProductivityData _data;
  Object? lastError;

  List<ActivityCategory> get categories => _data.categories;
  List<ActivityItem> get activities => _data.activities;
  List<ProductivityTarget> get targets => _data.targets;
  List<PomodoroSessionRecord> get sessions => _data.sessions;

  Future<void> addCategory(ActivityCategory category) async {
    await _save(_data.copyWith(categories: [..._data.categories, category]));
  }

  Future<void> deleteCategory(String id) async {
    await _save(_data.copyWith(categories: _data.categories.where((item) => item.id != id).toList()));
  }

  Future<void> addActivity(ActivityItem activity) async {
    await _save(_data.copyWith(activities: [activity, ..._data.activities]));
  }

  Future<void> deleteActivity(String id) async {
    await _save(_data.copyWith(activities: _data.activities.where((item) => item.id != id).toList()));
  }

  Future<void> addTarget(ProductivityTarget target) async {
    await _save(_data.copyWith(targets: [target, ..._data.targets]));
  }

  Future<void> deleteTarget(String id) async {
    await _save(_data.copyWith(targets: _data.targets.where((item) => item.id != id).toList()));
  }

  Future<void> addSession(PomodoroSessionRecord session) async {
    await _save(_data.copyWith(sessions: [session, ..._data.sessions].take(500).toList()));
  }

  int focusMinutesOn(DateTime date) {
    final key = _dateKey(date);
    return _data.sessions.where((session) {
      return _dateKey(session.startedAt) == key && session.status == SessionStatus.completed;
    }).fold<int>(0, (sum, session) => sum + session.focusSeconds ~/ 60);
  }

  int completedFocusSessionsOn(DateTime date) {
    final key = _dateKey(date);
    return _data.sessions.where((session) {
      return _dateKey(session.startedAt) == key && session.status == SessionStatus.completed && session.mode == 'focus';
    }).length;
  }

  int targetMinutesOn(DateTime date) {
    final key = _dateKey(date);
    return _data.targets.where((target) => _dateKey(target.date) == key).fold<int>(0, (sum, target) => sum + target.targetMinutes);
  }

  Future<void> _save(ProductivityData data) async {
    try {
      await storage.save(data);
      _data = data;
      lastError = null;
      notifyListeners();
    } catch (error) {
      lastError = error;
      notifyListeners();
      rethrow;
    }
  }

  String _dateKey(DateTime date) => '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
