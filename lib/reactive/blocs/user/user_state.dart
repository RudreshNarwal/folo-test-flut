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

class UploadingUserDocumentState extends UserState {}

class UserDocumentUploadedState extends UserState {}

class UploadingUserDocumentErrorState extends UserState {
  const UploadingUserDocumentErrorState({required this.message});

  final String message;

  List<Object> get props => [message];
}
