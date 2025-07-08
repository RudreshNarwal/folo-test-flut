part of 'auth_bloc.dart';

abstract class AuthEvent {}

class SendOtpEvent extends AuthEvent {
  SendOtpEvent({required this.mobile, required this.countryCode});

  final String mobile;
  final String countryCode;

  List<Object> get props => [mobile, countryCode];
}

class VerifyOtpEvent extends AuthEvent {
  VerifyOtpEvent({required this.otp});

  final String otp;

  List<Object> get props => [otp];
}