import 'package:flutter/material.dart';
import '../models/task_model.dart';
import 'task_card.dart';

class TaskList extends StatelessWidget {
  final List<Task> tasks;
  final bool showCompleted;
  final List<bool> selectedPriorities;

  const TaskList({
    super.key,
    required this.tasks,
    required this.showCompleted,
    required this.selectedPriorities,
  });

  @override
  Widget build(BuildContext context) {
    final filteredTasks = tasks.where((task) {
      final priorityIndex = task.priority.index;
      final priorityMatch = selectedPriorities[priorityIndex];
      final completionMatch = showCompleted || !task.isCompleted;
      return priorityMatch && completionMatch;
    }).toList();

    final GlobalKey<AnimatedListState> listKey = GlobalKey<AnimatedListState>();

    Widget buildItem(BuildContext context, int index, Animation<double> animation) {
      final task = filteredTasks[index];
      return SizeTransition(
        sizeFactor: animation,
        child: TaskCard(
          task: task,
          onToggleCompleted: (isCompleted) {
            task.isCompleted = isCompleted;
            task.save();
          },
          onDelete: () {
            final removedItem = filteredTasks.removeAt(index);
            listKey.currentState?.removeItem(
              index,
                  (context, animation) => SizeTransition(
                sizeFactor: animation,
                child: TaskCard(
                  task: removedItem,
                  onToggleCompleted: (_) {},
                  onDelete: () {},
                ),
              ),
              duration: const Duration(milliseconds: 300),
            );
            removedItem.delete();
          },
        ),
      );
    }

    if (filteredTasks.isEmpty) {
      return const Center(
        child: Text(
          'No tasks match your filters.\nTry adding a new one!',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white54, fontSize: 16),
        ),
      );
    }

    return ListView.builder(
      key: listKey,
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      itemCount: filteredTasks.length,
      itemBuilder: (context, index) {
        final task = filteredTasks[index];
        return TaskCard(
          key: ValueKey(task.key),
          task: task,
          onToggleCompleted: (isCompleted) {
            task.isCompleted = isCompleted;
            task.save();
          },
          onDelete: () {
            task.delete();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Task "${task.title}" deleted.'),
                backgroundColor: Colors.red,
              ),
            );
          },
        );
      },
    );
  }
}