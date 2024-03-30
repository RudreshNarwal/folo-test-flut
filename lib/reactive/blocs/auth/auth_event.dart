part of 'auth_bloc.dart';

abstract class AuthEvent {}

class SendOtpEvent extends AuthEvent {
  SendOtpEvent({required this.mobile});

  final String mobile;

  List<Object> get props => [mobile];
}

class VerifyOtpEvent extends AuthEvent {
  VerifyOtpEvent({required this.otp});

  final String otp;

  List<Object> get props => [otp];
}