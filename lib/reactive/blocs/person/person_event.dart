part of 'person_bloc.dart';

abstract class PersonEvent {}

class FetchRecentPersonsEvent extends PersonEvent {}

class CheckContactWalletEvent extends PersonEvent {
  final String phoneNumber;
  final String name;

  CheckContactWalletEvent({
    required this.phoneNumber,
    required this.name,
  });
}

class FetchPersonHistoryEvent extends PersonEvent {
  final String phoneNumber;

  FetchPersonHistoryEvent({required this.phoneNumber});
} 