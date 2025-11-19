import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/task_model.dart';
import '../viewmodels/task_viewmodel.dart';
import '../widgets/custom_input_field.dart';
import '../utils/responsive.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../utils/email_validator.dart';

class ShareTaskView extends ConsumerStatefulWidget {
  final TaskModel task;

  const ShareTaskView({super.key, required this.task});

  @override
  ConsumerState<ShareTaskView> createState() => _ShareTaskViewState();
}

class _ShareTaskViewState extends ConsumerState<ShareTaskView> {
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isSharing = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _shareViaEmail() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSharing = true;
    });

    try {
      await ref.read(taskViewModelProvider.notifier).shareTaskWithUser(
            widget.task.id,
            _emailController.text.trim(),
          );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Task shared successfully'),
          ),
        );
        _emailController.clear();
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
          _isSharing = false;
        });
      }
    }
  }

  Future<void> _shareViaOtherMedia() async {
    try {
      await ref.read(taskViewModelProvider.notifier).shareTask(
            widget.task,
            message: 'Check out this task: ${widget.task.title}\n\n${widget.task.description}',
          );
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

  Future<void> _unshareTask(String userId) async {
    try {
      await ref.read(taskViewModelProvider.notifier).unshareTaskWithUser(
            widget.task.id,
            userId,
          );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('User removed from shared list'),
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

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final currentUserId = ref.read(authServiceProvider).currentUser?.id;
    final isOwner = widget.task.ownerId == currentUserId;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Share Task'),
      ),
      body: SingleChildScrollView(
        padding: Responsive.getPadding(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Task info card
            Card(
              child: Padding(
                padding: EdgeInsets.all(isMobile ? 16 : 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.task.title,
                      style: TextStyle(
                        fontSize: isMobile ? 20 : 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (widget.task.description.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        widget.task.description,
                        style: TextStyle(
                          fontSize: isMobile ? 14 : 16,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            // Share via email section
            if (isOwner) ...[
              Text(
                'Share via Email',
                style: TextStyle(
                  fontSize: isMobile ? 18 : 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Form(
                key: _formKey,
                child: Row(
                  children: [
                    Expanded(
                      child: CustomInputField(
                        label: 'Email',
                        hint: 'Enter user email',
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        validator: EmailValidator.validate,
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _isSharing ? null : _shareViaEmail,
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          horizontal: isMobile ? 16 : 24,
                          vertical: isMobile ? 16 : 20,
                        ),
                      ),
                      child: _isSharing
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Share'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],
            // Share via other media
            Text(
              'Share via Other Media',
              style: TextStyle(
                fontSize: isMobile ? 18 : 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _shareViaOtherMedia,
              icon: const Icon(Icons.share),
              label: const Text('Share via Email, SMS, etc.'),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(
                  vertical: isMobile ? 16 : 18,
                ),
              ),
            ),
            const SizedBox(height: 32),
            // Shared users list
            if (widget.task.sharedWith.isNotEmpty) ...[
              Text(
                'Shared With',
                style: TextStyle(
                  fontSize: isMobile ? 18 : 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              ...widget.task.sharedWithEmails?.entries.map((entry) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: const Icon(Icons.person),
                        title: Text(entry.value),
                        trailing: isOwner
                            ? IconButton(
                                icon: const Icon(Icons.close),
                                onPressed: () => _unshareTask(entry.key),
                                tooltip: 'Remove',
                              )
                            : null,
                      ),
                    );
                  }) ??
                  [],
            ],
          ],
        ),
      ),
    );
  }
}

