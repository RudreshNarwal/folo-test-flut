part of 'payment_bloc.dart';

abstract class PaymentState {
  const PaymentState();
}

class UninitializedState extends PaymentState {}

class GettingPaymentHistoryState extends PaymentState {}

class PaymentHistoryReceivedState extends PaymentState {
  const PaymentHistoryReceivedState({required this.transactions});

  final List<TransactionResponseOld> transactions;

  List<Object> get props => [transactions];
}

class GettingPaymentHistoryErrorState extends PaymentState {
  const GettingPaymentHistoryErrorState({required this.message});

  final String message;

  List<Object> get props => [message];
}

class GettingPaymentPlansState extends PaymentState {}

class PaymentPlansReceivedState extends PaymentState {
  const PaymentPlansReceivedState({required this.plans});

  final List<PlanResponse> plans;

  List<Object> get props => [plans];
}

class GettingPaymentPlansErrorState extends PaymentState {
  const GettingPaymentPlansErrorState({required this.message});

  final String message;

  List<Object> get props => [message];
}

class InitiatingPaymentState extends PaymentState {}

class PaymentInitiatedState extends PaymentState {
  const PaymentInitiatedState({required this.id});

  final int id;

  List<Object> get props => [id];
}

class InitiatingPaymentErrorState extends PaymentState {
  const InitiatingPaymentErrorState({required this.message});

  final String message;

  List<Object> get props => [message];
}

class GettingPaymentStatusState extends PaymentState {}

class PaymentStatusReceivedState extends PaymentState {
  const PaymentStatusReceivedState({required this.transaction});

  final TransactionResponseOld transaction;

  List<Object> get props => [transaction];
}

class GettingPaymentStatusErrorState extends PaymentState {
  const GettingPaymentStatusErrorState({required this.message});

  final String message;

  List<Object> get props => [message];
}
