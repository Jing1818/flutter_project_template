part of 'profile_bloc.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object> get props => [];
}

class LoadProfileData extends ProfileEvent {}

class TogglePrivacyLock extends ProfileEvent {
  final bool isEnabled;

  const TogglePrivacyLock(this.isEnabled);

  @override
  List<Object> get props => [isEnabled];
}
