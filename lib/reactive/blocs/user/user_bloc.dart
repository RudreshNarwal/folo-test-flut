import 'dart:async';

import 'package:bloc/bloc.dart';

import '../../../services/user_service.dart';

part 'user_event.dart';

part 'user_state.dart';

class UserBloc extends Bloc<UserEvent, UserState> {
  UserBloc() : super(UninitializedState()) {
    on<RetrieveUserEvent>(_onRetrieveUserEvent);
    on<RegisterUserEvent>(_onRegisterUserEvent);
  }

  final _userService = UserService();

  UserState get initialState => UninitializedState();

  Future<void> _onRetrieveUserEvent(RetrieveUserEvent event, Emitter<UserState> emit) async {
    emit(RetrievingUserState());
    try {
      await _userService.me();
      emit(UserRetrievedState());
    } on Exception catch (e) {
      emit(RetrievingUserErrorState(message: e.toString()));
    }
  }

  Future<void> _onRegisterUserEvent(RegisterUserEvent event, Emitter<UserState> emit) async {
    emit(RegisteringUserState());
    try {
      await _userService.register(userData: event.data);
      emit(UserRegisteredState());
    } on Exception catch (e) {
      emit(RegisteringUserErrorState(message: e.toString()));
    }
  }


}