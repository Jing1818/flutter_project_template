part of 'auth_bloc.dart';

@immutable
abstract class AuthEvent {}

class AuthAppStarted extends AuthEvent {}

class AuthUnlocked extends AuthEvent {}

class AuthLockRequested extends AuthEvent {}

class AuthPrivacyToggle extends AuthEvent {
  final bool isEnabled;
  AuthPrivacyToggle(this.isEnabled);
}
