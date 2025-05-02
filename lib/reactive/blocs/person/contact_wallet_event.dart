part of 'contact_wallet_bloc.dart';

abstract class ContactWalletEvent {}

class CheckContactWalletEvent extends ContactWalletEvent {
  final String phoneNumber;
  final String name;

  CheckContactWalletEvent({
    required this.phoneNumber,
    required this.name,
  });
} 