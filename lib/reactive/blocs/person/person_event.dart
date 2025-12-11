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
  final int contactId;
  final int page;
  final int pageSize;
  final bool loadMore;

  FetchPersonHistoryEvent({
    required this.contactId,
    this.page = 1,
    this.pageSize = 10,
    this.loadMore = false,
  });

  // Adding props for equality check if using Equatable (PersonEvent is likely extending Equatable implicitly or explicitly in other blocs, good practice)
}
