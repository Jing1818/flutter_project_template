import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../core/models/mood_record.dart';

part 'profile_event.dart';
part 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc() : super(const ProfileState()) {
    on<LoadProfileData>(_onLoadProfileData);
    on<TogglePrivacyLock>(_onTogglePrivacyLock);
  }

  Future<void> _onLoadProfileData(
    LoadProfileData event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));

    // Load Privacy Settings
    final prefs = await SharedPreferences.getInstance();
    final isPrivacyLockEnabled =
        prefs.getBool('is_privacy_lock_enabled') ?? false;

    // Load Stats
    final records = await DatabaseHelper.instance.readAllRecords();
    final recordCount = records.length;
    final healedCount =
        records.where((r) => r.coreMood == '开心' || r.coreMood == '平静').length;

    // Echo count: Total number of received echo notifications
    final echoCount = prefs.getInt('received_echo_count') ?? 0;

    // Load Recent Moods (Last 14 days)
    final now = DateTime.now();
    final recentMoods = records.where((r) {
      final diff = now.difference(r.createTime).inDays;
      return diff < 14;
    }).toList();
    // Sort by time descending (newest first)
    recentMoods.sort((a, b) => b.createTime.compareTo(a.createTime));

    emit(state.copyWith(
      isLoading: false,
      isPrivacyLockEnabled: isPrivacyLockEnabled,
      recordCount: recordCount,
      healedCount: healedCount,
      echoCount: echoCount,
      recentMoods: recentMoods,
    ));
  }

  Future<void> _onTogglePrivacyLock(
    TogglePrivacyLock event,
    Emitter<ProfileState> emit,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_privacy_lock_enabled', event.isEnabled);
    emit(state.copyWith(isPrivacyLockEnabled: event.isEnabled));
  }
}
