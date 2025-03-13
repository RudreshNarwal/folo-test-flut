import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:folomoney/models/plan_response.dart';
import '../../../models/transaction_response_old.dart';
import '../../../services/payment_service.dart';

part 'payment_event.dart';
part 'payment_state.dart';

class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  PaymentBloc() : super(UninitializedState()) {
    on<GetPaymentHistoryEvent>(_onGetPaymentHistoryEvent);
    on<GetPaymentPlansEvent>(_onGetPaymentPlansEvent);
    on<InitiatePaymentEvent>(_onInitiatePaymentEvent);
    on<GetPaymentStatusEvent>(_onGetPaymentStatusEvent);
  }

  final _paymentService = PaymentService();

  PaymentState get initialState => UninitializedState();

  Future<void> _onGetPaymentHistoryEvent(GetPaymentHistoryEvent event, Emitter<PaymentState> emit) async {
    emit(GettingPaymentHistoryState());
    try {
      final res = await _paymentService.getPaymentHistory();
      emit(PaymentHistoryReceivedState(transactions: res));
    } on Exception catch (e) {
      emit(GettingPaymentHistoryErrorState(message: e.toString()));
    }
  }

  Future<void> _onGetPaymentPlansEvent(GetPaymentPlansEvent event, Emitter<PaymentState> emit) async {
    emit(GettingPaymentPlansState());
    try {
      final res = await _paymentService.getPaymentPlans();
      emit(PaymentPlansReceivedState(plans: res));
    } on Exception catch (e) {
      emit(GettingPaymentPlansErrorState(message: e.toString()));
    }
  }

  Future<void> _onInitiatePaymentEvent(InitiatePaymentEvent event, Emitter<PaymentState> emit) async {
    emit(InitiatingPaymentState());
    try {
      final res = await _paymentService.initiateTransaction(paymentData: event.data);
      emit(PaymentInitiatedState(id: res));
    } on Exception catch (e) {
      emit(InitiatingPaymentErrorState(message: e.toString()));
    }
  }

  Future<void> _onGetPaymentStatusEvent(GetPaymentStatusEvent event, Emitter<PaymentState> emit) async {
    emit(GettingPaymentStatusState());
    try {
      final res = await _paymentService.getPaymentStatus(id: event.id);
      emit(PaymentStatusReceivedState(transaction: res));
    } on Exception catch (e) {
      emit(GettingPaymentStatusErrorState(message: e.toString()));
    }
  }

}