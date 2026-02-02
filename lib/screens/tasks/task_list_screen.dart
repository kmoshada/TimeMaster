import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/app_colors.dart';
import '../../providers/task_provider.dart';
import '../../models/task.dart';
import 'add_task_screen.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => Provider.of<TaskProvider>(context, listen: false).loadTasks(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text("My Tasks"),
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.textHeading),
            onPressed: () =>
                Provider.of<TaskProvider>(context, listen: false).loadTasks(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddTaskScreen()),
        ),
        backgroundColor: AppColors.secondary,
        child: const Icon(Icons.add, color: AppColors.onSecondary),
      ),
      body: Consumer<TaskProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.tasks.isEmpty) {
            return _buildEmptyState();
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: provider.tasks.length,
            separatorBuilder: (ctx, i) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final task = provider.tasks[index];
              return _buildTaskCard(task);
            },
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.assignment_turned_in_outlined,
            size: 64,
            color: AppColors.primaryContainer,
          ),
          const SizedBox(height: 16),
          Text(
            "No tasks yet",
            style: TextStyle(
              color: AppColors.textHeading.withOpacity(0.7),
              fontSize: 18,
            ),
          ),
          Text(
            "Tap + to slice your work!",
            style: TextStyle(color: AppColors.textLight),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskCard(Task task) {
    final provider = context.read<TaskProvider>();
    final progress = provider.getTaskProgress(task);
    final hasSubTasks = task.subTasks.isNotEmpty;

    return Card(
      elevation: 0,
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: task.isCompleted
              ? AppColors.success.withOpacity(0.3)
              : AppColors.surfaceVariant,
          width: 1.5,
        ),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: Checkbox(
            value: task.isCompleted,
            activeColor: AppColors.success,
            shape: const CircleBorder(),
            onChanged: (v) {
              provider.toggleTaskCompletion(task);
            },
          ),
          title: Text(
            task.title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              decoration: task.isCompleted ? TextDecoration.lineThrough : null,
              color: task.isCompleted
                  ? AppColors.textLight
                  : AppColors.textHeading,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today,
                    size: 14,
                    color: AppColors.textLight,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    DateFormat.MMMd().format(task.deadline),
                    style: TextStyle(color: AppColors.textLight, fontSize: 12),
                  ),
                  if (task.priority > 1) ...[
                    const SizedBox(width: 8),
                    Icon(Icons.priority_high, color: AppColors.error, size: 16),
                  ],
                ],
              ),
              if (hasSubTasks) ...[
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: progress,
                  backgroundColor: AppColors.primaryContainer,
                  color: progress == 1.0
                      ? AppColors.success
                      : AppColors.secondary,
                  minHeight: 4,
                  borderRadius: BorderRadius.circular(2),
                ),
                const SizedBox(height: 4),
                Text(
                  "${(progress * 100).toInt()}% Done",
                  style: TextStyle(color: AppColors.textLight, fontSize: 10),
                ),
              ],
            ],
          ),
          children: [
            if (hasSubTasks)
              ...task.subTasks.map((subTask) {
                return CheckboxListTile(
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: const EdgeInsets.only(left: 16, right: 16),
                  visualDensity: VisualDensity.compact,
                  title: Text(
                    subTask.title,
                    style: TextStyle(
                      decoration: subTask.isCompleted
                          ? TextDecoration.lineThrough
                          : null,
                      color: subTask.isCompleted
                          ? AppColors.textLight
                          : AppColors.textBody,
                    ),
                  ),
                  subtitle: subTask.deadline != null
                      ? Text(
                          DateFormat.MMMd().format(subTask.deadline!),
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textLight,
                          ),
                        )
                      : null,
                  value: subTask.isCompleted,
                  activeColor: AppColors.secondary,
                  checkColor: AppColors.onSecondary,
                  onChanged: (v) {
                    provider.toggleSubTaskCompletion(task, subTask);
                  },
                );
              }),
            if (!hasSubTasks)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  "No smaller slices for this task.",
                  style: TextStyle(
                    color: AppColors.textLight,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
