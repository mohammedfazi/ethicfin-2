import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ethinfin/core/constants/app_colors.dart';
import 'package:ethinfin/core/constants/app_text_style.dart';
import 'package:ethinfin/providers/task_provider.dart';

class SyncBadge extends StatelessWidget {
  const SyncBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();

    String label;
    Color color;
    IconData icon;

    if (provider.isSyncing) {
      label = 'Syncing';
      color = AppColors.syncPending;
      icon = Icons.sync_rounded;
    } else if (!provider.isOnline) {
      label = 'Offline';
      color = AppColors.syncOffline;
      icon = Icons.cloud_off_rounded;
    } else if (provider.pendingSyncCount > 0) {
      label = '${provider.pendingSyncCount} pending';
      color = AppColors.syncPending;
      icon = Icons.cloud_queue_rounded;
    } else {
      label = 'Synced';
      color = AppColors.syncOnline;
      icon = Icons.cloud_done_rounded;
    }

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: provider.isOnline ? provider.syncTasks : null,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (provider.isSyncing)
                SizedBox(
                  height: 14,
                  width: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: color,
                  ),
                )
              else
                Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Text(
                label,
                style: AppTextStyle.commonstyle(
                  size: 12,
                  weight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
