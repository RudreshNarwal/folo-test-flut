import 'package:bloc/bloc.dart';
import '../../../models/contact_wallet_response.dart';
import '../../../models/person_history_response.dart';
import '../../../models/recent_person_response.dart';
import '../../../services/person_service.dart';

part 'person_event.dart';
part 'person_state.dart';

class PersonBloc extends Bloc<PersonEvent, PersonState> {
  PersonBloc() : super(PersonInitialState()) {
    on<FetchRecentPersonsEvent>(_onFetchRecentPersonsEvent);
    on<CheckContactWalletEvent>(_onCheckContactWallet);
    on<FetchPersonHistoryEvent>(_onFetchPersonHistory);
  }

  final _personService = PersonService();

  Future<void> _onFetchRecentPersonsEvent(
      FetchRecentPersonsEvent event, Emitter<PersonState> emit) async {
    emit(FetchingRecentPersonsState());
    try {
      final persons = await _personService.getRecentPersons();
      emit(RecentPersonsFetchedState(persons: persons));
    } on Exception catch (e) {
      emit(FetchingRecentPersonsErrorState(message: e.toString()));
    }
  }

  Future<void> _onCheckContactWallet(
    CheckContactWalletEvent event,
    Emitter<PersonState> emit,
  ) async {
    emit(CheckingContactWalletState());
    try {
      final response = await _personService.checkContactWallet(
        phoneNumber: event.phoneNumber,
        name: event.name,
      );
      emit(ContactWalletCheckedState(response: response));
    } catch (e) {
      emit(CheckingContactWalletErrorState(error: e.toString()));
    }
  }

  Future<void> _onFetchPersonHistory(
    FetchPersonHistoryEvent event,
    Emitter<PersonState> emit,
  ) async {
    // If loading more, emit loading more state with existing transactions
    if (event.loadMore && state is PersonHistoryFetchedState) {
      final currentState = state as PersonHistoryFetchedState;
      emit(LoadingMorePersonHistoryState(
        existingHistory: currentState.historyResponse,
      ));
    } else {
      emit(FetchingPersonHistoryState());
    }

    try {
      final historyResponse = await _personService.fetchPersonHistory(
        contactId: event.contactId,
        page: event.page,
        pageSize: event.pageSize,
      );

      // Determine if there are more pages
      // Logic: if count > results.length or if next URL is present
      // But simpler logic for infinite scroll often relies on returned list size == pageSize
      // API documentation says 'next' is null if no more pages.
      final hasMore = historyResponse.next != null;

      // If loading more, append to existing transactions
      PersonHistoryResponse finalResponse;
      if (event.loadMore && state is LoadingMorePersonHistoryState) {
        final loadingState = state as LoadingMorePersonHistoryState;

        // Create a new response with merged results
        final mergedResults = [
          ...loadingState.existingHistory.results,
          ...historyResponse.results
        ];

        finalResponse = PersonHistoryResponse(
          count: historyResponse.count, // Use latest count
          next: historyResponse.next,
          previous: historyResponse.previous,
          results: mergedResults,
        );
      } else {
        finalResponse = historyResponse;
      }

      emit(PersonHistoryFetchedState(
        historyResponse: finalResponse,
        hasMore: hasMore,
        currentPage: event.page,
      ));
    } catch (e) {
      emit(FetchingPersonHistoryErrorState(error: e.toString()));
    }
  }
}
