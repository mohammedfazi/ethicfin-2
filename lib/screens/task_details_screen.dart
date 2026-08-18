import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ethinfin/core/constants/app_colors.dart';
import 'package:ethinfin/core/constants/app_text_style.dart';
import 'package:ethinfin/core/utils/date_helper.dart';
import 'package:ethinfin/data/models/task_model.dart';
import 'package:ethinfin/providers/task_provider.dart';
import 'package:ethinfin/screens/task_form_screen.dart';
import 'package:ethinfin/widgets/priority_chip.dart';

class TaskDetailsScreen extends StatelessWidget {
  const TaskDetailsScreen({super.key, required this.taskId});

  final String taskId;

  Future<void> _confirmDelete(BuildContext context, TaskProvider provider) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            'Delete task',
            style: AppTextStyle.titleStyle(
              size: 20,
              color: AppColors.textPrimary,
            ),
          ),
          content: Text(
            'This task will be removed from this device and synced when you are online.',
            style: AppTextStyle.commonstyle(
              size: 14,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(
                'Cancel',
                style: AppTextStyle.commonstyle(
                  size: 14,
                  weight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(
                'Delete',
                style: AppTextStyle.commonstyle(
                  size: 14,
                  weight: FontWeight.w600,
                  color: AppColors.error,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (shouldDelete == true) {
      await provider.deleteTask(taskId);
      if (context.mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final task = provider.taskById(taskId);

    if (task == null || task.syncStatus == SyncStatus.pendingDelete) {
      return Scaffold(
        appBar: AppBar(title: const Text('Task details')),
        body: Center(
          child: Text(
            'This task is no longer available.',
            style: AppTextStyle.commonstyle(
              size: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      );
    }

    final overdue = DateHelper.isOverdue(task.dueDate, task.isCompleted);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task details'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => TaskFormScreen(task: task)),
              );
            },
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            onPressed: () => _confirmDelete(context, provider),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    PriorityChip(priority: task.priority),
                    const Spacer(),
                    _StatusBadge(isCompleted: task.isCompleted),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  task.title,
                  style: AppTextStyle.titleStyle(
                    size: 24,
                    color: AppColors.textPrimary,
                    decoration: task.isCompleted
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  task.description,
                  style: AppTextStyle.commonstyle(
                    size: 15,
                    height: 1.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _InfoCard(
            icon: Icons.event_rounded,
            label: 'Due date',
            value: DateHelper.formatDate(task.dueDate),
            valueColor: overdue ? AppColors.error : AppColors.textPrimary,
            extra: overdue ? 'Overdue' : null,
          ),
          const SizedBox(height: 12),
          _InfoCard(
            icon: Icons.schedule_rounded,
            label: 'Created',
            value: DateHelper.formatDateTime(task.createdAt),
          ),
          if (task.updatedAt != null) ...[
            const SizedBox(height: 12),
            _InfoCard(
              icon: Icons.update_rounded,
              label: 'Last updated',
              value: DateHelper.formatDateTime(task.updatedAt!),
            ),
          ],
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => provider.toggleCompleted(task.id),
            icon: Icon(
              task.isCompleted ? Icons.replay_rounded : Icons.check_rounded,
            ),
            label: Text(
              task.isCompleted ? 'Mark as pending' : 'Mark as completed',
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.isCompleted});

  final bool isCompleted;

  @override
  Widget build(BuildContext context) {
    final color = isCompleted ? AppColors.completed : AppColors.pending;
    final bg = isCompleted ? AppColors.successLight : AppColors.pendingLight;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isCompleted ? 'Completed' : 'Pending',
        style: AppTextStyle.commonstyle(
          size: 12,
          weight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    this.extra,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final String? extra;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            height: 40,
            width: 40,
            decoration: const BoxDecoration(
              color: AppColors.primaryLight,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTextStyle.commonstyle(
                    size: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: AppTextStyle.commonstyle(
                    size: 15,
                    weight: FontWeight.w600,
                    color: valueColor ?? AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          if (extra != null)
            Text(
              extra!,
              style: AppTextStyle.commonstyle(
                size: 12,
                weight: FontWeight.w600,
                color: AppColors.error,
              ),
            ),
        ],
      ),
    );
  }
}
