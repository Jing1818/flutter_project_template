part of 'home_bloc.dart';

@immutable
abstract class HomeEvent {}

class HomeLoadRecords extends HomeEvent {}

class HomeDeleteRecord extends HomeEvent {
  final String recordId;
  HomeDeleteRecord(this.recordId);
}
