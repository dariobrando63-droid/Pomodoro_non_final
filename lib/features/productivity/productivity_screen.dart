import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../data/models/productivity_models.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/focus_panel.dart';
import '../../data/models/pomodoro_models.dart';
import '../timer/pomodoro_controller.dart';
import '../timer/settings_sheet.dart';
import '../timer/timer_screen.dart';
import 'productivity_controller.dart';

class ProductivityShell extends StatefulWidget {
  const ProductivityShell({
    required this.productivity,
    required this.timer,
    this.accountName,
    this.onProfile,
    this.onLogout,
    super.key,
  });

  final ProductivityController productivity;
  final PomodoroController timer;
  final String? accountName;
  final VoidCallback? onProfile;
  final VoidCallback? onLogout;

  @override
  State<ProductivityShell> createState() => _ProductivityShellState();
}

class _ProductivityShellState extends State<ProductivityShell> {
  int _index = 0;
  int _lastCompletionEvents = 0;
  bool _cancelRecorded = false;

  @override
  void initState() {
    super.initState();
    _lastCompletionEvents = widget.timer.sessionCompletionEvents;
    widget.timer.addListener(_onTimerChanged);
  }

  void _onTimerChanged() {
    if (widget.timer.sessionCompletionEvents > _lastCompletionEvents) {
      _lastCompletionEvents = widget.timer.sessionCompletionEvents;
      final mode = widget.timer.lastCompletedMode;
      if (mode != null) {
        final seconds = widget.timer.settings.secondsFor(mode);
        widget.productivity.addSession(
          PomodoroSessionRecord(
            id: 's${DateTime.now().microsecondsSinceEpoch}',
            mode: mode.name,
            status: SessionStatus.completed,
            startedAt: DateTime.now().subtract(Duration(seconds: seconds)),
            durationSeconds: seconds,
            focusSeconds: mode.name == 'focus' ? seconds : 0,
            breakSeconds: mode.name == 'focus' ? 0 : seconds,
          ),
        );
      }
    }
    if (widget.timer.timer.status == TimerStatus.cancelled &&
        !_cancelRecorded) {
      _cancelRecorded = true;
      final mode = widget.timer.timer.mode;
      widget.productivity.addSession(
        PomodoroSessionRecord(
          id: 's${DateTime.now().microsecondsSinceEpoch}',
          mode: mode.name,
          status: SessionStatus.cancelled,
          startedAt: DateTime.now(),
          durationSeconds: widget.timer.timer.durationSeconds,
          focusSeconds: mode == PomodoroMode.focus
              ? widget.timer.timer.durationSeconds
              : 0,
          breakSeconds: mode == PomodoroMode.focus
              ? 0
              : widget.timer.timer.durationSeconds,
        ),
      );
    } else if (widget.timer.timer.status != TimerStatus.cancelled) {
      _cancelRecorded = false;
    }
  }

