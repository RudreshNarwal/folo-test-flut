part of 'user_bloc.dart';

abstract class UserEvent {}

class RetrieveUserEvent extends UserEvent {}

class RegisterUserEvent extends UserEvent {
  RegisterUserEvent({required this.data});

  final Map<String, dynamic> data;

  List<Object> get props => [data];
}

class UpdateUserEvent extends UserEvent {
  UpdateUserEvent({required this.data});

  final Map<String, dynamic> data;

  List<Object> get props => [data];
}

class UploadUserDocumentEvent extends UserEvent {
  UploadUserDocumentEvent({required this.data, required this.type});

  final String type;
  final Map<String, dynamic> data;

  List<Object> get props => [data];
}

class RegisterUserWithDtbEvent extends UserEvent {}

class AnalyzeIdEvent extends UserEvent {}

class CreateBridgeCustomerEvent extends UserEvent {}
