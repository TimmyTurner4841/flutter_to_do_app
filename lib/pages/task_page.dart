import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:untitled/models/tasks.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  late double _deviceHeight;
  late double _deviceWidth;

  final TextEditingController _controller = TextEditingController();
  late Box _box;

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _openHiveBox();
  }

  Future<void> _openHiveBox() async {
    _box = await Hive.openBox('tasks');
    setState(() {
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _deviceHeight = MediaQuery.of(context).size.height;
    _deviceWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        toolbarHeight: _deviceHeight * 0.1,
        title: const Text('Daily Planner'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading ? _loadingWidget() : _todoList(),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.grey,
        onPressed: _displayTaskPop,
        child: const Icon(Icons.add),
      ),
    );
  }

  // 🔹 Loading indicator
  Widget _loadingWidget() {
    return const Center(
      child: CircularProgressIndicator(),
    );
  }

  // 🔹 Task list
  Widget _todoList() {
    if (_box.isEmpty) {
      return const Center(
        child: Text(
          'No tasks yet',
          style: TextStyle(fontSize: 16),
        ),
      );
    }

    final List tasks = _box.values.toList();

    return ListView.builder(
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks.fromMap(tasks[index]);

        return ListTile(
          title: Text(
            task.todo,
            style: TextStyle(
              decoration:
              task.done ? TextDecoration.lineThrough : TextDecoration.none,
            ),
          ),
          subtitle: Text(task.timeStamp.toString()),
          trailing: Icon(
            task.done
                ? Icons.check_box_outlined
                : Icons.check_box_outline_blank,
            color: task.done ? Colors.green : null,
          ),
          onTap: () {
            task.done = !task.done;
            _box.putAt(index, task.toMap());
            setState(() {});
          },
          onLongPress: () {
            _box.deleteAt(index);
            setState(() {});
          },
        );
      },
    );
  }

  // 🔹 Add task dialog
  void _displayTaskPop() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('New Task'),
          content: TextField(
            controller: _controller,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Enter task...',
            ),
            onSubmitted: (_) => _addTask(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: _addTask,
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  // 🔹 Save task
  void _addTask() {
    final text = _controller.text.trim();

    if (text.isEmpty) return;

    final task = Tasks(
      todo: text,
      timeStamp: DateTime.now(),
      done: false,
    );

    _box.add(task.toMap());
    _controller.clear();

    setState(() {});
    Navigator.pop(context);
  }
}
