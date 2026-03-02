part of 'auth_bloc.dart';

@immutable
abstract class AuthState {}

class AuthInitial extends AuthState {}

class AuthAuthenticated extends AuthState {}

class AuthLocked extends AuthState {
  final bool isInitial;
  AuthLocked({this.isInitial = false});
}

class AuthUnauthenticated extends AuthState {}
