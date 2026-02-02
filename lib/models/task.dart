class Task {
  final String id;
  final String title;
  final String description;
  final DateTime deadline;
  final bool isCompleted;
  final List<SubTask> subTasks;
  final int priority; // 0: None, 1: Low, 2: Medium, 3: High
  final String category; // 'research', 'writing', 'coding', etc.

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.deadline,
    this.isCompleted = false,
    this.subTasks = const [],
    this.priority = 0,
    this.category = 'general',
  });

  // For Database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'deadline': deadline.toIso8601String(),
      'isCompleted': isCompleted ? 1 : 0,
      'priority': priority,
      'category': category,
      // subTasks are stored in a separate table
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      deadline: DateTime.parse(map['deadline']),
      isCompleted: map['isCompleted'] == 1,
      priority: map['priority'],
      category: map['category'],
    );
  }

  Task copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? deadline,
    bool? isCompleted,
    List<SubTask>? subTasks,
    int? priority,
    String? category,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      deadline: deadline ?? this.deadline,
      isCompleted: isCompleted ?? this.isCompleted,
      subTasks: subTasks ?? this.subTasks,
      priority: priority ?? this.priority,
      category: category ?? this.category,
    );
  }
}

class SubTask {
  final String id;
  final String parentId;
  final String title;
  final DateTime? deadline;
  final bool isCompleted;

  SubTask({
    required this.id,
    required this.parentId,
    required this.title,
    this.deadline,
    this.isCompleted = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'parentId': parentId,
      'title': title,
      'deadline': deadline?.toIso8601String(),
      'isCompleted': isCompleted ? 1 : 0,
    };
  }

  factory SubTask.fromMap(Map<String, dynamic> map) {
    return SubTask(
      id: map['id'],
      parentId: map['parentId'],
      title: map['title'],
      deadline: map['deadline'] != null
          ? DateTime.parse(map['deadline'])
          : null,
      isCompleted: map['isCompleted'] == 1,
    );
  }
}
