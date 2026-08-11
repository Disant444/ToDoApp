class PomodoroSession {
  final String id;
  final DateTime startTime;
  final DateTime? endTime;
  final int durationMinutes;
  final PomodoroType type;
  final String? taskId;
  final bool isCompleted;

  PomodoroSession({
    required this.id,
    required this.startTime,
    this.endTime,
    required this.durationMinutes,
    required this.type,
    this.taskId,
    this.isCompleted = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'durationMinutes': durationMinutes,
      'type': type.toString(),
      'taskId': taskId,
      'isCompleted': isCompleted,
    };
  }

  factory PomodoroSession.fromMap(Map<String, dynamic> map) {
    return PomodoroSession(
      id: map['id'],
      startTime: DateTime.parse(map['startTime']),
      endTime: map['endTime'] != null ? DateTime.parse(map['endTime']) : null,
      durationMinutes: map['durationMinutes'],
      type: PomodoroType.fromString(map['type'] ?? 'work'),
      taskId: map['taskId'],
      isCompleted: map['isCompleted'] ?? false,
    );
  }

  PomodoroSession copyWith({
    String? id,
    DateTime? startTime,
    DateTime? endTime,
    int? durationMinutes,
    PomodoroType? type,
    String? taskId,
    bool? isCompleted,
  }) {
    return PomodoroSession(
      id: id ?? this.id,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      type: type ?? this.type,
      taskId: taskId ?? this.taskId,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

enum PomodoroType {
  work,
  shortBreak,
  longBreak;

  static PomodoroType fromString(String value) {
    switch (value.toLowerCase()) {
      case 'shortbreak':
        return PomodoroType.shortBreak;
      case 'longbreak':
        return PomodoroType.longBreak;
      default:
        return PomodoroType.work;
    }
  }
}
