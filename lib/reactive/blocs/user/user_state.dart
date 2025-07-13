part of 'user_bloc.dart';

abstract class UserState {
  const UserState();
}

class UninitializedState extends UserState {}

class RetrievingUserState extends UserState {}

class UserRetrievedState extends UserState {}

class RetrievingUserErrorState extends UserState {
  const RetrievingUserErrorState({required this.message});

  final String message;

  List<Object> get props => [message];
}

class RegisteringUserState extends UserState {}

class UserRegisteredState extends UserState {}

class RegisteringUserErrorState extends UserState {
  const RegisteringUserErrorState({required this.message});

  final String message;

  List<Object> get props => [message];
}

class UpdatingUserState extends UserState {}

class UserUpdatedState extends UserState {}

class UpdatingUserErrorState extends UserState {
  const UpdatingUserErrorState({required this.message});

  final String message;

  List<Object> get props => [message];
}

class UploadingUserDocumentState extends UserState {
  const UploadingUserDocumentState({required this.type});

  final String type;

  List<Object> get props => [type];
}

class UserDocumentUploadedState extends UserState {
  const UserDocumentUploadedState({required this.url, required this.type});

  final String url;
  final String type;

  List<Object> get props => [url, type];
}

class UploadingUserDocumentErrorState extends UserState {
  const UploadingUserDocumentErrorState({required this.message});

  final String message;

  List<Object> get props => [message];
}

class RegisteringUserWithDtbState extends UserState {}

class UserRegisteredWithDtbState extends UserState {}

class RegisteringUserWithDtbErrorState extends UserState {
  const RegisteringUserWithDtbErrorState({required this.message});

  final String message;

  List<Object> get props => [message];
}

class AnalyzingIdState extends UserState {}

class AnalyzedIdState extends UserState {}

class AnalyzingIdErrorState extends UserState {
  const AnalyzingIdErrorState({required this.message});

  final String message;

  List<Object> get props => [message];
}

class CreatingBridgeCustomerState extends UserState {}

class BridgeCustomerCreatedState extends UserState {}

class CreatingBridgeCustomerErrorState extends UserState {
  const CreatingBridgeCustomerErrorState({required this.message});

  final String message;

  List<Object> get props => [message];
}
