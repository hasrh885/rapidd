import 'package:share_plus/share_plus.dart';
import '../models/task_model.dart';

class ShareService {
  // Share task via email and other media
  Future<void> shareTask(TaskModel task, {String? message}) async {
    final shareText = message ??
        'Check out this task: ${task.title}\n\n${task.description}\n\nTask ID: ${task.id}';

    await Share.share(
      shareText,
      subject: 'Shared Task: ${task.title}',
    );
  }

  // Share task link (for future implementation with deep linking)
  Future<void> shareTaskLink(TaskModel task) async {
    final link = 'rapidd://task/${task.id}';
    final shareText = 'Check out this shared task: ${task.title}\n\n$link';

    await Share.share(
      shareText,
      subject: 'Shared Task: ${task.title}',
    );
  }
}

