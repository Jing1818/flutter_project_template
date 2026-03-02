import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/models/mood_record.dart';

part 'home_event.dart';
part 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final DatabaseHelper _dbHelper;

  HomeBloc({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance,
        super(HomeInitial()) {
    on<HomeLoadRecords>(_onLoadRecords);
    on<HomeDeleteRecord>(_onDeleteRecord);
  }

  Future<void> _onLoadRecords(
    HomeLoadRecords event,
    Emitter<HomeState> emit,
  ) async {
    emit(HomeLoading());
    try {
      final records = await _dbHelper.readAllRecords();
      emit(HomeLoaded(records));
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }

  Future<void> _onDeleteRecord(
    HomeDeleteRecord event,
    Emitter<HomeState> emit,
  ) async {
    try {
      await _dbHelper.delete(event.recordId);
      add(HomeLoadRecords()); // Reload after delete
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }
}
