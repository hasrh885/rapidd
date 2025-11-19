import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';

final authServiceProvider = Provider<AuthService>((ref) {
  final service = AuthService();
  service.initialize();
  return service;
});

final authStateProvider = StreamProvider<UserModel?>((ref) {
  final authService = ref.watch(authServiceProvider);
  return authService.authStateChanges;
});

class AuthViewModel extends StateNotifier<AsyncValue<UserModel?>> {
  final AuthService _authService;

  AuthViewModel(this._authService) : super(const AsyncValue.loading()) {
    _init();
  }

  void _init() async {
    await _authService.initialize();
    final user = _authService.currentUser;
    state = AsyncValue.data(user);
    
    _authService.authStateChanges.listen((user) {
      state = AsyncValue.data(user);
    });
  }

  Future<void> signInAnonymously() async {
    try {
      state = const AsyncValue.loading();
      final user = await _authService.signInAnonymously();
      state = AsyncValue.data(user);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
      rethrow;
    }
  }

  Future<void> signInWithEmail(String email, String password) async {
    try {
      state = const AsyncValue.loading();
      final user = await _authService.signInWithEmail(email, password);
      state = AsyncValue.data(user);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
      rethrow;
    }
  }

  Future<void> registerWithEmail(
    String email,
    String password,
    String? displayName,
  ) async {
    try {
      state = const AsyncValue.loading();
      final user = await _authService.registerWithEmail(email, password, displayName);
      state = AsyncValue.data(user);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
      rethrow;
    }
  }

  Future<void> signOut() async {
    try {
      await _authService.signOut();
      state = const AsyncValue.data(null);
    } catch (e) {
      rethrow;
    }
  }
}

final authViewModelProvider =
    StateNotifierProvider<AuthViewModel, AsyncValue<UserModel?>>((ref) {
  final authService = ref.watch(authServiceProvider);
  return AuthViewModel(authService);
});

