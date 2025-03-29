// widgets/country_field.dart

import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:folomoney/widgets/bottom_sheet.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';

import '../../constants/countries.dart';
import '../../layout/device.dart';
import '../folo_search_field.dart'; // Adjust the path as needed

class CountryField extends StatefulWidget {
  const CountryField({
    Key? key,
    required this.name,
    required this.labelText,
    required this.fbKey,
    this.onChanged,
    this.validator,
    this.readonly = false,
  }) : super(key: key);

  final GlobalKey<FormBuilderState> fbKey;
  final String labelText;
  final String name;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator? validator;
  final bool readonly;

  @override
  State<CountryField> createState() => _CountryFieldState();
}

class _CountryFieldState extends State<CountryField> {
  String? _val;
  Country? _selectedCountry;

  @override
  void initState() {
    super.initState();
    _val = widget.fbKey.currentState?.initialValue[widget.name];
    if (_val != null) {
      _selectedCountry = countries.firstWhere(
        (country) => country.code == _val,
        orElse: () => countries.first,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormBuilderField<String>(
      initialValue: _val,
      name: widget.name,
      validator: widget.validator ?? FormBuilderValidators.compose([FormBuilderValidators.required()]),
      builder: (field) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.labelText, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8.0),
            GestureDetector(
                onTap: widget.readonly ? null : () => _selectCountrySheet(field: field),
                child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: field.errorText == null ? Colors.grey : Colors.red,
                      ),
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      _selectedCountry == null
                          ? Text(
                              'Select Country',
                              style: TextStyle(color: Colors.grey[600]),
                            )
                          : Row(children: [
                              Text(
                                _selectedCountry!.name,
                                style: TextStyle(color: Colors.black),
                              )
                            ]),
                      Icon(Icons.arrow_drop_down, color: Colors.grey[600]),
                    ]))),
            if (field.errorText != null)
              Padding(
                padding: const EdgeInsets.only(top: 8.0, left: 12.0),
                child: Text(
                  field.errorText!,
                  style: TextStyle(color: Colors.red[700], fontSize: 12.0),
                ),
              ),
          ],
        );
      },
    );
  }

  Future<void> _selectCountrySheet({required FormFieldState<String> field}) async {
    foloBottomSheet(
      context,
      child: SizedBox(
        height: Device.height(context) * 0.6, // Adjust the height as needed
        child: SelectCountry(
          countries: countries,
          onCountrySelected: (Country country) {
            Get.back();
            setState(() {
              _selectedCountry = country;
              _val = country.code;
            });
            field.didChange(_val);
            if (widget.onChanged != null) {
              widget.onChanged!(_val!);
            }
          },
        ),
      ),
    );
  }
}

class SelectCountry extends StatefulWidget {
  const SelectCountry({
    Key? key,
    required this.countries,
    required this.onCountrySelected,
  }) : super(key: key);

  final List<Country> countries;
  final Function(Country) onCountrySelected;

  @override
  State<SelectCountry> createState() => _SelectCountryState();
}

class _SelectCountryState extends State<SelectCountry> {
  List<Country> _filteredCountries = [];
  String searchTxt = '';

  @override
  void initState() {
    super.initState();
    _filteredCountries = widget.countries;
  }

  void _filterCountries(String query) {
    final filtered = widget.countries
        .where((country) => country.name.toLowerCase().contains(query.toLowerCase()) || country.code.toLowerCase().contains(query.toLowerCase()))
        .toList();
    setState(() {
      _filteredCountries = filtered;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      _closeButton(),
      _searchField(),
      SizedBox(height: Device.margin(context)),
      Expanded(
        child: _filteredCountries.isNotEmpty
            ? ListView.builder(
                itemCount: _filteredCountries.length,
                itemBuilder: (context, index) {
                  final country = _filteredCountries[index];
                  return ListTile(
                    title: Text(country.name),
                    subtitle: Text(country.code),
                    onTap: () => widget.onCountrySelected(country),
                  );
                })
            : Center(
                child: Text('No countries found'),
              ),
      )
    ]);
  }

  Widget _searchField() {
    return Padding(
        padding: EdgeInsets.all(Device.margin(context)),
        child: FoloSearchField(
            hintText: 'Search Country',
            onChanged: (value) {
              _filterCountries(value ?? '');
            }));
  }

  Widget _closeButton() {
    return Padding(
        padding: EdgeInsets.all(Device.margin(context)),
        child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [IconButton(onPressed: () => Navigator.of(context).pop(), icon: const Icon(Icons.close, color: Colors.grey))]));
  }
}
