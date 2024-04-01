import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:folomoney/models/cr_response.dart';
import 'package:folomoney/services/tu_service.dart';
import '../../../services/user_service.dart';

part 'tu_event.dart';
part 'tu_state.dart';

class TuBloc extends Bloc<TuEvent, TuState> {
  TuBloc() : super(UninitializedState()) {
    on<GetCreditScoreEvent>(_onGetCreditScoreEvent);
  }

  final _tuService = TuService();

  TuState get initialState => UninitializedState();

  Future<void> _onGetCreditScoreEvent(GetCreditScoreEvent event, Emitter<TuState> emit) async {
    emit(GettingCreditScoreState());
    try {
      final res = await _tuService.getCreditScore();
      emit(CreditScoreRetrievedState(crResponse: res));
    } on Exception catch (e) {
      emit(GettingCreditScoreErrorState(message: e.toString()));
    }
  }
}