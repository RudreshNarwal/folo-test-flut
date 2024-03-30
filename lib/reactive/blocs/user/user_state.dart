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
