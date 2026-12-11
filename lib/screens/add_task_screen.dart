import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../models/task.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Screen to add a task with a date, a start time and an end time.
/// Returns a [Task] with id 0; the home screen gives it a real id.
class AddTaskScreen extends StatefulWidget {
  final DateTime initialDate;
  const AddTaskScreen({super.key, required this.initialDate});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _titleController = TextEditingController();
  late DateTime _date;
  late TimeOfDay _start;
  late TimeOfDay _end;

  @override
  void initState() {
    super.initState();
    _date = DateTime(
      widget.initialDate.year,
      widget.initialDate.month,
      widget.initialDate.day,
    );
    final now = TimeOfDay.now();
    final startHour = (now.hour + 1).clamp(0, 22).toInt();
    _start = TimeOfDay(hour: startHour, minute: 0);
    _end = TimeOfDay(hour: startHour + 1, minute: 0);
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  int _toMinutes(TimeOfDay t) => t.hour * 60 + t.minute;

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year, now.month, now.day)
          .subtract(const Duration(days: 1)),
      lastDate: DateTime(now.year + 2),
      builder: pickerTheme,
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime({required bool isStart}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _start : _end,
      builder: pickerTheme,
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _start = picked;
        // Keep the end after the start.
        if (_toMinutes(_end) <= _toMinutes(_start)) {
          final endMin = (_toMinutes(_start) + 60).clamp(0, 23 * 60 + 59).toInt();
          _end = TimeOfDay(hour: endMin ~/ 60, minute: endMin % 60);
        }
      } else {
        _end = picked;
      }
    });
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _save() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      _showError('Please enter a task name');
      return;
    }
    final startMin = _toMinutes(_start);
    final endMin = _toMinutes(_end);
    if (endMin <= startMin) {
      _showError('End time must be after start time');
      return;
    }
    Navigator.of(context).pop(
      Task(
        id: 0,
        title: title,
        date: _date,
        startMinutes: startMin,
        endMinutes: endMin,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final startMin = _toMinutes(_start);
    final endMin = _toMinutes(_end);
    final validRange = endMin > startMin;

    return Scaffold(
      body: GlowBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_rounded,
                        color: AppColors.textPrimary),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    'New task',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const _Label('What do you want to do?'),
              TextField(
                controller: _titleController,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                style: const TextStyle(
                    color: AppColors.textPrimary, fontSize: 16.5),
                cursorColor: AppColors.purple,
                decoration: const InputDecoration(
                  hintText: 'e.g. Study machine learning',
                  prefixIcon:
                      Icon(Icons.edit_note_rounded, color: AppColors.purple),
                ),
                onSubmitted: (_) => FocusScope.of(context).unfocus(),
              ),
              const SizedBox(height: 22),
              const _Label('Date'),
              _PickerTile(
                icon: Icons.calendar_month_rounded,
                label: formatDate(_date),
                onTap: _pickDate,
              ),
              const SizedBox(height: 22),
              const _Label('Time'),
              Row(
                children: [
                  Expanded(
                    child: _PickerTile(
                      icon: Icons.play_circle_fill_rounded,
                      caption: 'Start',
                      label: formatMinutes(startMin),
                      onTap: () => _pickTime(isStart: true),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: Icon(Icons.arrow_forward_rounded,
                        color: AppColors.textMuted),
                  ),
                  Expanded(
                    child: _PickerTile(
                      icon: Icons.stop_circle_rounded,
                      caption: 'End',
                      label: formatMinutes(endMin),
                      onTap: () => _pickTime(isStart: false),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Container(
                  key: ValueKey('$startMin-$endMin'),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: (validRange ? AppColors.purple : AppColors.danger)
                        .withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: (validRange ? AppColors.purple : AppColors.danger)
                          .withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        validRange
                            ? Icons.alarm_on_rounded
                            : Icons.error_outline_rounded,
                        color: validRange
                            ? AppColors.purpleLight
                            : AppColors.danger,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          validRange
                              ? 'Alarm at ${formatMinutes(startMin)} to start and at '
                                  '${formatMinutes(endMin)} to finish '
                                  '(${formatDuration(Duration(minutes: endMin - startMin))})'
                              : 'End time must be after start time',
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 34),
              GradientButton(
                label: 'Save and set alarms',
                icon: Icons.alarm_add_rounded,
                onTap: _save,
              ),
            ]
                .animate(interval: 60.ms)
                .fadeIn(duration: 350.ms)
                .slideY(begin: 0.15, end: 0, curve: Curves.easeOutCubic),
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.textMuted,
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

class _PickerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? caption;
  final VoidCallback onTap;

  const _PickerTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.caption,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface2,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Icon(icon, color: AppColors.purple, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (caption != null)
                      Text(
                        caption!,
                        style: const TextStyle(
                            color: AppColors.textMuted, fontSize: 12),
                      ),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      transitionBuilder: (child, anim) => FadeTransition(
                        opacity: anim,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.4),
                            end: Offset.zero,
                          ).animate(anim),
                          child: child,
                        ),
                      ),
                      child: Text(
                        label,
                        key: ValueKey(label),
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
