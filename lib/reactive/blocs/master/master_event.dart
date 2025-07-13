part of 'master_bloc.dart';

abstract class MasterEvent {}

class FetchCountriesEvent extends MasterEvent {}

class FetchStatesEvent extends MasterEvent {
  final int countryId;
  final String? search;
  FetchStatesEvent({required this.countryId, this.search});
}

class FetchOccupationsEvent extends MasterEvent {
  final String? search;
  FetchOccupationsEvent({this.search});
} 