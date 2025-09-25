import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:todolist/models/task.dart';
import 'package:intl/intl.dart'; // untuk formatting tanggal

class HomePage extends StatefulWidget {
  HomePage();

  @override
  State<StatefulWidget> createState() {
    return _HomePageState();
  }
}

class _HomePageState extends State<HomePage> {
  late double _deviceHeight, _deviceWidth;

  String? _newTaskTitle;
  String? _newTaskSubtitle;

  Box? _box;

  @override
  void initState() {
    super.initState();
  }

  // Format tanggal ke 'YYYY-MM-DD / HH:mm'
  String formatDateTime(DateTime dt) {
    final DateFormat formatter = DateFormat('yyyy-MM-dd / HH:mm');
    return formatter.format(dt);
  }

  @override
  Widget build(BuildContext context) {
    _deviceHeight = MediaQuery.of(context).size.height;
    _deviceWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: _deviceHeight * 0.08,
        backgroundColor: const Color.fromARGB(255, 43, 3, 3),
        centerTitle: true,
        title: const Text(
          "Taskly!",
          style: TextStyle(
            fontSize: 25,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: _tasksView(),
      floatingActionButton: _addTaskButton(),
      backgroundColor: const Color.fromARGB(255, 133, 22, 22),
    );
  }

  Widget _tasksView() {
    return FutureBuilder(
      future: Hive.openBox('tasks'),
      builder: (BuildContext _context, AsyncSnapshot _snapshot) {
        if (_snapshot.hasData) {
          _box = _snapshot.data;
          return _tasksList();
        } else {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }
      },
    );
  }

   Widget _tasksList() {
    List tasks = _box!.values.toList();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0), // jarak kiri-kanan
      child: ListView.builder(
        itemCount: tasks.length,
        itemBuilder: (BuildContext _context, int _index) {
          var task = Task.fromMap(tasks[_index]);
          return Opacity(
            opacity: task.done ? 0.5 : 1.0, // opacity berkurang kalau sudah centang
            child: Card(
              color: Colors.grey[900],
              margin: const EdgeInsets.symmetric(vertical: 6),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title, // Tampilkan judul
                      style: TextStyle(
                        decoration: task.done ? TextDecoration.lineThrough : null,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      task.subtitle, // Tampilkan subjudul
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                subtitle: Text(
                  formatDateTime(task.timestamp),
                  style: const TextStyle(color: Colors.white70),
                ),
                onTap: () {
                  task.done = !task.done;
                  _box!.putAt(
                    _index,
                    task.toMap(),
                  );
                  setState(() {});
                },
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(
                        task.done
                            ? Icons.check_box_outlined
                            : Icons.check_box_outline_blank_outlined,
                        color: Colors.red,
                      ),
                      onPressed: () {
                        task.done = !task.done;
                        _box!.putAt(
                          _index,
                          task.toMap(),
                        );
                        setState(() {});
                      },
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.white,
                      ),
                      onPressed: () {
                        _box!.deleteAt(_index);
                        setState(() {});
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _addTaskButton() {
    return FloatingActionButton(
      onPressed: () {
        _displayTaskPopup();
      },
      child: const Icon(
        Icons.add,
        color: Colors.white,
      ),
      backgroundColor: const Color.fromARGB(255, 180, 11, 11),
    );
  }

  void _displayTaskPopup({Task? editingTask, int? taskIndex}) {
    final TextEditingController _titleController = TextEditingController(text: editingTask?.title ?? '');
    final TextEditingController _subtitleController = TextEditingController(text: editingTask?.subtitle ?? '');

    _newTaskTitle = editingTask?.title;
    _newTaskSubtitle = editingTask?.subtitle;

    showDialog(
      context: context,
      builder: (BuildContext _context) {
        return AlertDialog(
          backgroundColor: const Color.fromARGB(221, 88, 17, 17),
          title: Text(
            editingTask == null ? "Add New Task!" : "Edit Task",
            style: const TextStyle(color: Colors.white),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _titleController,
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                cursorColor: Colors.white,
                decoration: const InputDecoration(
                  labelText: "Judul",
                  labelStyle: TextStyle(color: Colors.white70),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white54),
                  ),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white),
                  ),
                ),
                onChanged: (_value) {
                  setState(() {
                    _newTaskTitle = _value;
                  });
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _subtitleController,
                style: const TextStyle(color: Colors.white),
                cursorColor: Colors.white,
                decoration: const InputDecoration(
                  labelText: "Subjudul",
                  labelStyle: TextStyle(color: Colors.white70),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white54),
                  ),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white),
                  ),
                ),
                onChanged: (_value) {
                  setState(() {
                    _newTaskSubtitle = _value;
                  });
                },
                onSubmitted: (_) {
                  _saveTask(editingTask, taskIndex);
                  Navigator.pop(context);
                },
              ),
            ],
          ),
          actions: [
            if (editingTask != null)
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: Colors.redAccent,
                ),
                onPressed: () {
                  _box!.deleteAt(taskIndex!);
                  setState(() {});
                  Navigator.pop(context);
                },
                child: const Text("Delete"),
              ),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                _saveTask(editingTask, taskIndex);
                Navigator.pop(context);
              },
              child: const Text("Simpan"),
            ),
          ],
        );
      },
    );
  }

  void _saveTask(Task? editingTask, int? taskIndex) {
    if (_newTaskTitle == null || _newTaskTitle!.trim().isEmpty) {
      return; // Jangan simpan kalau judul kosong
    }

    if (editingTask == null) {
      // Add new task
      var _task = Task(
        title: _newTaskTitle!.trim(),
        subtitle: _newTaskSubtitle?.trim() ?? '',
        timestamp: DateTime.now(),
        done: false,
      );
      _box!.add(_task.toMap());
    } else {
      // Update existing task
      var updatedTask = Task(
        title: _newTaskTitle!.trim(),
        subtitle: _newTaskSubtitle?.trim() ?? '',
        timestamp: editingTask.timestamp,
        done: editingTask.done,
      );
      _box!.putAt(taskIndex!, updatedTask.toMap());
    }

    setState(() {
      _newTaskTitle = null;
      _newTaskSubtitle = null;
    });
  }
}
