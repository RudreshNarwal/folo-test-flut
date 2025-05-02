import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:folomoney/models/contact_wallet_response.dart';
import 'package:folomoney/services/person_service.dart';

part 'contact_wallet_event.dart';
part 'contact_wallet_state.dart';

class ContactWalletBloc extends Bloc<ContactWalletEvent, ContactWalletState> {
  final PersonService _personService;

  ContactWalletBloc({required PersonService personService})
      : _personService = personService,
        super(CheckingContactWalletInitialState()) {
    on<CheckContactWalletEvent>(_onCheckContactWallet);
  }

  Future<void> _onCheckContactWallet(
    CheckContactWalletEvent event,
    Emitter<ContactWalletState> emit,
  ) async {
    emit(CheckingContactWalletLoadingState());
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