  @override
  void dispose() {
    widget.timer.removeListener(_onTimerChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          DashboardScreen(
            productivity: widget.productivity,
            timer: widget.timer,
            accountName: widget.accountName,
            onProfile: widget.onProfile,
            onLogout: widget.onLogout,
            onOpenTimer: () => setState(() => _index = 1),
          ),
          TimerScreen(
            controller: widget.timer,
            accountName: widget.accountName,
            onProfile: widget.onProfile,
            onLogout: widget.onLogout,
          ),
          ActivitiesScreen(productivity: widget.productivity),
          HistoryScreen(productivity: widget.productivity, timer: widget.timer),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Ringkasan',
          ),
          NavigationDestination(
            icon: Icon(Icons.timer_outlined),
            selectedIcon: Icon(Icons.timer),
            label: 'Timer',
          ),
          NavigationDestination(
            icon: Icon(Icons.category_outlined),
            selectedIcon: Icon(Icons.category),
            label: 'Aktivitas',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_rounded),
            selectedIcon: Icon(Icons.history),
            label: 'Riwayat',
          ),
        ],
      ),
    );
  }
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    required this.productivity,
    required this.timer,
    this.accountName,
    this.onProfile,
    this.onLogout,
    this.onOpenTimer,
    super.key,
  });

  final ProductivityController productivity;
  final PomodoroController timer;
  final String? accountName;
  final VoidCallback? onProfile;
  final VoidCallback? onLogout;
  final VoidCallback? onOpenTimer;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ringkasan'),
        actions: [
          IconButton(
            onPressed: () async => showModalBottomSheet<bool>(
              context: context,
              isScrollControlled: true,
              showDragHandle: true,
              builder: (_) => SettingsSheet(controller: timer),
            ),
            tooltip: 'Pengaturan',
            icon: const Icon(Icons.tune_rounded),
          ),
          if (onProfile != null)
            IconButton(
              onPressed: onProfile,
              tooltip: 'Profil',
              icon: const Icon(Icons.account_circle_outlined),
            ),
          if (onLogout != null)
            IconButton(
              onPressed: onLogout,
              tooltip: 'Keluar',
              icon: const Icon(Icons.logout_rounded),
            ),
        ],
      ),
      body: AnimatedBuilder(
        animation: productivity,
        builder: (context, _) {
          final now = DateTime.now();
          final focusMinutes = productivity.focusMinutesOn(now);
          final focusCount = productivity.completedFocusSessionsOn(now);
          final targetMinutes = productivity.targetMinutesOn(now);
          final progress = targetMinutes <= 0
              ? 0.0
              : (focusMinutes / targetMinutes).clamp(0.0, 1.0).toDouble();
          final theme = Theme.of(context);
          const months = [
            'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
            'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
          ];
          final dateLabel = '${now.day} ${months[now.month - 1]} ${now.year}';
          return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Text(dateLabel, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 4),
            Text('Fokus hari ini', style: theme.textTheme.headlineLarge),
            const SizedBox(height: 14),
            FocusPanel(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TARGET HARIAN',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: FocusPanel.ink,
                        letterSpacing: 1.3,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$focusMinutes menit',
                      style: theme.textTheme.displayLarge?.copyWith(
                        color: FocusPanel.ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Target $targetMinutes menit · ${(progress * 100).round()}%',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: FocusPanel.softInk,
                      ),
                    ),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: progress,
                      minHeight: 7,
                      borderRadius: BorderRadius.circular(8),
                      color: FocusPanel.ink,
                      backgroundColor: const Color(0x55FFFFFF),
                      semanticsLabel: 'Progres target harian',
                    ),
                    if (onOpenTimer != null) ...[
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: FocusPanel.ink,
                          foregroundColor: const Color(0xFF9E2A22),
                          minimumSize: const Size(48, 48),
                        ),
                        onPressed: onOpenTimer,
                        icon: const Icon(Icons.timer_outlined),
                        label: const Text('Buka timer'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            _MetricCard(
              icon: Icons.center_focus_strong,
              label: 'Sesi fokus selesai hari ini',
              value: '$focusCount',
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Kategori',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _openCategoryAdmin(context),
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Kelola'),
                ),
              ],
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: productivity.categories
                  .map(
                    (category) => Chip(
                      label: Text(category.name),
                      avatar: CircleAvatar(
                        backgroundColor: Color(category.colorValue),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 18),
            Text(
              'Aktivitas terbaru',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            if (productivity.activities.isEmpty)
              const AppCard(
                child: Text(
                  'Belum ada aktivitas. Tambahkan dari tab Aktivitas.',
                ),
              ),
            ...productivity.activities
                .take(3)
                .map(
                  (activity) => _ActivityTile(
                    activity: activity,
                    categoryName: _categoryName(
                      productivity,
                      activity.categoryId,
                    ),
                    onTap: () => _showActivityDetail(context, activity),
                  ),
                ),
          ],
          );
        },
      ),
    );
  }

  String _categoryName(ProductivityController controller, String id) {
    for (final category in controller.categories) {
      if (category.id == id) return category.name;
    }
    return 'Tanpa kategori';
  }

  Future<void> _openCategoryAdmin(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => CategoryAdminSheet(productivity: productivity),
    );
  }

  void _showActivityDetail(BuildContext context, ActivityItem activity) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              activity.title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(_categoryName(productivity, activity.categoryId)),
            const SizedBox(height: 8),
            Text(
              '${activity.date.day}/${activity.date.month}/${activity.date.year}',
            ),
            if (activity.note.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(activity.note),
            ],
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppTheme.focus),
        const SizedBox(height: 10),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    ),
  );
}

class ActivitiesScreen extends StatefulWidget {
  const ActivitiesScreen({required this.productivity, super.key});
  final ProductivityController productivity;

  @override
  State<ActivitiesScreen> createState() => _ActivitiesScreenState();
}

