import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:folomoney/models/country_response.dart';
import 'package:folomoney/models/occupation_response.dart';
import 'package:folomoney/models/state_response.dart';
import 'package:folomoney/services/master_service.dart';
import 'package:meta/meta.dart';

part 'master_event.dart';
part 'master_state.dart';

class MasterBloc extends Bloc<MasterEvent, MasterState> {
  final MasterService _masterService = MasterService();

  MasterBloc() : super(MasterInitial()) {
    on<FetchCountriesEvent>(_onFetchCountries);
    on<FetchStatesEvent>(_onFetchStates);
    on<FetchOccupationsEvent>(_onFetchOccupations);
  }

  Future<void> _onFetchCountries(
    FetchCountriesEvent event,
    Emitter<MasterState> emit,
  ) async {
    emit(CountriesLoading());
    try {
      final countries = await _masterService.getCountries();
      emit(CountriesLoaded(countries: countries));
    } catch (e) {
      emit(CountriesError(message: e.toString()));
    }
  }

  Future<void> _onFetchStates(
    FetchStatesEvent event,
    Emitter<MasterState> emit,
  ) async {
    emit(StatesLoading());
    try {
      final states = await _masterService.getStates(event.countryId, search: event.search);
      emit(StatesLoaded(states: states));
    } catch (e) {
      emit(StatesError(message: e.toString()));
    }
  }

  Future<void> _onFetchOccupations(
    FetchOccupationsEvent event,
    Emitter<MasterState> emit,
  ) async {
    emit(OccupationsLoading());
    try {
      final occupations = await _masterService.getOccupations(search: event.search);
      emit(OccupationsLoaded(occupations: occupations));
    } catch (e) {
      emit(OccupationsError(message: e.toString()));
    }
  }
} 