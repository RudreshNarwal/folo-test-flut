part of 'wallet_bloc.dart';

abstract class WalletState {}

class UninitializedState extends WalletState {}

class CreatingWalletState extends WalletState {}

class WalletCreatedState extends WalletState {}

class CreatingWalletErrorState extends WalletState {
  final String message;

  CreatingWalletErrorState({required this.message});

  List<Object> get props => [message];
}

// Retrieve wallet states
class RetrievingWalletState extends WalletState {}

class WalletRetrievedState extends WalletState {
  final WalletResponse wallet;

  WalletRetrievedState({required this.wallet});

  List<Object> get props => [wallet];
}

class RetrievingWalletErrorState extends WalletState {
  final String message;

  RetrievingWalletErrorState({required this.message});

  List<Object> get props => [message];
}

// Add money states
class AddingMoneyState extends WalletState {}

class MoneyAddedState extends WalletState {
  final TopUpResponse topUpResponse;

  MoneyAddedState({required this.topUpResponse});

  List<Object> get props => [topUpResponse];
}


class AddingMoneyErrorState extends WalletState {
  final String message;

  AddingMoneyErrorState({required this.message});

  List<Object> get props => [message];
}


