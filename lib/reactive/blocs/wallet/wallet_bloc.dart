import 'dart:async';
import 'package:bloc/bloc.dart';
import '../../../services/wallet_service.dart';

part 'wallet_event.dart';
part 'wallet_state.dart';

class WalletBloc extends Bloc<WalletEvent, WalletState> {
  WalletBloc() : super(UninitializedState()) {
    on<CreateWalletEvent>(_onCreateWalletEvent);
  }

  final _walletService = WalletService();

  Future<void> _onCreateWalletEvent(CreateWalletEvent event, Emitter<WalletState> emit) async {
    emit(CreatingWalletState());
    try {
      await _walletService.createWallet();
      emit(WalletCreatedState());
    } on Exception catch (e) {
      emit(CreatingWalletErrorState(message: e.toString()));
    }
  }
} 