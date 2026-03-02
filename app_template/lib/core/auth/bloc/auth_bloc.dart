import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  bool _isPrivacyLockEnabled = false;

  AuthBloc() : super(AuthInitial()) {
    on<AuthAppStarted>(_onAppStarted);
    on<AuthUnlocked>(_onUnlocked);
    on<AuthLockRequested>(_onLockRequested);
    on<AuthPrivacyToggle>(_onPrivacyToggle);
  }

  Future<void> _onAppStarted(
    AuthAppStarted event,
    Emitter<AuthState> emit,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    _isPrivacyLockEnabled = prefs.getBool('is_privacy_lock_enabled') ?? false;

    if (_isPrivacyLockEnabled) {
      emit(AuthLocked(isInitial: true));
    } else {
      emit(AuthAuthenticated());
    }
  }

  void _onUnlocked(AuthUnlocked event, Emitter<AuthState> emit) {
    emit(AuthAuthenticated());
  }

  void _onLockRequested(AuthLockRequested event, Emitter<AuthState> emit) {
    if (_isPrivacyLockEnabled) {
      emit(AuthLocked(isInitial: false));
    }
  }

  Future<void> _onPrivacyToggle(
    AuthPrivacyToggle event,
    Emitter<AuthState> emit,
  ) async {
    _isPrivacyLockEnabled = event.isEnabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_privacy_lock_enabled', event.isEnabled);
    
    // Note: We don't change state here immediately because toggling happens inside settings page
    // The state change to Locked only happens on app restart or background->foreground
  }
}