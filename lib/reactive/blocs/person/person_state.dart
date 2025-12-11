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

class CheckingContactWalletState extends PersonState {}

class ContactWalletCheckedState extends PersonState {
  final ContactWalletResponse response;

  ContactWalletCheckedState({required this.response});
}

class CheckingContactWalletErrorState extends PersonState {
  final String error;

  CheckingContactWalletErrorState({required this.error});
}

class FetchingPersonHistoryState extends PersonState {}

class PersonHistoryFetchedState extends PersonState {
  final PersonHistoryResponse historyResponse;
  final bool hasMore;
  final int currentPage;

  PersonHistoryFetchedState({
    required this.historyResponse,
    this.hasMore = false,
    this.currentPage = 1,
  });
}

class LoadingMorePersonHistoryState extends PersonState {
  final PersonHistoryResponse existingHistory;

  LoadingMorePersonHistoryState({required this.existingHistory});
}

class FetchingPersonHistoryErrorState extends PersonState {
  final String error;

  FetchingPersonHistoryErrorState({required this.error});
}
