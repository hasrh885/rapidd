import 'dart:async';
import '../models/task_model.dart';
import 'local_storage_service.dart';

class TaskService {
  final LocalStorageService _storage = LocalStorageService();
  final StreamController<List<TaskModel>> _tasksController =
      StreamController<List<TaskModel>>.broadcast();
  String? _currentUserId;

  void setCurrentUserId(String? userId) {
    _currentUserId = userId;
    _refreshTasks();
  }

  String? get currentUserId => _currentUserId;

  Future<void> _refreshTasks() async {
    final tasks = await getAllTasksSync();
    _tasksController.add(tasks);
  }

  Future<List<TaskModel>> getAllTasksSync() async {
    final userId = currentUserId;
    if (userId == null) return [];

    final allTasks = await _storage.getTasks();
    return allTasks
        .where((task) =>
            task.ownerId == userId || task.sharedWith.contains(userId))
        .toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  // Stream of all tasks (owned + shared) - real-time updates
  Stream<List<TaskModel>> getAllTasks() {
    _refreshTasks();
    return _tasksController.stream;
  }

  // Stream of tasks owned by current user
  Stream<List<TaskModel>> getMyTasks() {
    final userId = currentUserId;
    if (userId == null) return Stream.value([]);

    return getAllTasks().map((tasks) =>
        tasks.where((task) => task.ownerId == userId).toList());
  }

  // Stream of tasks shared with current user
  Stream<List<TaskModel>> getSharedTasks() {
    final userId = currentUserId;
    if (userId == null) return Stream.value([]);

    return getAllTasks().map((tasks) =>
        tasks.where((task) => task.sharedWith.contains(userId)).toList());
  }

  // Create a new task
  Future<TaskModel> createTask({
    required String title,
    required String description,
  }) async {
    final userId = currentUserId;
    if (userId == null) {
      throw Exception('User not authenticated');
    }

    final task = TaskModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      description: description,
      isCompleted: false,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      ownerId: userId,
      sharedWith: [],
      ownerEmail: await _getUserEmail(userId),
    );

    await _storage.addTask(task);
    await _refreshTasks();
    return task;
  }

  // Update a task
  Future<void> updateTask(TaskModel task) async {
    final userId = currentUserId;
    if (userId == null) {
      throw Exception('User not authenticated');
    }

    // Check if user has permission (owner or shared user)
    if (task.ownerId != userId && !task.sharedWith.contains(userId)) {
      throw Exception('Permission denied');
    }

    final updatedTask = task.copyWith(updatedAt: DateTime.now());
    await _storage.updateTask(updatedTask);
    await _refreshTasks();
  }

  // Delete a task
  Future<void> deleteTask(String taskId) async {
    final userId = currentUserId;
    if (userId == null) {
      throw Exception('User not authenticated');
    }

    final tasks = await _storage.getTasks();
    final task = tasks.firstWhere(
      (t) => t.id == taskId,
      orElse: () => throw Exception('Task not found'),
    );

    if (task.ownerId != userId) {
      throw Exception('Only owner can delete task');
    }

    await _storage.deleteTask(taskId);
    await _refreshTasks();
  }

  // Share task with user by email
  Future<void> shareTaskWithUser(String taskId, String userEmail) async {
    final userId = currentUserId;
    if (userId == null) {
      throw Exception('User not authenticated');
    }

    final tasks = await _storage.getTasks();
    final taskIndex = tasks.indexWhere((t) => t.id == taskId);
    if (taskIndex == -1) {
      throw Exception('Task not found');
    }

    final task = tasks[taskIndex];
    if (task.ownerId != userId) {
      throw Exception('Only owner can share task');
    }

    // Find user by email
    final sharedUser = await _storage.getUserByEmail(userEmail);
    if (sharedUser == null) {
      throw Exception('User not found. Please make sure the user has signed up.');
    }

    final sharedWithEmails = Map<String, String>.from(task.sharedWithEmails ?? {});
    sharedWithEmails[sharedUser.id] = userEmail;

    final updatedSharedWith = List<String>.from(task.sharedWith);
    if (!updatedSharedWith.contains(sharedUser.id)) {
      updatedSharedWith.add(sharedUser.id);
    }

    final updatedTask = task.copyWith(
      sharedWith: updatedSharedWith,
      sharedWithEmails: sharedWithEmails,
      updatedAt: DateTime.now(),
    );

    await _storage.updateTask(updatedTask);
    await _refreshTasks();
  }

  // Remove user from shared list
  Future<void> unshareTaskWithUser(String taskId, String userId) async {
    final currentUserId = this.currentUserId;
    if (currentUserId == null) {
      throw Exception('User not authenticated');
    }

    final tasks = await _storage.getTasks();
    final taskIndex = tasks.indexWhere((t) => t.id == taskId);
    if (taskIndex == -1) {
      throw Exception('Task not found');
    }

    final task = tasks[taskIndex];
    if (task.ownerId != currentUserId) {
      throw Exception('Only owner can unshare task');
    }

    final updatedSharedWith = List<String>.from(task.sharedWith)..remove(userId);
    final sharedWithEmails = Map<String, String>.from(task.sharedWithEmails ?? {})..remove(userId);

    final updatedTask = task.copyWith(
      sharedWith: updatedSharedWith,
      sharedWithEmails: sharedWithEmails,
      updatedAt: DateTime.now(),
    );

    await _storage.updateTask(updatedTask);
    await _refreshTasks();
  }

  Future<String?> _getUserEmail(String userId) async {
    final users = await _storage.getUsers();
    try {
      return users.firstWhere((u) => u.id == userId).email;
    } catch (e) {
      return null;
    }
  }

  void dispose() {
    _tasksController.close();
  }
}
