import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/task_model.dart';
import '../viewmodels/task_viewmodel.dart';
import '../widgets/custom_input_field.dart';
import '../utils/responsive.dart';
import '../utils/page_transitions.dart';
import '../viewmodels/auth_viewmodel.dart';
import 'share_task_view.dart';

class TaskDetailView extends ConsumerStatefulWidget {
  final TaskModel task;

  const TaskDetailView({super.key, required this.task});

  @override
  ConsumerState<TaskDetailView> createState() => _TaskDetailViewState();
}

class _TaskDetailViewState extends ConsumerState<TaskDetailView> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TaskModel _currentTask;
  bool _isEditing = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _currentTask = widget.task;
    _titleController = TextEditingController(text: widget.task.title);
    _descriptionController =
        TextEditingController(text: widget.task.description);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _saveTask() async {
    setState(() {
      _isSaving = true;
    });

    try {
      final updatedTask = _currentTask.copyWith(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
      );

      await ref.read(taskViewModelProvider.notifier).updateTask(updatedTask);
      setState(() {
        _currentTask = updatedTask;
        _isEditing = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Task updated successfully'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Future<void> _deleteTask() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task'),
        content: const Text('Are you sure you want to delete this task?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await ref.read(taskViewModelProvider.notifier).deleteTask(_currentTask.id);
        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Task deleted successfully'),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: ${e.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final taskAsync = ref.watch(tasksStreamProvider);
    final isMobile = Responsive.isMobile(context);
    final currentUserId = ref.read(authServiceProvider).currentUser?.id;

    // Update task from stream if available
    taskAsync.whenData((tasks) {
      final updatedTask = tasks.firstWhere(
        (t) => t.id == _currentTask.id,
        orElse: () => _currentTask,
      );
      if (updatedTask.id == _currentTask.id &&
          updatedTask.updatedAt != _currentTask.updatedAt) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            setState(() {
              _currentTask = updatedTask;
              if (!_isEditing) {
                _titleController.text = updatedTask.title;
                _descriptionController.text = updatedTask.description;
              }
            });
          }
        });
      }
    });

    final isOwner = _currentTask.ownerId == currentUserId;
    final canEdit = isOwner || _currentTask.sharedWith.contains(currentUserId ?? '');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Details'),
        actions: [
          if (canEdit && !_isEditing)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => setState(() => _isEditing = true),
              tooltip: 'Edit',
            ),
          if (_isEditing)
            IconButton(
              icon: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              onPressed: _isSaving ? null : _saveTask,
              tooltip: 'Save',
            ),
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () {
                setState(() {
                  _isEditing = false;
                  _titleController.text = _currentTask.title;
                  _descriptionController.text = _currentTask.description;
                });
              },
              tooltip: 'Cancel',
            ),
          if (isOwner)
            IconButton(
              icon: const Icon(Icons.share),
              onPressed: () {
                Navigator.push(
                  context,
                  PageTransitions.slideUp(ShareTaskView(task: _currentTask)),
                );
              },
              tooltip: 'Share',
            ),
          if (isOwner)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _deleteTask,
              tooltip: 'Delete',
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: Responsive.getPadding(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Completion status
            Row(
              children: [
                Checkbox(
                  value: _currentTask.isCompleted,
                  onChanged: canEdit
                      ? (value) {
                          ref
                              .read(taskViewModelProvider.notifier)
                              .toggleTaskCompletion(_currentTask);
                        }
                      : null,
                ),
                Text(
                  _currentTask.isCompleted ? 'Completed' : 'Pending',
                  style: TextStyle(
                    fontSize: isMobile ? 16 : 18,
                    fontWeight: FontWeight.bold,
                    color: _currentTask.isCompleted
                        ? Colors.green
                        : Colors.orange,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Title
            if (_isEditing)
              CustomInputField(
                label: 'Title',
                controller: _titleController,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Title cannot be empty';
                  }
                  return null;
                },
              )
            else
              Text(
                _currentTask.title,
                style: TextStyle(
                  fontSize: isMobile ? 24 : 28,
                  fontWeight: FontWeight.bold,
                  decoration: _currentTask.isCompleted
                      ? TextDecoration.lineThrough
                      : null,
                ),
              ),
            const SizedBox(height: 16),
            // Description
            if (_isEditing)
              CustomInputField(
                label: 'Description',
                controller: _descriptionController,
                maxLines: 5,
              )
            else
              Text(
                _currentTask.description.isEmpty
                    ? 'No description'
                    : _currentTask.description,
                style: TextStyle(
                  fontSize: isMobile ? 16 : 18,
                  color: _currentTask.description.isEmpty
                      ? Colors.grey
                      : null,
                  decoration: _currentTask.isCompleted
                      ? TextDecoration.lineThrough
                      : null,
                ),
              ),
            const SizedBox(height: 32),
            // Metadata
            _buildMetadataSection(),
            const SizedBox(height: 24),
            // Shared users
            if (_currentTask.sharedWith.isNotEmpty) _buildSharedUsersSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildMetadataSection() {
    final isMobile = Responsive.isMobile(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Details',
          style: TextStyle(
            fontSize: isMobile ? 18 : 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        _MetadataItem(
          icon: Icons.person,
          label: 'Owner',
          value: _currentTask.ownerEmail ?? 'Unknown',
        ),
        const SizedBox(height: 8),
        _MetadataItem(
          icon: Icons.access_time,
          label: 'Created',
          value: _formatDate(_currentTask.createdAt),
        ),
        const SizedBox(height: 8),
        _MetadataItem(
          icon: Icons.update,
          label: 'Last Updated',
          value: _formatDate(_currentTask.updatedAt),
        ),
      ],
    );
  }

  Widget _buildSharedUsersSection() {
    final isMobile = Responsive.isMobile(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Shared With',
          style: TextStyle(
            fontSize: isMobile ? 18 : 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ...(_currentTask.sharedWithEmails?.entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    const Icon(Icons.person_outline, size: 20),
                    const SizedBox(width: 8),
                    Text(entry.value),
                  ],
                ),
              );
            }) ??
            []),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}

class _MetadataItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _MetadataItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey.shade600),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey.shade600,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

