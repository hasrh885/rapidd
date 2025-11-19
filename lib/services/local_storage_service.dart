import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task_model.dart';
import '../models/user_model.dart';

class LocalStorageService {
  static const String _tasksKey = 'tasks';
  static const String _usersKey = 'users';
  static const String _currentUserKey = 'current_user';
  static const String _passwordsKey = 'user_passwords';

  Future<SharedPreferences> get _prefs async =>
      await SharedPreferences.getInstance();

  // Tasks
  Future<List<TaskModel>> getTasks() async {
    final prefs = await _prefs;
    final tasksJson = prefs.getStringList(_tasksKey) ?? [];
    return tasksJson
        .map((json) => TaskModel.fromJson(jsonDecode(json)))
        .toList();
  }

  Future<void> saveTasks(List<TaskModel> tasks) async {
    final prefs = await _prefs;
    final tasksJson = tasks
        .map((task) => jsonEncode(task.toJson()))
        .toList();
    await prefs.setStringList(_tasksKey, tasksJson);
  }

  Future<void> addTask(TaskModel task) async {
    final tasks = await getTasks();
    tasks.add(task);
    await saveTasks(tasks);
  }

  Future<void> updateTask(TaskModel task) async {
    final tasks = await getTasks();
    final index = tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      tasks[index] = task;
      await saveTasks(tasks);
    }
  }

  Future<void> deleteTask(String taskId) async {
    final tasks = await getTasks();
    tasks.removeWhere((t) => t.id == taskId);
    await saveTasks(tasks);
  }

  // Users
  Future<List<UserModel>> getUsers() async {
    final prefs = await _prefs;
    final usersJson = prefs.getStringList(_usersKey) ?? [];
    return usersJson
        .map((json) => UserModel.fromJson(jsonDecode(json)))
        .toList();
  }

  Future<void> saveUsers(List<UserModel> users) async {
    final prefs = await _prefs;
    final usersJson = users
        .map((user) => jsonEncode(user.toJson()))
        .toList();
    await prefs.setStringList(_usersKey, usersJson);
  }

  Future<void> addUser(UserModel user) async {
    final users = await getUsers();
    if (!users.any((u) => u.id == user.id)) {
      users.add(user);
      await saveUsers(users);
    }
  }

  Future<UserModel?> getUserByEmail(String email) async {
    final users = await getUsers();
    try {
      return users.firstWhere((u) => u.email == email);
    } catch (e) {
      return null;
    }
  }

  // Current User
  Future<UserModel?> getCurrentUser() async {
    final prefs = await _prefs;
    final userJson = prefs.getString(_currentUserKey);
    if (userJson == null) return null;
    return UserModel.fromJson(jsonDecode(userJson));
  }

  Future<void> setCurrentUser(UserModel? user) async {
    final prefs = await _prefs;
    if (user == null) {
      await prefs.remove(_currentUserKey);
    } else {
      await prefs.setString(_currentUserKey, jsonEncode(user.toJson()));
    }
  }

  // Passwords (stored separately for security)
  Future<Map<String, String>> getPasswords() async {
    final prefs = await _prefs;
    final passwordsJson = prefs.getString(_passwordsKey);
    if (passwordsJson == null) return {};
    return Map<String, String>.from(jsonDecode(passwordsJson));
  }

  Future<void> savePassword(String userId, String password) async {
    final passwords = await getPasswords();
    passwords[userId] = password;
    final prefs = await _prefs;
    await prefs.setString(_passwordsKey, jsonEncode(passwords));
  }

  Future<String?> getPassword(String userId) async {
    final passwords = await getPasswords();
    return passwords[userId];
  }

  Future<void> clearAll() async {
    final prefs = await _prefs;
    await prefs.clear();
  }
}

