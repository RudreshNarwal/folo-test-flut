import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:folomoney/models/transaction_response.dart';
import 'package:folomoney/models/paginated_wallet_history_response.dart';
import 'package:folomoney/models/transaction_status_response.dart';
import 'package:folomoney/models/transfer_response.dart';
import '../../../models/top_up_response.dart';
import '../../../models/topup_status_response.dart';
import '../../../models/wallet_details_response.dart';
import '../../../models/wallet_history_response.dart';
import '../../../services/wallet_service.dart';
import '../../../models/wallet_response.dart';

part 'wallet_event.dart';

part 'wallet_state.dart';

class WalletBloc extends Bloc<WalletEvent, WalletState> {
  WalletBloc() : super(UninitializedState()) {
    on<CreateWalletEvent>(_onCreateWalletEvent);
    on<RetrieveWalletEvent>(_onRetrieveWalletEvent);
    on<AddMoneyEvent>(_onAddMoneyEvent);
    on<GetTopUpStatusEvent>(_onGetTopUpStatusEvent);
    on<RetrieveTopUpHistoryEvent>(_onRetrieveTopUpHistoryEvent);
    on<GetWalletDetailsEvent>(_onGetWalletDetailsEvent);
    on<GetWithdrawalFeeEvent>(_onGetWithdrawalFeeEvent);
    on<UpdateMpinEvent>(_onUpdateMpinEvent);
    on<GetTransferHistoryEvent>(_onGetTransferHistoryEvent);
    on<GetWalletHistoryEvent>(_onGetWalletHistoryEvent);
    on<MakeTransferEvent>(_onMakeTransferEvent);
    on<GetTransactionStatusEvent>(_onGetTransactionStatusEvent);
  }

  final _walletService = WalletService();
  Timer? _statusPollingTimer;

  Future<void> _onCreateWalletEvent(CreateWalletEvent event, Emitter<WalletState> emit) async {
    emit(CreatingWalletState());
    try {
      await _walletService.createWallet();
      emit(WalletCreatedState());
    } on Exception catch (e) {
      emit(CreatingWalletErrorState(message: e.toString()));
    }
  }

  Future<void> _onRetrieveWalletEvent(RetrieveWalletEvent event, Emitter<WalletState> emit) async {
    emit(RetrievingWalletState());
    try {
      final wallet = await _walletService.getWallet();
      emit(WalletRetrievedState(wallet: wallet));
    } on Exception catch (e) {
      emit(RetrievingWalletErrorState(message: e.toString()));
    }
  }

  Future<void> _onAddMoneyEvent(AddMoneyEvent event, Emitter<WalletState> emit) async {
    emit(AddingMoneyState());
    try {
      final topUpResponse = await _walletService.addMoney(event.data);
      emit(MoneyAddedState(topUpResponse: topUpResponse));
    } on Exception catch (e) {
      emit(AddingMoneyErrorState(message: e.toString()));
    }
  }

  Future<void> _onGetTopUpStatusEvent(GetTopUpStatusEvent event, Emitter<WalletState> emit) async {
    emit(GettingTopUpStatusState());
    try {
      final response = await _walletService.getTopUpStatus(walletId: event.walletId, paymentId: event.paymentId);
      emit(TopUpStatusReceivedState(statusResponse: response));
    } on Exception catch (e) {
      emit(GettingTopUpStatusErrorState(message: e.toString()));
    }
  }

    Future<void> _onRetrieveTopUpHistoryEvent(RetrieveTopUpHistoryEvent event, Emitter<WalletState> emit) async {
    emit(RetrievingTopUpHistoryState());
    try {
      final response = await _walletService.getTopUpHistory();
      emit(TopUpHistoryRetrievedState(response: response));
    } on Exception catch (e) {
      emit(RetrievingTopUpHistoryErrorState(message: e.toString()));
    }
  }

  Future<void> _onGetWalletDetailsEvent(GetWalletDetailsEvent event, Emitter<WalletState> emit) async {
    emit(RetrievingWalletDetailsState());
    try {
      final walletDetails = await _walletService.getWalletDetails(event.walletId);
      emit(WalletDetailsRetrievedState(walletDetails: walletDetails));
    } on Exception catch (e) {
      emit(RetrievingWalletDetailsErrorState(message: e.toString()));
    }
  }

