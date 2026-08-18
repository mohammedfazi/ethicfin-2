import 'package:flutter/material.dart';
import 'package:ethinfin/core/constants/app_colors.dart';
import 'package:ethinfin/core/constants/app_text_style.dart';
import 'package:ethinfin/data/models/task_model.dart';

class PriorityChip extends StatelessWidget {
  const PriorityChip({super.key, required this.priority});

  final TaskPriority priority;

  @override
  Widget build(BuildContext context) {
    final color = switch (priority) {
      TaskPriority.high => AppColors.highPriority,
      TaskPriority.medium => AppColors.mediumPriority,
      TaskPriority.low => AppColors.lowPriority,
    };

    final bg = switch (priority) {
      TaskPriority.high => AppColors.errorLight,
      TaskPriority.medium => AppColors.warningLight,
      TaskPriority.low => AppColors.infoLight,
    };

    final label = switch (priority) {
      TaskPriority.high => 'High',
      TaskPriority.medium => 'Medium',
      TaskPriority.low => 'Low',
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: AppTextStyle.commonstyle(
          size: 12,
          weight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
