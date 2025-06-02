part of 'bank_bloc.dart';

@immutable
abstract class BankEvent {}

class FetchBeneficiariesEvent extends BankEvent {}

class AddBeneficiaryEvent extends BankEvent {
  final String accountHolderName;
  final String accountNumber;
  final String bankCode;
  final String branchCode;
  final String bankName;
  final String branchName;
  final String nickname;

  AddBeneficiaryEvent({
    required this.accountHolderName,
    required this.accountNumber,
    required this.bankCode,
    required this.branchCode,
    required this.bankName,
    required this.branchName,
    required this.nickname,
  });
}

class RemoveBeneficiaryEvent extends BankEvent {
  final int beneficiaryId;

  RemoveBeneficiaryEvent(this.beneficiaryId);
}

class UpdateBeneficiaryEvent extends BankEvent {
  final int beneficiaryId;
  final String accountHolderName;
  final String accountNumber;
  final String bankCode;
  final String branchCode;
  final String bankName;
  final String branchName;
  final String nickname;

  UpdateBeneficiaryEvent({
    required this.beneficiaryId,
    required this.accountHolderName,
    required this.accountNumber,
    required this.bankCode,
    required this.branchCode,
    required this.bankName,
    required this.branchName,
    required this.nickname,
  });
} 