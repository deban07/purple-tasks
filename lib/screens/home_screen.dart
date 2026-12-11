import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../models/task.dart';
import '../services/alarm_service.dart';
import '../services/task_storage.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/date_strip.dart';
import '../widgets/progress_ring.dart';
import '../widgets/task_card.dart';
import 'add_task_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _storage = TaskStorage();
  final _alarms = AlarmService.instance;

  List<Task> _tasks = [];
  bool _loading = true;
  late DateTime _selected;
  DateTime _now = DateTime.now();
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    final n = DateTime.now();
    _selected = DateTime(n.year, n.month, n.day);
    _load();
    // Refresh "Now" / "Over" labels every 30 seconds.
    _ticker = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _alarms.requestPermissions();
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final tasks = await _storage.load();
    if (!mounted) return;
    setState(() {
      _tasks = tasks;
      _loading = false;
    });
  }

  List<Task> get _dayTasks {
    final list = _tasks.where((t) => t.isOn(_selected)).toList();
    list.sort((a, b) => a.startMinutes.compareTo(b.startMinutes));
    return list;
  }

  void _toast(String message, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), action: action));
  }

  Future<void> _openAdd() async {
    final draft = await Navigator.of(context).push<Task>(
      PageRouteBuilder<Task>(
        transitionDuration: const Duration(milliseconds: 450),
        reverseTransitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (_, __, ___) => AddTaskScreen(initialDate: _selected),
        transitionsBuilder: (_, anim, __, child) {
          final curved =
              CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.08),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
    if (draft == null) return;

    final task = draft.copyWith(id: await _storage.nextId());
    if (!mounted) return;
    setState(() {
      _tasks = [..._tasks, task];
      _selected = task.day;
    });
    await _storage.save(_tasks);

    final set = await _alarms.scheduleTask(task);
    if (!mounted) return;
    if (set == 2) {
      _toast('Alarms set for ${formatMinutes(task.startMinutes)} '
          'and ${formatMinutes(task.endMinutes)}');
    } else if (set == 1) {
      _toast('Start time has passed. Alarm set for '
          '${formatMinutes(task.endMinutes)} only');
    } else {
      _toast('Task saved. Its time has already passed, so no alarm was set');
    }
  }

  Future<void> _toggle(Task task) async {
    final updated = task.copyWith(done: !task.done);
    setState(() {
      _tasks = [
        for (final t in _tasks) t.id == task.id ? updated : t,
      ];
    });
    await _storage.save(_tasks);
    if (updated.done) {
      await _alarms.cancelTask(updated);
    } else {
      await _alarms.scheduleTask(updated);
    }
  }

  Future<void> _delete(Task task) async {
    setState(() => _tasks = _tasks.where((t) => t.id != task.id).toList());
    await _storage.save(_tasks);
    await _alarms.cancelTask(task);
    if (!mounted) return;
    _toast(
      'Task deleted',
      action: SnackBarAction(
        label: 'UNDO',
        onPressed: () async {
          setState(() => _tasks = [..._tasks, task]);
          await _storage.save(_tasks);
          await _alarms.scheduleTask(task);
        },
      ),
    );
  }

  String get _greeting {
    final h = _now.hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final dayTasks = _dayTasks;
    final doneCount = dayTasks.where((t) => t.done).length;
    final progress = dayTasks.isEmpty ? 0.0 : doneCount / dayTasks.length;

    return Scaffold(
      floatingActionButton: GradientFab(onTap: _openAdd),
      body: GlowBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _greeting,
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 4),
                          ShaderMask(
                            shaderCallback: (rect) =>
                                AppColors.gradient.createShader(rect),
                            child: const Text(
                              'Your tasks',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            dayTasks.isEmpty
                                ? formatDate(_selected)
                                : '${formatDate(_selected)}  ·  '
                                    '$doneCount of ${dayTasks.length} done',
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 13.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ProgressRing(progress: progress),
                  ],
                ),
              )
                  .animate()
                  .fadeIn(duration: 500.ms)
                  .slideY(begin: -0.2, end: 0, curve: Curves.easeOutCubic),
              DateStrip(
                selected: _selected,
                onSelect: (d) => setState(() => _selected = d),
                hasTasks: (d) => _tasks.any((t) => t.isOn(d)),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: _loading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.purple,
                        ),
                      )
                    : AnimatedSwitcher(
                        duration: const Duration(milliseconds: 350),
                        child: dayTasks.isEmpty
                            ? KeyedSubtree(
                                key: ValueKey('empty-$_selected'),
                                child: const EmptyState(),
                              )
                            : ListView.builder(
                                key: ValueKey('list-$_selected'),
                                padding:
                                    const EdgeInsets.fromLTRB(20, 0, 20, 120),
                                itemCount: dayTasks.length,
                                itemBuilder: (context, i) {
                                  final task = dayTasks[i];
                                  return Dismissible(
                                    key: ValueKey('task-${task.id}'),
                                    direction: DismissDirection.endToStart,
                                    onDismissed: (_) => _delete(task),
                                    background: const _DeleteBackground(),
                                    child: TaskCard(
                                      task: task,
                                      now: _now,
                                      onToggle: () => _toggle(task),
                                    ),
                                  )
                                      .animate(delay: (70 * i).ms)
                                      .fadeIn(duration: 380.ms)
                                      .slideX(
                                        begin: 0.15,
                                        end: 0,
                                        curve: Curves.easeOutCubic,
                                      );
                                },
                              ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.only(right: 24),
      alignment: Alignment.centerRight,
      decoration: BoxDecoration(
        color: AppColors.danger.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(22),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Delete',
            style: TextStyle(
              color: AppColors.danger,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(width: 8),
          Icon(Icons.delete_rounded, color: AppColors.danger),
        ],
      ),
    );
  }
}
