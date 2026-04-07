import 'package:flutter/material.dart';

import '../database/datatodo.dart';
import '../model/todo.dart';

class TodoListScreen extends StatefulWidget {
  const TodoListScreen({super.key});

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  final DatabaseHelper db = DatabaseHelper();
  late Future<List<Todo>> todos;

  @override
  void initState() {
    super.initState();
    _loadTodos();
  }

  void _loadTodos() {
    setState(() {
      todos = db.getTodos();
    });
  }

  Future<void> _showTodoDialog({Todo? todo}) async {
    final titleController = TextEditingController(text: todo?.title ?? '');
    final contentController = TextEditingController(text: todo?.content ?? '');
    final formKey = GlobalKey<FormState>();
    bool isDone = todo?.isDone ?? false;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(todo == null ? 'Thêm công việc' : 'Cập nhật công việc'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: titleController,
                        decoration: const InputDecoration(
                          labelText: 'Tên công việc',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Vui lòng nhập tên công việc';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: contentController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Nội dung công việc',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Vui lòng nhập nội dung công việc';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      CheckboxListTile(
                        value: isDone,
                        onChanged: (value) {
                          setDialogState(() {
                            isDone = value ?? false;
                          });
                        },
                        title: const Text('Đã hoàn thành'),
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Hủy'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;

                    final newTodo = Todo(
                      id: todo?.id,
                      title: titleController.text.trim(),
                      content: contentController.text.trim(),
                      isDone: isDone,
                    );

                    if (todo == null) {
                      await db.insertTodo(newTodo);
                    } else {
                      await db.updateTodo(newTodo);
                    }

                    if (!mounted) return;
                    Navigator.pop(context);
                    _loadTodos();

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          todo == null
                              ? 'Thêm công việc thành công'
                              : 'Cập nhật công việc thành công',
                        ),
                      ),
                    );
                  },
                  child: Text(todo == null ? 'Thêm' : 'Lưu'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _deleteTodo(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Xác nhận xóa'),
          content: const Text('Bạn có chắc muốn xóa công việc này không?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Không'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Xóa'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      await db.deleteTodo(id);
      _loadTodos();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Xóa công việc thành công')),
      );
    }
  }

  Future<void> _toggleStatus(Todo todo, bool value) async {
    if (todo.id == null) return;

    await db.updateTodoStatus(todo.id!, value);
    _loadTodos();
  }

  Color _statusColor(bool isDone) {
    return isDone ? Colors.green : Colors.red;
  }

  String _statusText(bool isDone) {
    return isDone ? 'Hoàn thành' : 'Chưa hoàn thành';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh sách công việc'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showTodoDialog(),
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<Todo>>(
        future: todos,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Lỗi: ${snapshot.error}'),
            );
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text('Chưa có công việc nào'),
            );
          }

          final data = snapshot.data!;

          return ListView.separated(
            itemCount: data.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final todo = data[index];

              return ListTile(
                leading: Checkbox(
                  value: todo.isDone,
                  onChanged: (value) {
                    _toggleStatus(todo, value ?? false);
                  },
                ),
                title: Text(
                  todo.title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    decoration:
                    todo.isDone ? TextDecoration.lineThrough : null,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(todo.content),
                    const SizedBox(height: 4),
                    Text(
                      _statusText(todo.isDone),
                      style: TextStyle(
                        color: _statusColor(todo.isDone),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.orange),
                      onPressed: () => _showTodoDialog(todo: todo),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () {
                        if (todo.id != null) {
                          _deleteTodo(todo.id!);
                        }
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}