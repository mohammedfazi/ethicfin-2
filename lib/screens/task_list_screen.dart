import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ethinfin/core/constants/app_colors.dart';
import 'package:ethinfin/core/constants/app_text_style.dart';
import 'package:ethinfin/data/models/task_model.dart';
import 'package:ethinfin/providers/auth_provider.dart';
import 'package:ethinfin/providers/task_provider.dart';
import 'package:ethinfin/screens/login_screen.dart';
import 'package:ethinfin/screens/task_details_screen.dart';
import 'package:ethinfin/screens/task_form_screen.dart';
import 'package:ethinfin/widgets/empty_view.dart';
import 'package:ethinfin/widgets/error_view.dart';
import 'package:ethinfin/widgets/loading_view.dart';
import 'package:ethinfin/widgets/sync_badge.dart';
import 'package:ethinfin/widgets/task_tile.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _confirmLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            'Logout',
            style: AppTextStyle.titleStyle(
              size: 20,
              color: AppColors.textPrimary,
            ),
          ),
          content: Text(
            'Are you sure you want to logout?',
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
                'Logout',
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

    if (shouldLogout != true || !mounted) return;

    await context.read<AuthProvider>().logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final tasks = provider.visibleTasks;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tasks'),
        actions: [
          const SyncBadge(),
          IconButton(
            tooltip: 'Logout',
            onPressed: _confirmLogout,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const TaskFormScreen()),
          );
        },
        child: const Icon(Icons.add_rounded),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: provider.setSearchQuery,
              decoration: InputDecoration(
                hintText: 'Search by title',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: provider.searchQuery.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _searchController.clear();
                          provider.setSearchQuery('');
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    children: [
                      _FilterChip(
                        label: 'All',
                        selected: provider.filter == TaskFilter.all,
                        onTap: () => provider.setFilter(TaskFilter.all),
                      ),
                      _FilterChip(
                        label: 'Pending',
                        selected: provider.filter == TaskFilter.pending,
                        onTap: () => provider.setFilter(TaskFilter.pending),
                      ),
                      _FilterChip(
                        label: 'Completed',
                        selected: provider.filter == TaskFilter.completed,
                        onTap: () => provider.setFilter(TaskFilter.completed),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<TaskSort>(
                  initialValue: provider.sort,
                  onSelected: provider.setSort,
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: TaskSort.dueDate,
                      child: Text('Sort by due date'),
                    ),
                    PopupMenuItem(
                      value: TaskSort.priority,
                      child: Text('Sort by priority'),
                    ),
                  ],
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.chipBg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.sort_rounded, size: 18, color: AppColors.textPrimary),
                        const SizedBox(width: 4),
                        Text(
                          provider.sort == TaskSort.dueDate ? 'Due' : 'Priority',
                          style: AppTextStyle.commonstyle(
                            size: 13,
                            weight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: _buildBody(provider, tasks)),
        ],
      ),
    );
  }

  Widget _buildBody(TaskProvider provider, List<TaskModel> tasks) {
    if (provider.isLoading && provider.tasks.isEmpty) {
      return const LoadingView();
    }

    if (provider.error != null && provider.tasks.isEmpty) {
      return ErrorView(
        message: provider.error!,
        onRetry: provider.loadTasks,
      );
    }

    if (tasks.isEmpty) {
      final searching = provider.searchQuery.trim().isNotEmpty;
      final filtered = provider.filter != TaskFilter.all;
      return EmptyView(
        title: searching || filtered ? 'No matching tasks' : 'No tasks yet',
        message: searching || filtered
            ? 'Try a different search or filter.'
            : 'Create your first task and it will stay available even without internet.',
        actionLabel: searching || filtered ? null : 'Add task',
        onAction: searching || filtered
            ? null
            : () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TaskFormScreen()),
                );
              },
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: provider.loadTasks,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        itemCount: tasks.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final task = tasks[index];
          return TaskTile(
            task: task,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TaskDetailsScreen(taskId: task.id),
                ),
              );
            },
            onToggle: () => provider.toggleCompleted(task.id),
          );
        },
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.chipBg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: AppTextStyle.commonstyle(
            size: 13,
            weight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
