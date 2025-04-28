import 'package:bloc/bloc.dart';
import '../../../models/recent_person_response.dart';
import '../../../services/person_service.dart';

part 'person_event.dart';
part 'person_state.dart';

class PersonBloc extends Bloc<PersonEvent, PersonState> {
  PersonBloc() : super(PersonInitialState()) {
    on<FetchRecentPersonsEvent>(_onFetchRecentPersonsEvent);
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
} 