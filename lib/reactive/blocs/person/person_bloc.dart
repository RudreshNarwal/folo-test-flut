import 'package:bloc/bloc.dart';
import '../../../models/contact_wallet_response.dart';
import '../../../models/recent_person_response.dart';
import '../../../services/person_service.dart';

part 'person_event.dart';
part 'person_state.dart';

class PersonBloc extends Bloc<PersonEvent, PersonState> {
  PersonBloc() : super(PersonInitialState()) {
    on<FetchRecentPersonsEvent>(_onFetchRecentPersonsEvent);
    on<CheckContactWalletEvent>(_onCheckContactWallet);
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
} 