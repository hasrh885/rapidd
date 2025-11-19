import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/task_model.dart';
import '../services/task_service.dart';
import '../services/share_service.dart';
import 'auth_viewmodel.dart';

// Providers
final taskServiceProvider = Provider<TaskService>((ref) {
  final taskService = TaskService();
  // Set current user ID when auth state changes
  ref.listen(authViewModelProvider, (previous, next) {
    final userId = next.valueOrNull?.id;
    taskService.setCurrentUserId(userId);
  });
  // Initialize with current user if available
  final currentUser = ref.read(authViewModelProvider).valueOrNull;
  if (currentUser != null) {
    taskService.setCurrentUserId(currentUser.id);
  }
  return taskService;
});
final shareServiceProvider = Provider<ShareService>((ref) => ShareService());

// Tasks stream provider
final tasksStreamProvider = StreamProvider<List<TaskModel>>((ref) {
  final taskService = ref.watch(taskServiceProvider);
  return taskService.getAllTasks();
});

// My tasks provider
final myTasksProvider = StreamProvider<List<TaskModel>>((ref) {
  final taskService = ref.watch(taskServiceProvider);
  return taskService.getMyTasks();
});

// Shared tasks provider
final sharedTasksProvider = StreamProvider<List<TaskModel>>((ref) {
  final taskService = ref.watch(taskServiceProvider);
  return taskService.getSharedTasks();
});

// Task ViewModel
class TaskViewModel extends StateNotifier<AsyncValue<List<TaskModel>>> {
  final TaskService _taskService;
  final ShareService _shareService;

  TaskViewModel(this._taskService, this._shareService)
      : super(const AsyncValue.loading()) {
    loadTasks();
  }

  void loadTasks() {
    state = const AsyncValue.loading();
    _taskService.getAllTasks().listen(
      (tasks) {
        state = AsyncValue.data(tasks);
      },
      onError: (error, stackTrace) {
        state = AsyncValue.error(error, stackTrace);
      },
    );
  }

  Future<void> createTask({
    required String title,
    required String description,
  }) async {
    try {
      await _taskService.createTask(
        title: title,
        description: description,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateTask(TaskModel task) async {
    try {
      await _taskService.updateTask(task);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> toggleTaskCompletion(TaskModel task) async {
    try {
      final updatedTask = task.copyWith(
        isCompleted: !task.isCompleted,
      );
      await _taskService.updateTask(updatedTask);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteTask(String taskId) async {
    try {
      await _taskService.deleteTask(taskId);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> shareTask(TaskModel task, {String? message}) async {
    try {
      await _shareService.shareTask(task, message: message);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> shareTaskWithUser(String taskId, String userEmail) async {
    try {
      await _taskService.shareTaskWithUser(taskId, userEmail);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> unshareTaskWithUser(String taskId, String userId) async {
    try {
      await _taskService.unshareTaskWithUser(taskId, userId);
    } catch (e) {
      rethrow;
    }
  }
}

final taskViewModelProvider =
    StateNotifierProvider<TaskViewModel, AsyncValue<List<TaskModel>>>((ref) {
  final taskService = ref.watch(taskServiceProvider);
  final shareService = ref.watch(shareServiceProvider);
  return TaskViewModel(taskService, shareService);
});

