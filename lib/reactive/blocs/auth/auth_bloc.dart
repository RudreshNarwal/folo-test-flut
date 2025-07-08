import 'dart:async';

import 'package:bloc/bloc.dart';

import '../../../services/auth_service.dart';

part 'auth_event.dart';

part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc() : super(UninitializedState()) {
    on<SendOtpEvent>(_onSendOtpEvent);
    on<VerifyOtpEvent>(_onVerifyOtpEvent);
  }

  final _authService = AuthService();

  AuthState get initialState => UninitializedState();

  Future<void> _onSendOtpEvent(SendOtpEvent event, Emitter<AuthState> emit) async {
    emit(SendingOtpState());
    try {
      final res = await _authService.sendOtp(mobile: event.mobile, countryCode: event.countryCode);
      emit(OtpSentState(isRegistered: res));
    } on Exception catch (e) {
      emit(SendingOtpErrorState(message: e.toString()));
    }
  }

  Future<void> _onVerifyOtpEvent(VerifyOtpEvent event, Emitter<AuthState> emit) async {
    emit(VerifyingOtpState());
    try {
      await _authService.verifyOtp(otp: event.otp);
      emit(OtpVerifiedState());
    } on Exception catch (e) {
      emit(VerifyingOtpErrorState(message: e.toString()));
    }
  }

}