import 'package:flutter/material.dart';
import '../models/task_model.dart';

class TaskCard extends StatefulWidget {
  final Task task;
  final Function(bool) onToggleCompleted;
  final VoidCallback onDelete;

  const TaskCard({
    super.key,
    required this.task,
    required this.onToggleCompleted,
    required this.onDelete,
  });

  @override
  State<TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<TaskCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _fadeAnimation = Tween<double>(begin: 1.0, end: 0.4).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _slideAnimation = Tween<Offset>(begin: Offset.zero, end: const Offset(1.5, 0.0)).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    if (widget.task.isCompleted) {
      _controller.value = 1.0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _getPriorityColor(Priority priority) {
    switch (priority) {
      case Priority.high:
        return Colors.redAccent;
      case Priority.medium:
        return Colors.orangeAccent;
      case Priority.low:
      default:
        return Colors.greenAccent;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.task.isCompleted) {
      _controller.forward();
    } else {
      _controller.reverse();
    }

    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Card(
          margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 5.0),
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            leading: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: _getPriorityColor(widget.task.priority),
                shape: BoxShape.circle,
              ),
            ),
            title: Text(
              widget.task.title,
              style: TextStyle(
                decoration: widget.task.isCompleted
                    ? TextDecoration.lineThrough
                    : TextDecoration.none,
                color: widget.task.isCompleted ? Colors.white54 : Colors.white,
              ),
            ),
            trailing: Checkbox(
              value: widget.task.isCompleted,
              onChanged: (bool? value) {
                if (value != null) {
                  widget.onToggleCompleted(value);
                  if (value) {
                    _controller.forward();
                  } else {
                    _controller.reverse();
                  }
                }
              },
              activeColor: Colors.blueAccent,
              checkColor: Colors.black,
            ),
          ),
        ),
      ),
    );
  }
}