part of 'wallet_bloc.dart';

abstract class WalletEvent {}

class CreateWalletEvent extends WalletEvent {}

class RetrieveWalletEvent extends WalletEvent {}

class AddMoneyEvent extends WalletEvent {
  final Map<String, dynamic> data;

  AddMoneyEvent({required this.data});

  List<Object> get props => [data];
}
