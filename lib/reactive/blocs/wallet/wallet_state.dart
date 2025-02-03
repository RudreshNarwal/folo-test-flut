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