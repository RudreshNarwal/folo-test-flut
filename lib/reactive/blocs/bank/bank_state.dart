part of 'bank_bloc.dart';

@immutable
abstract class BankState {}

class BankInitial extends BankState {}

// Fetching beneficiaries states
class FetchingBeneficiariesState extends BankState {}

class BeneficiariesFetchedState extends BankState {
  final List<BeneficiaryResponse> beneficiaries;

  BeneficiariesFetchedState(this.beneficiaries);
}

class FetchingBeneficiariesErrorState extends BankState {
  final String message;

  FetchingBeneficiariesErrorState(this.message);
}

// Adding beneficiary states
class AddingBeneficiaryState extends BankState {}

class BeneficiaryAddedState extends BankState {
  final BeneficiaryResponse beneficiary;

  BeneficiaryAddedState(this.beneficiary);
}

class AddingBeneficiaryErrorState extends BankState {
  final String message;

  AddingBeneficiaryErrorState(this.message);
}

// Removing beneficiary states
class RemovingBeneficiaryState extends BankState {}

class BeneficiaryRemovedState extends BankState {}

class RemovingBeneficiaryErrorState extends BankState {
  final String message;

  RemovingBeneficiaryErrorState(this.message);
}

// Updating beneficiary states
class UpdatingBeneficiaryState extends BankState {}

class BeneficiaryUpdatedState extends BankState {
  final BeneficiaryResponse beneficiary;

  BeneficiaryUpdatedState(this.beneficiary);
}

class UpdatingBeneficiaryErrorState extends BankState {
  final String message;

  UpdatingBeneficiaryErrorState(this.message);
} 