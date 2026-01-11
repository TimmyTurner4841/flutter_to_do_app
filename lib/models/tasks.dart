class Tasks {
  final String todo;
  final DateTime timeStamp;
  bool done;

  Tasks({
    required this.todo,
    required this.timeStamp,
    required this.done,
  });

  Map<String, dynamic> toMap() {
    return {
      'todo': todo,
      'timeStamp': timeStamp.toIso8601String(),
      'done': done,
    };
  }

  factory Tasks.fromMap(Map<String, dynamic> map) {
    return Tasks(
      todo: map['todo'] as String,
      timeStamp: DateTime.parse(map['timeStamp'] as String),
      done: map['done'] as bool,
    );
  }

  Tasks copyWith({
    String? todo,
    DateTime? timeStamp,
    bool? done,
  }) {
    return Tasks(
      todo: todo ?? this.todo,
      timeStamp: timeStamp ?? this.timeStamp,
      done: done ?? this.done,
    );
  }
}