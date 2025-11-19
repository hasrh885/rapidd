import 'dart:async';
import 'package:uuid/uuid.dart';
import '../models/user_model.dart';
import 'local_storage_service.dart';

class AuthService {
  final LocalStorageService _storage = LocalStorageService();
  final _uuid = const Uuid();
  UserModel? _currentUser;
  final StreamController<UserModel?> _authController = StreamController<UserModel?>.broadcast();

  UserModel? get currentUser => _currentUser;

  Stream<UserModel?> get authStateChanges => _authController.stream;

  Future<void> _loadCurrentUser() async {
    _currentUser = await _storage.getCurrentUser();
  }

  // Sign in anonymously (for demo purposes)
  Future<UserModel> signInAnonymously() async {
    final userId = _uuid.v4();
    final user = UserModel(
      id: userId,
      email: 'anonymous_$userId@example.com',
      displayName: 'Guest User',
    );

    await _storage.addUser(user);
    await _storage.setCurrentUser(user);
    _currentUser = user;
    _authController.add(user);
    return user;
  }

  // Sign in with email
  Future<UserModel> signInWithEmail(String email, String password) async {
    await _loadCurrentUser();
    
    final user = await _storage.getUserByEmail(email);
    if (user == null) {
      throw Exception('Invalid email or password');
    }

    // Verify password
    final storedPassword = await _storage.getPassword(user.id);
    if (storedPassword == null || storedPassword != password) {
      throw Exception('Invalid email or password');
    }

    await _storage.setCurrentUser(user);
    _currentUser = user;
    _authController.add(user);
    return user;
  }

  // Register with email
  Future<UserModel> registerWithEmail(
    String email,
    String password,
    String? displayName,
  ) async {
    // Check if user already exists
    final existingUser = await _storage.getUserByEmail(email);
    if (existingUser != null) {
      throw Exception('User with this email already exists');
    }

    final userId = _uuid.v4();
    final user = UserModel(
      id: userId,
      email: email,
      displayName: displayName,
    );

    // Store user and password
    await _storage.addUser(user);
    await _storage.savePassword(userId, password);
    await _storage.setCurrentUser(user);
    _currentUser = user;
    _authController.add(user);
    return user;
  }

  // Sign out
  Future<void> signOut() async {
    await _storage.setCurrentUser(null);
    _currentUser = null;
    _authController.add(null);
  }

  // Initialize - load current user
  Future<void> initialize() async {
    await _loadCurrentUser();
    _authController.add(_currentUser);
  }

  void dispose() {
    _authController.close();
  }
}
