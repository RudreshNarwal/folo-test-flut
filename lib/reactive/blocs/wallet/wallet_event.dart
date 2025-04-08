part of 'wallet_bloc.dart';

abstract class WalletEvent {}

class CreateWalletEvent extends WalletEvent {}

class RetrieveWalletEvent extends WalletEvent {}

class AddMoneyEvent extends WalletEvent {
  final Map<String, dynamic> data;

  AddMoneyEvent({required this.data});

  List<Object> get props => [data];
}

class GetTopUpStatusEvent extends WalletEvent {
  final int paymentId;
  final int walletId;

  GetTopUpStatusEvent({required this.paymentId, required this.walletId});

  List<Object> get props => [paymentId, walletId];
}

class RetrieveTopUpHistoryEvent extends WalletEvent {}

class GetWalletDetailsEvent extends WalletEvent {
  final int walletId;

  GetWalletDetailsEvent({required this.walletId});

  List<Object> get props => [walletId];
}
