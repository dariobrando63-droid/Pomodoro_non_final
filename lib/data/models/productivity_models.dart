enum SessionStatus { running, paused, completed, cancelled }

enum ProductivityPeriod { today, week, month }

class ActivityCategory {
  const ActivityCategory({required this.id, required this.name, required this.colorValue});

  final String id;
  final String name;
  final int colorValue;

  Map<String, dynamic> toMap() => {'id': id, 'name': name, 'colorValue': colorValue};

  static ActivityCategory? fromMap(dynamic value) {
    if (value is! Map) return null;
    final id = value['id'];
    final name = value['name'];
    final colorValue = value['colorValue'];
    if (id is! String || name is! String || colorValue is! int) return null;
    return ActivityCategory(id: id, name: name, colorValue: colorValue);
  }
}

class ActivityItem {
  const ActivityItem({
    required this.id,
    required this.title,
    required this.categoryId,
    required this.date,
    this.note = '',
  });

  final String id;
  final String title;
  final String categoryId;
  final DateTime date;
  final String note;

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'categoryId': categoryId,
    'date': date.toUtc().toIso8601String(),
    'note': note,
  };

  static ActivityItem? fromMap(dynamic value) {
    if (value is! Map) return null;
    final id = value['id'];
    final title = value['title'];
    final categoryId = value['categoryId'];
    final dateText = value['date'];
    final date = dateText is String ? DateTime.tryParse(dateText)?.toLocal() : null;
    if (id is! String || title is! String || categoryId is! String || date == null) return null;
    return ActivityItem(
      id: id,
      title: title,
      categoryId: categoryId,
      date: date,
      note: value['note'] is String ? value['note'] as String : '',
    );
  }
}

class ProductivityTarget {
  const ProductivityTarget({
    required this.id,
    required this.title,
    required this.categoryId,
    required this.targetMinutes,
    required this.date,
  });

  final String id;
  final String title;
  final String categoryId;
  final int targetMinutes;
  final DateTime date;

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'categoryId': categoryId,
    'targetMinutes': targetMinutes,
    'date': date.toUtc().toIso8601String(),
  };

  static ProductivityTarget? fromMap(dynamic value) {
    if (value is! Map) return null;
    final id = value['id'];
    final title = value['title'];
    final categoryId = value['categoryId'];
    final targetMinutes = value['targetMinutes'];
    final dateText = value['date'];
    final date = dateText is String ? DateTime.tryParse(dateText)?.toLocal() : null;
    if (id is! String || title is! String || categoryId is! String || targetMinutes is! int || date == null) return null;
    return ProductivityTarget(id: id, title: title, categoryId: categoryId, targetMinutes: targetMinutes, date: date);
  }
}

class PomodoroSessionRecord {
  const PomodoroSessionRecord({
    required this.id,
    required this.mode,
    required this.status,
    required this.startedAt,
    required this.durationSeconds,
    required this.focusSeconds,
    required this.breakSeconds,
    this.activityTitle,
  });

  final String id;
  final String mode;
  final SessionStatus status;
  final DateTime startedAt;
  final int durationSeconds;
  final int focusSeconds;
  final int breakSeconds;
  final String? activityTitle;

  Map<String, dynamic> toMap() => {
    'id': id,
    'mode': mode,
    'status': status.name,
    'startedAt': startedAt.toUtc().toIso8601String(),
    'durationSeconds': durationSeconds,
    'focusSeconds': focusSeconds,
    'breakSeconds': breakSeconds,
    'activityTitle': activityTitle,
  };

  static PomodoroSessionRecord? fromMap(dynamic value) {
    if (value is! Map) return null;
    final id = value['id'];
    final mode = value['mode'];
    final statusName = value['status'];
    final startedText = value['startedAt'];
    final duration = value['durationSeconds'];
    final focus = value['focusSeconds'];
    final breakTime = value['breakSeconds'];
    final started = startedText is String ? DateTime.tryParse(startedText)?.toLocal() : null;
    SessionStatus? status;
    for (final item in SessionStatus.values) {
      if (item.name == statusName) status = item;
    }
    if (id is! String || mode is! String || status == null || started == null || duration is! int || focus is! int || breakTime is! int) return null;
    return PomodoroSessionRecord(
      id: id,
      mode: mode,
      status: status,
      startedAt: started,
      durationSeconds: duration,
      focusSeconds: focus,
      breakSeconds: breakTime,
      activityTitle: value['activityTitle'] is String ? value['activityTitle'] as String : null,
    );
  }
}

class ProductivityData {
  const ProductivityData({this.categories = const [], this.activities = const [], this.targets = const [], this.sessions = const []});

  final List<ActivityCategory> categories;
  final List<ActivityItem> activities;
  final List<ProductivityTarget> targets;
  final List<PomodoroSessionRecord> sessions;

  ProductivityData copyWith({List<ActivityCategory>? categories, List<ActivityItem>? activities, List<ProductivityTarget>? targets, List<PomodoroSessionRecord>? sessions}) => ProductivityData(
    categories: categories ?? this.categories,
    activities: activities ?? this.activities,
    targets: targets ?? this.targets,
    sessions: sessions ?? this.sessions,
  );
}
