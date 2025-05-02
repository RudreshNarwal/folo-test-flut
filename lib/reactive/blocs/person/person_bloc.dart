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
    FetchRecentPersonsEvent event, 
    Emitter<PersonState> emit
  ) async {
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
    emit(FetchingPersonHistoryState());
    try {
      final cleanedPhoneNumber = event.phoneNumber
          .replaceAll('+', '')
          .replaceAll(' ', '')
          .replaceAll(RegExp(r'[^0-9]'), '');
          
      final historyResponse = await _personService.fetchPersonHistory(phoneNumber: cleanedPhoneNumber);
      emit(PersonHistoryFetchedState(historyResponse: historyResponse));
    } catch (e) {
      emit(FetchingPersonHistoryErrorState(error: e.toString()));
    }
  }
} 