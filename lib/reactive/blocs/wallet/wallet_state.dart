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

// TopUp Status states
class GettingTopUpStatusState extends WalletState {}

class TopUpStatusReceivedState extends WalletState {
  final TopupStatusResponse statusResponse;

  TopUpStatusReceivedState({required this.statusResponse});

  List<Object> get props => [statusResponse];
}

class GettingTopUpStatusErrorState extends WalletState {
  final String message;

  GettingTopUpStatusErrorState({required this.message});

  List<Object> get props => [message];
}

// Retrieve wallet top-up history
class RetrievingTopUpHistoryState extends WalletState {}

class TopUpHistoryRetrievedState extends WalletState {
  final List<TransactionResponse> response;

  TopUpHistoryRetrievedState({required this.response});

  List<Object> get props => [response];
}

class RetrievingTopUpHistoryErrorState extends WalletState {
  final String message;

  RetrievingTopUpHistoryErrorState({required this.message});

  List<Object> get props => [message];
}

// Retrieve wallet details
class RetrievingWalletDetailsState extends WalletState {}

class WalletDetailsRetrievedState extends WalletState {
  final WalletDetailsResponse walletDetails;

  WalletDetailsRetrievedState({required this.walletDetails});

  List<Object> get props => [walletDetails];
}

class RetrievingWalletDetailsErrorState extends WalletState {
  final String message;

  RetrievingWalletDetailsErrorState({required this.message});

  List<Object> get props => [message];
}

// Withdrawal fee states
class FetchingWithdrawalFeeState extends WalletState {}

class WithdrawalFeeReceivedState extends WalletState {
  final double feeAmount;

  WithdrawalFeeReceivedState({required this.feeAmount});

  List<Object> get props => [feeAmount];
}

class FetchingWithdrawalFeeErrorState extends WalletState {
  final String message;

  FetchingWithdrawalFeeErrorState({required this.message});

  List<Object> get props => [message];
}

// MPIN update states
class UpdatingMpinState extends WalletState {}

class MpinUpdatedState extends WalletState {}

class UpdatingMpinErrorState extends WalletState {
  final String message;

  UpdatingMpinErrorState({required this.message});

  List<Object> get props => [message];
}

// Transfer history states
class FetchingTransferHistoryState extends WalletState {}

class TransferHistoryFetchedState extends WalletState {
  final List<WalletHistoryResponse> transfers;

  TransferHistoryFetchedState({required this.transfers});

  List<Object> get props => [transfers];
}

class FetchingTransferHistoryErrorState extends WalletState {
  final String message;

  FetchingTransferHistoryErrorState({required this.message});

  List<Object> get props => [message];
}

