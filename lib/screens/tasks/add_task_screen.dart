import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../core/app_colors.dart';
import '../../providers/task_provider.dart';
import '../../models/task.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  DateTime _deadline = DateTime.now().add(const Duration(days: 7));
  final List<SubTask> _slices = [];

  // Helpers for simple ID generation
  String _generateId() => const Uuid().v4();

  void _addSlice() {
    setState(() {
      _slices.add(
        SubTask(
          id: _generateId(),
          parentId: '', // Will assign on save
          title: '',
          deadline: _deadline,
        ),
      );
    });
  }

  void _removeSlice(int index) {
    setState(() {
      _slices.removeAt(index);
    });
  }

  void _saveTask() {
    if (_formKey.currentState!.validate()) {
      final taskId = _generateId();
      final task = Task(
        id: taskId,
        title: _titleController.text,
        description: '', // Optional for now
        deadline: _deadline,
        subTasks: _slices
            .map(
              (e) => SubTask(
                id: e.id,
                parentId: taskId,
                title: e.title, // Logic update needed to capture text
                deadline: e.deadline,
              ),
            )
            .toList(),
      );

      Provider.of<TaskProvider>(context, listen: false).addTask(task);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text("New Goal"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Main Task
            TextFormField(
              controller: _titleController,
              style: const TextStyle(
                color: Color.fromARGB(255, 15, 15, 15),
                fontSize: 20,
              ),
              decoration: const InputDecoration(
                labelText: "What's the big goal?",
                hintText: "e.g., Final Research Project",
                prefixIcon: Icon(Icons.flag, color: AppColors.secondary),
              ),
              validator: (v) => v!.isEmpty ? "Please enter a title" : null,
            ),
            const SizedBox(height: 24),

            // Deadline Picker
            InkWell(
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: _deadline,
                  firstDate: DateTime.now(),
                  lastDate: DateTime(2030),
                );
                if (d != null) setState(() => _deadline = d);
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_month, color: Colors.white70),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Deadline",
                          style: TextStyle(color: Colors.white54, fontSize: 12),
                        ),
                        Text(
                          DateFormat.yMMMd().format(_deadline),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Salami Slicer Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Slice it! (Salami Method)",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: _addSlice,
                  icon: const Icon(
                    Icons.add_circle,
                    color: AppColors.secondary,
                  ),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.only(bottom: 16),
              child: Text(
                "Break down your goal into small, manageable bites.",
                style: TextStyle(color: Colors.white54, fontSize: 13),
              ),
            ),

            ..._slices.asMap().entries.map((entry) {
              int idx = entry.key;
              SubTask slice = entry.value;
              return Card(
                color: AppColors.surface,
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              initialValue: slice.title,
                              style: const TextStyle(
                                color: Color.fromARGB(255, 19, 18, 18),
                              ),
                              decoration: InputDecoration(
                                hintText:
                                    "Slice ${idx + 1} (e.g., Literature Review)",
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                              ),
                              onChanged: (v) {
                                // Direct mutation is bad practice usually but needed for this simple list logic
                                // Ideally use controllers or proper state
                                _slices[idx] = SubTask(
                                  id: slice.id,
                                  parentId: slice.parentId, // Temp
                                  title: v,
                                  deadline: slice.deadline,
                                );
                              },
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.close,
                              color: Colors.white30,
                              size: 20,
                            ),
                            onPressed: () => _removeSlice(idx),
                          ),
                        ],
                      ),
                      const Divider(color: Colors.white10),
                      InkWell(
                        onTap: () async {
                          final d = await showDatePicker(
                            context: context,
                            initialDate: slice.deadline ?? DateTime.now(),
                            firstDate: DateTime.now(),
                            lastDate: DateTime(2030),
                          );
                          if (d != null) {
                            setState(() {
                              _slices[idx] = SubTask(
                                id: slice.id,
                                parentId: slice.parentId,
                                title: _slices[idx].title,
                                deadline: d,
                              );
                            });
                          }
                        },
                        child: Row(
                          children: [
                            const Icon(
                              Icons.event,
                              size: 16,
                              color: Colors.white54,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              slice.deadline != null
                                  ? DateFormat.MMMd().format(slice.deadline!)
                                  : "Set Date",
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),

            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: _saveTask,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondary,
                foregroundColor: AppColors.onSecondary,
                padding: const EdgeInsets.all(16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                "Create Goal",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