  // Add this method to WalletBloc
  Future<void> _onGetWithdrawalFeeEvent(
      GetWithdrawalFeeEvent event, Emitter<WalletState> emit) async {
    emit(FetchingWithdrawalFeeState());
    try {
      final feeAmount = await _walletService.getWithdrawalFee(
        amount: event.amount,
        withdrawalType: event.withdrawalType,
      );
      emit(WithdrawalFeeReceivedState(feeAmount: feeAmount));
    } on Exception catch (e) {
      emit(FetchingWithdrawalFeeErrorState(message: e.toString()));
    }
  }

// Add this method to WalletBloc
  Future<void> _onUpdateMpinEvent(
      UpdateMpinEvent event, Emitter<WalletState> emit) async {
    emit(UpdatingMpinState());
    try {
      await _walletService.updateMpin(
        newMpin: event.newMpin,
        confirmMpin: event.confirmMpin,
      );
      emit(MpinUpdatedState());
    } on Exception catch (e) {
      emit(UpdatingMpinErrorState(message: e.toString()));
    }
  }

  Future<void> _onGetTransferHistoryEvent(
    GetTransferHistoryEvent event, Emitter<WalletState> emit) async {
    emit(FetchingTransferHistoryState());
    try {
      final transfers = await _walletService.getTransferHistory(
        page: event.page,
        pageSize: event.pageSize,
      );
      emit(TransferHistoryFetchedState(transfers: transfers));
    } on Exception catch (e) {
      emit(FetchingTransferHistoryErrorState(message: e.toString()));
    }
  }

  Future<void> _onMakeTransferEvent(MakeTransferEvent event, Emitter<WalletState> emit) async {
    emit(TransferInProgressState());
    try {
      late TransferResponse response;
      if (event.transferType == 'bank') {
        response = await _walletService.walletToBankTransfer(
          beneficiaryId: event.beneficiaryId!,
          amount: event.amount,
          transferType: 'PESALINK',
          description: event.description,
          reference: event.reference!,
          mpin: event.mpin,
        );
      } else if (event.transferType == 'wallet') {
        response = await _walletService.walletToWalletTransfer(
          toWalletId: event.toWalletId!,
          amount: event.amount,
          description: event.description,
          mpin: event.mpin,
        );
      } else if (event.transferType == 'mpesa') {
        response = await _walletService.walletToMpesaTransfer(
          amount: event.amount,
          phoneNumber: event.phoneNumber!,
          mpin: event.mpin,
          contactName: event.contactName!,
          description: event.description,
        );
      }
      emit(TransferSuccessfulState(transferResponse: response));
    } on Exception catch (e) {
      emit(TransferFailedState(message: e.toString()));
    }
  }

  Future<void> _onGetTransactionStatusEvent(
      GetTransactionStatusEvent event, Emitter<WalletState> emit) async {
    emit(GettingTransactionStatusState());
    try {
      final response = await _walletService.getTransactionStatus(transactionId: event.transactionId);
      emit(TransactionStatusReceivedState(statusResponse: response));
    } on Exception catch (e) {
      emit(GettingTransactionStatusErrorState(message: e.toString()));
    }
  }

  Future<void> _onGetWalletHistoryEvent(
    GetWalletHistoryEvent event, Emitter<WalletState> emit) async {
    
    // If loading more, emit loading more state with existing transactions
    if (event.loadMore && state is WalletHistoryFetchedState) {
      final currentState = state as WalletHistoryFetchedState;
      emit(LoadingMoreWalletHistoryState(existingTransactions: currentState.transactions));
    } else {
      emit(FetchingWalletHistoryState());
    }
    
    try {
      final response = await _walletService.getWalletHistory(
        page: event.page,
        pageSize: event.pageSize,
      );
      
      // Calculate if there are more pages
      final hasMore = response.next != null;
      
      // If loading more, append to existing transactions
      List<WalletHistoryResponse> allTransactions;
      if (event.loadMore && state is LoadingMoreWalletHistoryState) {
        final loadingState = state as LoadingMoreWalletHistoryState;
        allTransactions = [...loadingState.existingTransactions, ...response.results];
      } else {
        allTransactions = response.results;
      }
      
      emit(WalletHistoryFetchedState(
        transactions: allTransactions,
        totalCount: response.count,
        hasMore: hasMore,
        currentPage: event.page,
      ));
    } on Exception catch (e) {
      emit(FetchingWalletHistoryErrorState(message: e.toString()));
    }
  }
}
