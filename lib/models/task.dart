class Task {
  String title;
  String subtitle;
  DateTime timestamp;
  bool done;

  Task({
    required this.title,
    required this.subtitle,
    required this.timestamp,
    required this.done,
  });

  factory Task.fromMap(Map map) {
    return Task(
      title: map['title'] ?? '',
      subtitle: map['subtitle'] ?? '',
      timestamp: DateTime.parse(map['timestamp']),
      done: map['done'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'subtitle': subtitle,
      'timestamp': timestamp.toIso8601String(),
      'done': done,
    };
  }
}
