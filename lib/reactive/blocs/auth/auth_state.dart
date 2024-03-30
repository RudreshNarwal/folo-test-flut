part of 'auth_bloc.dart';

abstract class AuthState {
  const AuthState();
}

class UninitializedState extends AuthState {}

class SendingOtpState extends AuthState {}

class OtpSentState extends AuthState {
  const OtpSentState({required this.isRegistered});

  final bool isRegistered;

  List<Object> get props => [isRegistered];
}

class SendingOtpErrorState extends AuthState {
  const SendingOtpErrorState({required this.message});

  final String message;

  List<Object> get props => [message];
}

class VerifyingOtpState extends AuthState {}

class OtpVerifiedState extends AuthState {}

class VerifyingOtpErrorState extends AuthState {
  const VerifyingOtpErrorState({required this.message});

  final String message;

  List<Object> get props => [message];
}
