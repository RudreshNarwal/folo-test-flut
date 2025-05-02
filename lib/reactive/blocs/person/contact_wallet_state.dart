part of 'contact_wallet_bloc.dart';

abstract class ContactWalletState {}

class CheckingContactWalletInitialState extends ContactWalletState {}

class CheckingContactWalletLoadingState extends ContactWalletState {}

class ContactWalletCheckedState extends ContactWalletState {
  final ContactWalletResponse response;

  ContactWalletCheckedState({required this.response});
}

class CheckingContactWalletErrorState extends ContactWalletState {
  final String error;

  CheckingContactWalletErrorState({required this.error});
} 