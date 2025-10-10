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

class GetWithdrawalFeeEvent extends WalletEvent {
  final double amount;
  final String withdrawalType;

  GetWithdrawalFeeEvent({
    required this.amount,
    this.withdrawalType = 'KE_DTB_MPESA',
  });

  List<Object> get props => [amount, withdrawalType];
}


class UpdateMpinEvent extends WalletEvent {
  final String newMpin;
  final String confirmMpin;

  UpdateMpinEvent({
    required this.newMpin,
    required this.confirmMpin
  });

  List<Object> get props => [newMpin, confirmMpin];
}


class GetTransferHistoryEvent extends WalletEvent {
  final int page;
  final int pageSize;

  GetTransferHistoryEvent({
    this.page = 1,
    this.pageSize = 40,
  });

  List<Object> get props => [page, pageSize];
}

class GetWalletHistoryEvent extends WalletEvent {
  final int page;
  final int pageSize;
  final bool loadMore;

  GetWalletHistoryEvent({
    this.page = 1,
    this.pageSize = 20,
    this.loadMore = false,
  });

  List<Object> get props => [page, pageSize, loadMore];
}

class MakeTransferEvent extends WalletEvent {
  final String transferType; // 'wallet', 'mpesa', 'bank'
  final double amount;
  final String description;

  // Wallet-to-wallet
  final int? toWalletId;

  // Wallet-to-Mpesa
  final String? phoneNumber;
  final String? contactName;

  // Wallet-to-Bank
  final int? beneficiaryId;
  final String? reference;

  MakeTransferEvent({
    required this.transferType,
    required this.amount,
    required this.description,
    this.toWalletId,
    this.phoneNumber,
    this.contactName,
    this.beneficiaryId,
    this.reference,
  });
}

class VerifyScaAndRetryTransferEvent extends WalletEvent {
  final String intentId;
  final String otp;

  VerifyScaAndRetryTransferEvent({
    required this.intentId,
    required this.otp,
  });
}

class GetTransactionStatusEvent extends WalletEvent {
  final String transactionId;
  GetTransactionStatusEvent({required this.transactionId});
}
