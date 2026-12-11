class Task {
  final int id;
  final String title;

  /// The day of the task (time part is ignored).
  final DateTime date;

  /// Minutes after midnight.
  final int startMinutes;
  final int endMinutes;
  final bool done;

  const Task({
    required this.id,
    required this.title,
    required this.date,
    required this.startMinutes,
    required this.endMinutes,
    this.done = false,
  });

  DateTime get day => DateTime(date.year, date.month, date.day);
  DateTime get start => day.add(Duration(minutes: startMinutes));
  DateTime get end => day.add(Duration(minutes: endMinutes));
  Duration get duration => Duration(minutes: endMinutes - startMinutes);

  bool isOn(DateTime other) =>
      date.year == other.year &&
      date.month == other.month &&
      date.day == other.day;

  TaskStatus statusAt(DateTime now) {
    if (done) return TaskStatus.done;
    if (now.isBefore(start)) return TaskStatus.upcoming;
    if (now.isBefore(end)) return TaskStatus.now;
    return TaskStatus.over;
  }

  Task copyWith({int? id, bool? done}) => Task(
        id: id ?? this.id,
        title: title,
        date: date,
        startMinutes: startMinutes,
        endMinutes: endMinutes,
        done: done ?? this.done,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'date': day.toIso8601String(),
        'start': startMinutes,
        'end': endMinutes,
        'done': done,
      };

  factory Task.fromJson(Map<String, dynamic> json) => Task(
        id: json['id'] as int,
        title: json['title'] as String,
        date: DateTime.parse(json['date'] as String),
        startMinutes: json['start'] as int,
        endMinutes: json['end'] as int,
        done: (json['done'] as bool?) ?? false,
      );
}

enum TaskStatus { upcoming, now, over, done }

String formatMinutes(int minutes) {
  final h24 = minutes ~/ 60;
  final m = minutes % 60;
  final period = h24 >= 12 ? 'PM' : 'AM';
  var h12 = h24 % 12;
  if (h12 == 0) h12 = 12;
  return '$h12:${m.toString().padLeft(2, '0')} $period';
}

String formatDuration(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes % 60;
  if (h == 0) return '${m}m';
  if (m == 0) return '${h}h';
  return '${h}h ${m}m';
}

const List<String> kWeekdaysShort = [
  'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun',
];

const List<String> kMonthsShort = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String formatDate(DateTime d) =>
    '${kWeekdaysShort[d.weekday - 1]}, ${d.day} ${kMonthsShort[d.month - 1]}';
