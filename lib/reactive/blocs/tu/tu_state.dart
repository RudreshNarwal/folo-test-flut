part of 'tu_bloc.dart';

abstract class TuState {
  const TuState();
}

class UninitializedState extends TuState {}

class GettingCreditScoreState extends TuState {}

class CreditScoreRetrievedState extends TuState {
  const CreditScoreRetrievedState({required this.crResponse});

  final CrResponse crResponse;

  List<Object> get props => [crResponse];
}

class GettingCreditScoreErrorState extends TuState {
  const GettingCreditScoreErrorState({required this.message});

  final String message;

  List<Object> get props => [message];
}
