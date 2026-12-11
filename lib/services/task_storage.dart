import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/task.dart';

/// Saves tasks on the phone, so they work offline.
class TaskStorage {
  static const String _tasksKey = 'tasks_v1';
  static const String _idKey = 'task_id_counter_v1';

  Future<List<Task>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_tasksKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => Task.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> save(List<Task> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _tasksKey,
      jsonEncode(tasks.map((t) => t.toJson()).toList()),
    );
  }

  Future<int> nextId() async {
    final prefs = await SharedPreferences.getInstance();
    final id = (prefs.getInt(_idKey) ?? 0) + 1;
    await prefs.setInt(_idKey, id);
    return id;
  }
}
