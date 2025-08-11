import 'package:flutter/material.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:sample/models/task_model.dart';

import '../widgets/add_task_modal.dart';
import '../widgets/task_list.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<bool> _selectedPriorities = [true, true, true];
  bool _showCompleted = true;
  late final Box<Task> _taskBox;

  @override
  void initState() {
    super.initState();
    _taskBox = Hive.box<Task>('tasks');
  }

  void _showAddTaskModal() {
    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => AddTaskModal(
          onAddTask: (title, priority) {
            final newTask = Task(title: title, priority: priority);
            _taskBox.add(newTask);
          },
        ),
    );
  }

  void _clearCompletedTasks() {
    final List<dynamic> completedTaskKeys = _taskBox.keys.where((key) {
      final task = _taskBox.get(key);
      return task != null && task.isCompleted;
    }).toList();

    if (completedTaskKeys.isNotEmpty){
      _taskBox.deleteAll(completedTaskKeys);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cleared all completed tasks.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Animated To-Do List'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: const Color(0xFF1A1A1A),
        actions: [
          IconButton(
              onPressed: _clearCompletedTasks,
              tooltip: 'Clear Completed',
              icon: const Icon(Icons.cleaning_services_rounded
              ),
          )
        ],
      ),
      body: Column(
        children: [
          _buildFilterControls(),
          Expanded(
              child: ValueListenableBuilder<Box<Task>>(
                  valueListenable: _taskBox.listenable(),
                  builder: (context, box, _) {
                    final tasks = box.values.toList().cast<Task>();
                    return TaskList(
                      tasks: tasks,
                      showCompleted: _showCompleted,
                      selectedPriorities: _selectedPriorities,
                    );
                  }
              ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTaskModal,
        tooltip: 'Add Task',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildFilterControls() {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        children: [
          ToggleButtons(
            isSelected: _selectedPriorities,
            onPressed: (int index) {
              setState(() {
                _selectedPriorities[index] = !_selectedPriorities[index];
              });
            },
            children: const [
              Padding(padding: EdgeInsets.symmetric(horizontal: 16.0), child: Text('Low')),
              Padding(padding: EdgeInsets.symmetric(horizontal: 16.0), child: Text('Medium')),
              Padding(padding: EdgeInsets.symmetric(horizontal: 16.0), child: Text('High')),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Show Completed Tasks'),
              Switch(
                value: _showCompleted,
                onChanged: (value) {
                  setState(() {
                    _showCompleted = value;
                  });
                },
                activeColor: Colors.blueAccent,
              ),
            ],
          ),
        ],
      ),
    );
  }
}