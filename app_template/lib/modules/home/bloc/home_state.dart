part of 'home_bloc.dart';

@immutable
abstract class HomeState {}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

class HomeLoaded extends HomeState {
  final List<MoodRecord> records;
  HomeLoaded(this.records);
}

class HomeError extends HomeState {
  final String message;
  HomeError(this.message);
}
