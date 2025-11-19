import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/task_model.dart';
import '../utils/responsive.dart';
import '../viewmodels/task_viewmodel.dart';
import '../viewmodels/auth_viewmodel.dart';

class TaskItemWidget extends ConsumerWidget {
  final TaskModel task;
  final VoidCallback? onTap;
  final VoidCallback? onShare;

  const TaskItemWidget({
    super.key,
    required this.task,
    this.onTap,
    this.onShare,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMobile = Responsive.isMobile(context);
    final taskViewModel = ref.read(taskViewModelProvider.notifier);
    final currentUserId = ref.read(authServiceProvider).currentUser?.id;

    final isOwner = task.ownerId == currentUserId;
    final isShared = task.sharedWith.contains(currentUserId ?? '');

    return Card(
      margin: EdgeInsets.symmetric(
        horizontal: isMobile ? 8.0 : 12.0,
        vertical: isMobile ? 6.0 : 8.0,
      ),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(isMobile ? 12.0 : 16.0),
          child: Row(
            children: [
              // Checkbox
              Checkbox(
                value: task.isCompleted,
                onChanged: (value) {
                  taskViewModel.toggleTaskCompletion(task);
                },
              ),
              const SizedBox(width: 12),
              // Task content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        fontSize: isMobile ? 16.0 : 18.0,
                        fontWeight: FontWeight.bold,
                        decoration: task.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                        color: task.isCompleted
                            ? Colors.grey
                            : null,
                      ),
                    ),
                    if (task.description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        task.description,
                        style: TextStyle(
                          fontSize: isMobile ? 14.0 : 16.0,
                          color: Colors.grey.shade600,
                          decoration: task.isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        if (isOwner)
                          Chip(
                            label: const Text('Owner'),
                            backgroundColor: Colors.blue.shade100,
                            labelStyle: TextStyle(
                              fontSize: isMobile ? 10.0 : 12.0,
                              color: Colors.blue.shade900,
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: isMobile ? 6.0 : 8.0,
                              vertical: isMobile ? 2.0 : 4.0,
                            ),
                          ),
                        if (isShared && !isOwner)
                          Chip(
                            label: const Text('Shared'),
                            backgroundColor: Colors.green.shade100,
                            labelStyle: TextStyle(
                              fontSize: isMobile ? 10.0 : 12.0,
                              color: Colors.green.shade900,
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: isMobile ? 6.0 : 8.0,
                              vertical: isMobile ? 2.0 : 4.0,
                            ),
                          ),
                        if (task.sharedWith.isNotEmpty) ...[
                          const SizedBox(width: 4),
                          Icon(
                            Icons.people,
                            size: isMobile ? 14.0 : 16.0,
                            color: Colors.grey.shade600,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            '${task.sharedWith.length}',
                            style: TextStyle(
                              fontSize: isMobile ? 12.0 : 14.0,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              // Share button
              if (isOwner)
                IconButton(
                  icon: const Icon(Icons.share),
                  onPressed: onShare,
                  tooltip: 'Share task',
                ),
            ],
          ),
        ),
      ),
    );
  }
}