class _ActivitiesScreenState extends State<ActivitiesScreen> {
  final _search = TextEditingController();
  String _categoryId = 'all';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.productivity,
      builder: (context, _) {
        final query = _search.text.toLowerCase();
        final items = widget.productivity.activities
            .where(
              (item) =>
                  (_categoryId == 'all' || item.categoryId == _categoryId) &&
                  (query.isEmpty || item.title.toLowerCase().contains(query)),
            )
            .toList();
        return Scaffold(
          appBar: AppBar(title: const Text('Aktivitas & target')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'Cari aktivitas',
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _categoryId,
                decoration: const InputDecoration(labelText: 'Kategori'),
                items: [
                  const DropdownMenuItem(
                    value: 'all',
                    child: Text('Semua kategori'),
                  ),
                  ...widget.productivity.categories.map(
                    (category) => DropdownMenuItem(
                      value: category.id,
                      child: Text(category.name),
                    ),
                  ),
                ],
                onChanged: (value) =>
                    setState(() => _categoryId = value ?? 'all'),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Text(
                    'Daftar aktivitas',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const Spacer(),
                  FilledButton.icon(
                    onPressed: () => _addActivity(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Tambah'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (items.isEmpty)
                const AppCard(child: Text('Tidak ada aktivitas yang cocok.')),
              ...items.map(
                (activity) => _ActivityTile(
                  activity: activity,
                  categoryName: _categoryName(activity.categoryId),
                  onTap: () => _showDetail(context, activity),
                  onDelete: () =>
                      widget.productivity.deleteActivity(activity.id),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Text(
                    'Target produktivitas',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const Spacer(),
                  OutlinedButton.icon(
                    onPressed: () => _addTarget(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Target'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...widget.productivity.targets
                  .take(20)
                  .map(
                    (target) => AppCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(target.title),
                        subtitle: Text(
                          '${_categoryName(target.categoryId)} · ${target.targetMinutes} menit',
                        ),
                        trailing: IconButton(
                          onPressed: () =>
                              widget.productivity.deleteTarget(target.id),
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ),
                    ),
                  ),
            ],
          ),
        );
      },
    );
  }

  String _categoryName(String id) {
    for (final category in widget.productivity.categories) {
      if (category.id == id) return category.name;
    }
    return 'Tanpa kategori';
  }

  Future<void> _addActivity(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ActivityForm(productivity: widget.productivity),
    );
  }

  Future<void> _addTarget(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => TargetForm(productivity: widget.productivity),
    );
  }

  void _showDetail(BuildContext context, ActivityItem activity) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              activity.title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 10),
            Text(_categoryName(activity.categoryId)),
            Text(
              '${activity.date.day}/${activity.date.month}/${activity.date.year}',
            ),
            if (activity.note.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(activity.note),
            ],
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({
    required this.activity,
    required this.categoryName,
    required this.onTap,
    this.onDelete,
  });
  final ActivityItem activity;
  final String categoryName;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    child: ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: onTap,
      leading: const CircleAvatar(child: Icon(Icons.auto_awesome_outlined)),
      title: Text(activity.title),
      subtitle: Text(
        '$categoryName · ${activity.date.day}/${activity.date.month}/${activity.date.year}',
      ),
      trailing: onDelete == null
          ? const Icon(Icons.chevron_right)
          : IconButton(
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline),
            ),
    ),
  );
}

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({
    required this.productivity,
    required this.timer,
    super.key,
  });
  final ProductivityController productivity;
  final PomodoroController timer;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: productivity,
      builder: (context, _) {
        final sessions = productivity.sessions;
        final focusSeconds = sessions.fold<int>(
          0,
          (sum, session) =>
              sum +
              (session.status == SessionStatus.completed
                  ? session.focusSeconds
                  : 0),
        );
        final completed = sessions
            .where((session) => session.status == SessionStatus.completed)
            .length;
        return Scaffold(
          appBar: AppBar(title: const Text('Riwayat & statistik')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Row(
                children: [
                  Expanded(
                    child: _MetricCard(
                      icon: Icons.check_circle_outline,
                      label: 'Sesi selesai',
                      value: '$completed',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MetricCard(
                      icon: Icons.timer_outlined,
                      label: 'Total fokus',
                      value: '${(focusSeconds / 60).round()} m',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                'Riwayat sesi',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              if (sessions.isEmpty)
                const AppCard(child: Text('Belum ada riwayat sesi.')),
              ...sessions
                  .take(100)
                  .map(
                    (session) => AppCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          child: Icon(
                            session.status == SessionStatus.completed
                                ? Icons.check_rounded
                                : Icons.close_rounded,
                          ),
                        ),
                        title: Text(_statusLabel(session.status)),
                        subtitle: Text(
                          '${session.mode == 'focus' ? 'Fokus' : 'Istirahat'} · '
                          '${session.startedAt.day}/${session.startedAt.month}/${session.startedAt.year} · '
                          '${session.durationSeconds ~/ 60} menit',
                        ),
                        trailing: Text('${session.focusSeconds ~/ 60} m fokus'),
                      ),
                    ),
                  ),
            ],
          ),
        );
      },
    );
  }

  String _statusLabel(SessionStatus status) => switch (status) {
    SessionStatus.running => 'Berjalan',
    SessionStatus.paused => 'Dijeda',
    SessionStatus.completed => 'Selesai',
    SessionStatus.cancelled => 'Dibatalkan',
  };
}

