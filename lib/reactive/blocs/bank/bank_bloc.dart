import 'package:bloc/bloc.dart';
import 'package:folomoney/models/beneficiary_response.dart';
import 'package:folomoney/services/bank_service.dart';
import 'package:meta/meta.dart';

part 'bank_event.dart';
part 'bank_state.dart';

class BankBloc extends Bloc<BankEvent, BankState> {
  final _service = BankService();

  BankBloc() : super(BankInitial()) {
    on<FetchBeneficiariesEvent>(_fetchBeneficiaries);
    on<AddBeneficiaryEvent>(_addBeneficiary);
    on<RemoveBeneficiaryEvent>(_removeBeneficiary);
    on<UpdateBeneficiaryEvent>(_updateBeneficiary);
  }

  void _fetchBeneficiaries(
    FetchBeneficiariesEvent event,
    Emitter<BankState> emit,
  ) async {
    emit(FetchingBeneficiariesState());
    try {
      final beneficiaries = await _service.getBeneficiaries();
      emit(BeneficiariesFetchedState(beneficiaries));
    } catch (e) {
      emit(FetchingBeneficiariesErrorState(e.toString()));
    }
  }

  void _addBeneficiary(
    AddBeneficiaryEvent event,
    Emitter<BankState> emit,
  ) async {
    emit(AddingBeneficiaryState());
    try {
      final beneficiary = await _service.addBeneficiary(
        accountHolderName: event.accountHolderName,
        accountNumber: event.accountNumber,
        bankCode: event.bankCode,
        branchCode: event.branchCode,
        bankName: event.bankName,
        branchName: event.branchName,
        nickname: event.nickname,
      );
      emit(BeneficiaryAddedState(beneficiary));
      // Refresh the list after adding
      add(FetchBeneficiariesEvent());
    } catch (e) {
      emit(AddingBeneficiaryErrorState(e.toString()));
    }
  }

  void _removeBeneficiary(
    RemoveBeneficiaryEvent event,
    Emitter<BankState> emit,
  ) async {
    emit(RemovingBeneficiaryState());
    try {
      await _service.removeBeneficiary(event.beneficiaryId);
      emit(BeneficiaryRemovedState());
      // Refresh the list after removing
      add(FetchBeneficiariesEvent());
    } catch (e) {
      emit(RemovingBeneficiaryErrorState(e.toString()));
    }
  }

  void _updateBeneficiary(
    UpdateBeneficiaryEvent event,
    Emitter<BankState> emit,
  ) async {
    emit(UpdatingBeneficiaryState());
    try {
      final beneficiary = await _service.updateBeneficiary(
        beneficiaryId: event.beneficiaryId,
        accountHolderName: event.accountHolderName,
        accountNumber: event.accountNumber,
        bankCode: event.bankCode,
        branchCode: event.branchCode,
        bankName: event.bankName,
        branchName: event.branchName,
        nickname: event.nickname,
      );
      emit(BeneficiaryUpdatedState(beneficiary));
      // Refresh the list after updating
      add(FetchBeneficiariesEvent());
    } catch (e) {
      emit(UpdatingBeneficiaryErrorState(e.toString()));
    }
  }
} 