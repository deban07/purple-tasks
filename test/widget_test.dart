import 'package:flutter_test/flutter_test.dart';
import 'package:purple_tasks/models/task.dart';

void main() {
  test('task times and formatting', () {
    final task = Task(
      id: 1,
      title: 'Study',
      date: DateTime(2026, 12, 11),
      startMinutes: 9 * 60,
      endMinutes: 10 * 60 + 30,
    );
    expect(formatMinutes(task.startMinutes), '9:00 AM');
    expect(formatMinutes(task.endMinutes), '10:30 AM');
    expect(formatDuration(task.duration), '1h 30m');
    expect(Task.fromJson(task.toJson()).title, 'Study');
  });
}
