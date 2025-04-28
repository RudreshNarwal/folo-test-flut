part of 'person_bloc.dart';

abstract class PersonState {}

class PersonInitialState extends PersonState {}

class FetchingRecentPersonsState extends PersonState {}

class RecentPersonsFetchedState extends PersonState {
  final List<RecentPersonResponse> persons;

  RecentPersonsFetchedState({required this.persons});

  List<Object> get props => [persons];
}

class FetchingRecentPersonsErrorState extends PersonState {
  final String message;

  FetchingRecentPersonsErrorState({required this.message});

  List<Object> get props => [message];
} 