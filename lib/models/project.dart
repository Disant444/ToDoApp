class Project {
  final String id;
  final String name;
  final String? description;
  final String color;
  final DateTime createdAt;
  final DateTime? deadline;
  final ProjectStatus status;

  Project({
    required this.id,
    required this.name,
    this.description,
    this.color = '#2196F3',
    required this.createdAt,
    this.deadline,
    this.status = ProjectStatus.active,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'color': color,
      'createdAt': createdAt.toIso8601String(),
      'deadline': deadline?.toIso8601String(),
      'status': status.toString(),
    };
  }

  factory Project.fromMap(Map<String, dynamic> map) {
    return Project(
      id: map['id'],
      name: map['name'],
      description: map['description'],
      color: map['color'] ?? '#2196F3',
      createdAt: DateTime.parse(map['createdAt']),
      deadline: map['deadline'] != null ? DateTime.parse(map['deadline']) : null,
      status: ProjectStatus.fromString(map['status'] ?? 'active'),
    );
  }

  Project copyWith({
    String? id,
    String? name,
    String? description,
    String? color,
    DateTime? createdAt,
    DateTime? deadline,
    ProjectStatus? status,
  }) {
    return Project(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      color: color ?? this.color,
      createdAt: createdAt ?? this.createdAt,
      deadline: deadline ?? this.deadline,
      status: status ?? this.status,
    );
  }
}

enum ProjectStatus {
  active,
  completed,
  archived;

  static ProjectStatus fromString(String value) {
    switch (value.toLowerCase()) {
      case 'completed':
        return ProjectStatus.completed;
      case 'archived':
        return ProjectStatus.archived;
      default:
        return ProjectStatus.active;
    }
  }
}
