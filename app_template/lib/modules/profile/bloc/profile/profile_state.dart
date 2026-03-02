part of 'profile_bloc.dart';

class ProfileState extends Equatable {
  final bool isPrivacyLockEnabled;
  final int recordCount;
  final int healedCount;
  final int echoCount;
  final bool isLoading;
  final List<MoodRecord> recentMoods;

  const ProfileState({
    this.isPrivacyLockEnabled = false,
    this.recordCount = 0,
    this.healedCount = 0,
    this.echoCount = 0,
    this.isLoading = false,
    this.recentMoods = const [],
  });

  ProfileState copyWith({
    bool? isPrivacyLockEnabled,
    int? recordCount,
    int? healedCount,
    int? echoCount,
    bool? isLoading,
    List<MoodRecord>? recentMoods,
  }) {
    return ProfileState(
      isPrivacyLockEnabled: isPrivacyLockEnabled ?? this.isPrivacyLockEnabled,
      recordCount: recordCount ?? this.recordCount,
      healedCount: healedCount ?? this.healedCount,
      echoCount: echoCount ?? this.echoCount,
      isLoading: isLoading ?? this.isLoading,
      recentMoods: recentMoods ?? this.recentMoods,
    );
  }

  @override
  List<Object> get props => [
        isPrivacyLockEnabled,
        recordCount,
        healedCount,
        echoCount,
        isLoading,
        recentMoods,
      ];
}
