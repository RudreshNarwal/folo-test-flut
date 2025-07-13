import 'dart:async';

import 'package:bloc/bloc.dart';

import '../../../services/user_service.dart';
import '../../../services/bridge_service.dart';

part 'user_event.dart';

part 'user_state.dart';

class UserBloc extends Bloc<UserEvent, UserState> {
  UserBloc() : super(UninitializedState()) {
    on<RetrieveUserEvent>(_onRetrieveUserEvent);
    on<RegisterUserEvent>(_onRegisterUserEvent);
    on<UpdateUserEvent>(_onUpdateUserEvent);
    on<UploadUserDocumentEvent>(_onUploadUserDocumentEvent);
    on<RegisterUserWithDtbEvent>(_onRegisterUserWithDtbEvent);
    on<AnalyzeIdEvent>(_onAnalyzeIdEvent);
    on<CreateBridgeCustomerEvent>(_onCreateBridgeCustomer);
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

  Future<void> _onUpdateUserEvent(UpdateUserEvent event, Emitter<UserState> emit) async {
    emit(UpdatingUserState());
    try {
      await _userService.update(userData: event.data);
      emit(UserUpdatedState());
    } on Exception catch (e) {
      emit(UpdatingUserErrorState(message: e.toString()));
    }
  }

  Future<void> _onUploadUserDocumentEvent(UploadUserDocumentEvent event, Emitter<UserState> emit) async {
    emit(UploadingUserDocumentState(type: event.type));
    try {
      final res = await _userService.documentUpload(userData: event.data);
      emit(UserDocumentUploadedState(url: res, type: event.type));
    } on Exception catch (e) {
      emit(UploadingUserDocumentErrorState(message: e.toString()));
    }
  }

  Future<void> _onRegisterUserWithDtbEvent(RegisterUserWithDtbEvent event, Emitter<UserState> emit) async {
    emit(RegisteringUserWithDtbState());
    try {
      await _userService.finaliseRegistrationWithDtb();
      emit(UserRegisteredWithDtbState());
    } on Exception catch (e) {
      emit(RegisteringUserWithDtbErrorState(message: e.toString()));
    }
  }

  Future<void> _onAnalyzeIdEvent(AnalyzeIdEvent event, Emitter<UserState> emit) async {
    emit(AnalyzingIdState());
    try {
      await _userService.analyzeId();
      emit(AnalyzedIdState());
    } on Exception catch (e) {
      emit(AnalyzingIdErrorState(message: e.toString()));
    }
  }

  Future<void> _onCreateBridgeCustomer(CreateBridgeCustomerEvent event, Emitter<UserState> emit) async {
    emit(CreatingBridgeCustomerState());
    try {
      await BridgeService.createInternationalCustomer();
      emit(BridgeCustomerCreatedState());
    } on Exception catch (e) {
      emit(CreatingBridgeCustomerErrorState(message: e.toString()));
    }
  }
}
