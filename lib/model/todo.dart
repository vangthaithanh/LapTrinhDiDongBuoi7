class Todo {
  final int? id;
  final String title;
  final String content;
  final bool isDone;

  Todo({
    this.id,
    required this.title,
    required this.content,
    this.isDone = false,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'title': title,
      'content': content,
      'isDone': isDone ? 1 : 0,
    };

    if (id != null) {
      map['id'] = id;
    }

    return map;
  }

  factory Todo.fromMap(Map<String, dynamic> map) {
    return Todo(
      id: map['id'] as int?,
      title: map['title'] as String? ?? '',
      content: map['content'] as String? ?? '',
      isDone: (map['isDone'] ?? 0) == 1,
    );
  }

  Todo copyWith({
    int? id,
    String? title,
    String? content,
    bool? isDone,
  }) {
    return Todo(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      isDone: isDone ?? this.isDone,
    );
  }
}