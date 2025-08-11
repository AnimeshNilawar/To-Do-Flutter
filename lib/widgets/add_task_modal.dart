import 'package:flutter/material.dart';
import '../models/task_model.dart';

class AddTaskModal extends StatefulWidget {
  final Function(String title, Priority priority) onAddTask;

  const AddTaskModal({super.key, required this.onAddTask});

  @override
  State<AddTaskModal> createState() => _AddTaskModalState();
}

class _AddTaskModalState extends State<AddTaskModal> {
  final _textController = TextEditingController();
  Priority _selectedPriority = Priority.medium;

  void _submit() {
    final title = _textController.text;
    if (title.isNotEmpty) {
      widget.onAddTask(title, _selectedPriority);
      Navigator.of(context).pop();
    } else {
      // Show a little warning if the title is empty
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Task title cannot be empty!'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.all(20.0),
        decoration: const BoxDecoration(
          color: Color(0xFF2C2C2C),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Add New Task',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _textController,
              autofocus: true,
              decoration: InputDecoration(
                labelText: 'Task Title',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 20),
            // Priority Selector
            _buildPrioritySelector(),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Add Task'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrioritySelector() {
    return SegmentedButton<Priority>(
      segments: const <ButtonSegment<Priority>>[
        ButtonSegment<Priority>(
            value: Priority.low,
            label: Text('Low'),
            icon: Icon(Icons.arrow_downward, color: Colors.greenAccent)),
        ButtonSegment<Priority>(
            value: Priority.medium,
            label: Text('Medium'),
            icon: Icon(Icons.remove, color: Colors.orangeAccent)),
        ButtonSegment<Priority>(
            value: Priority.high,
            label: Text('High'),
            icon: Icon(Icons.arrow_upward, color: Colors.redAccent)),
      ],
      selected: {_selectedPriority},
      onSelectionChanged: (Set<Priority> newSelection) {
        setState(() {
          _selectedPriority = newSelection.first;
        });
      },
      style: SegmentedButton.styleFrom(
        backgroundColor: const Color(0xFF1A1A1A),
        foregroundColor: Colors.white70,
        selectedForegroundColor: Colors.white,
        selectedBackgroundColor: Colors.blueAccent.withOpacity(0.5),
      ),
    );
  }
}