class CategoryAdminSheet extends StatefulWidget {
  const CategoryAdminSheet({required this.productivity, super.key});
  final ProductivityController productivity;

  @override
  State<CategoryAdminSheet> createState() => _CategoryAdminSheetState();
}

class _CategoryAdminSheetState extends State<CategoryAdminSheet> {
  final _name = TextEditingController();
  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.productivity,
    builder: (context, _) => Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Kelola kategori',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          ...widget.productivity.categories.map(
            (category) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: Color(category.colorValue),
              ),
              title: Text(category.name),
              trailing: IconButton(
                onPressed: () =>
                    widget.productivity.deleteCategory(category.id),
                icon: const Icon(Icons.delete_outline),
              ),
            ),
          ),
          TextField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Nama kategori baru'),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () async {
              if (_name.text.trim().isEmpty) return;
              await widget.productivity.addCategory(
                ActivityCategory(
                  id: 'c${DateTime.now().microsecondsSinceEpoch}',
                  name: _name.text.trim(),
                  colorValue: AppTheme.focus.toARGB32(),
                ),
              );
              _name.clear();
            },
            child: const Text('Tambah kategori'),
          ),
        ],
      ),
    ),
  );
}

class ActivityForm extends StatefulWidget {
  const ActivityForm({required this.productivity, super.key});
  final ProductivityController productivity;
  @override
  State<ActivityForm> createState() => _ActivityFormState();
}

class _ActivityFormState extends State<ActivityForm> {
  final _title = TextEditingController();
  final _note = TextEditingController();
  String? _categoryId;
  DateTime _date = DateTime.now();
  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      20,
      0,
      20,
      20 + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Tambah aktivitas',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _title,
            decoration: const InputDecoration(labelText: 'Nama aktivitas'),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _categoryId,
            decoration: const InputDecoration(labelText: 'Kategori'),
            items: widget.productivity.categories
                .map(
                  (category) => DropdownMenuItem(
                    value: category.id,
                    child: Text(category.name),
                  ),
                )
                .toList(),
            onChanged: (value) => setState(() => _categoryId = value),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () async {
              final selected = await showDatePicker(
                context: context,
                initialDate: _date,
                firstDate: DateTime(2020),
                lastDate: DateTime(2100),
              );
              if (selected != null) setState(() => _date = selected);
            },
            icon: const Icon(Icons.calendar_today),
            label: Text('${_date.day}/${_date.month}/${_date.year}'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _note,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Catatan'),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () async {
              if (_title.text.trim().isEmpty || _categoryId == null) return;
              await widget.productivity.addActivity(
                ActivityItem(
                  id: 'a${DateTime.now().microsecondsSinceEpoch}',
                  title: _title.text.trim(),
                  categoryId: _categoryId!,
                  date: _date,
                  note: _note.text.trim(),
                ),
              );
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Simpan aktivitas'),
          ),
        ],
      ),
    ),
  );
}

class TargetForm extends StatefulWidget {
  const TargetForm({required this.productivity, super.key});
  final ProductivityController productivity;
  @override
  State<TargetForm> createState() => _TargetFormState();
}

class _TargetFormState extends State<TargetForm> {
  final _title = TextEditingController();
  final _minutes = TextEditingController(text: '60');
  String? _categoryId;
  DateTime _date = DateTime.now();
  @override
  void dispose() {
    _title.dispose();
    _minutes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      20,
      0,
      20,
      20 + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Tambah target',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _title,
            decoration: const InputDecoration(labelText: 'Nama target'),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _categoryId,
            decoration: const InputDecoration(labelText: 'Kategori'),
            items: widget.productivity.categories
                .map(
                  (category) => DropdownMenuItem(
                    value: category.id,
                    child: Text(category.name),
                  ),
                )
                .toList(),
            onChanged: (value) => setState(() => _categoryId = value),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _minutes,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Target menit'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () async {
              final selected = await showDatePicker(
                context: context,
                initialDate: _date,
                firstDate: DateTime(2020),
                lastDate: DateTime(2100),
              );
              if (selected != null) setState(() => _date = selected);
            },
            icon: const Icon(Icons.calendar_today),
            label: Text('${_date.day}/${_date.month}/${_date.year}'),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () async {
              final minutes = int.tryParse(_minutes.text);
              if (_title.text.trim().isEmpty ||
                  _categoryId == null ||
                  minutes == null ||
                  minutes < 1) {
                return;
              }
              await widget.productivity.addTarget(
                ProductivityTarget(
                  id: 't${DateTime.now().microsecondsSinceEpoch}',
                  title: _title.text.trim(),
                  categoryId: _categoryId!,
                  targetMinutes: minutes,
                  date: _date,
                ),
              );
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Simpan target'),
          ),
        ],
      ),
    ),
  );
}
