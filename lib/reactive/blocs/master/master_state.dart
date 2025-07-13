part of 'master_bloc.dart';

abstract class MasterState {}

class MasterInitial extends MasterState {}

class CountriesLoading extends MasterState {}
class CountriesLoaded extends MasterState {
  final List<CountryResponse> countries;
  CountriesLoaded({required this.countries});
}
class CountriesError extends MasterState {
  final String message;
  CountriesError({required this.message});
}

class StatesLoading extends MasterState {}
class StatesLoaded extends MasterState {
  final List<StateResponse> states;
  StatesLoaded({required this.states});
}
class StatesError extends MasterState {
  final String message;
  StatesError({required this.message});
}

class OccupationsLoading extends MasterState {}
class OccupationsLoaded extends MasterState {
  final List<OccupationResponse> occupations;
  OccupationsLoaded({required this.occupations});
}
class OccupationsError extends MasterState {
  final String message;
  OccupationsError({required this.message});
} 