part of 'payment_bloc.dart';

abstract class PaymentEvent {}

class GetPaymentHistoryEvent extends PaymentEvent {}

class GetPaymentPlansEvent extends PaymentEvent {}

class InitiatePaymentEvent extends PaymentEvent {
  InitiatePaymentEvent({required this.data});

  final Map<String, dynamic> data;

  List<Object> get props => [data];
}
