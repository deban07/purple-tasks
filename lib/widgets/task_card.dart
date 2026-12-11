import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../models/task.dart';
import '../theme.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final DateTime now;
  final VoidCallback onToggle;

  const TaskCard({
    super.key,
    required this.task,
    required this.now,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final status = task.statusAt(now);
    final active = status == TaskStatus.now;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: active
              ? AppColors.purple.withValues(alpha: 0.8)
              : AppColors.border,
          width: active ? 1.4 : 1,
        ),
        boxShadow: active
            ? [
                BoxShadow(
                  color: AppColors.purple.withValues(alpha: 0.25),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ]
            : const [],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 350),
                width: 5,
                decoration: BoxDecoration(
                  gradient: task.done ? null : AppColors.gradient,
                  color: task.done ? AppColors.border : null,
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 16, 16, 16),
                  child: Row(
                    children: [
                      _CheckCircle(done: task.done, onTap: onToggle),
                      const SizedBox(width: 14),
                      Expanded(child: _details()),
                      const SizedBox(width: 10),
                      _StatusPill(status: status),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _details() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 300),
          style: TextStyle(
            fontSize: 16.5,
            fontWeight: FontWeight.w600,
            color: task.done ? AppColors.textMuted : AppColors.textPrimary,
            decoration:
                task.done ? TextDecoration.lineThrough : TextDecoration.none,
            decorationColor: AppColors.textMuted,
          ),
          child: Text(task.title, maxLines: 2, overflow: TextOverflow.ellipsis),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            const Icon(Icons.schedule_rounded,
                size: 14, color: AppColors.purpleLight),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                '${formatMinutes(task.startMinutes)} - ${formatMinutes(task.endMinutes)}'
                '  ·  ${formatDuration(task.duration)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CheckCircle extends StatelessWidget {
  final bool done;
  final VoidCallback onTap;

  const _CheckCircle({required this.done, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: done ? AppColors.gradient : null,
          border: Border.all(
            color: done ? Colors.transparent : AppColors.purple,
            width: 2,
          ),
        ),
        child: AnimatedScale(
          scale: done ? 1 : 0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutBack,
          child: const Icon(Icons.check_rounded, size: 18, color: Colors.white),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final TaskStatus status;
  const _StatusPill({required this.status});

  @override
  Widget build(BuildContext context) {
    late final String label;
    late final Color color;
    late final IconData icon;
    switch (status) {
      case TaskStatus.upcoming:
        label = 'Alarm';
        color = AppColors.purpleLight;
        icon = Icons.alarm_rounded;
      case TaskStatus.now:
        label = 'Now';
        color = AppColors.magenta;
        icon = Icons.bolt_rounded;
      case TaskStatus.over:
        label = 'Over';
        color = AppColors.textMuted;
        icon = Icons.history_rounded;
      case TaskStatus.done:
        label = 'Done';
        color = AppColors.success;
        icon = Icons.check_circle_rounded;
    }

    Widget pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );

    if (status == TaskStatus.now) {
      pill = pill
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .scaleXY(begin: 1, end: 1.08, duration: 800.ms, curve: Curves.easeInOut);
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (child, anim) =>
          ScaleTransition(scale: anim, child: child),
      child: KeyedSubtree(key: ValueKey(status), child: pill),
    );
  }
}
