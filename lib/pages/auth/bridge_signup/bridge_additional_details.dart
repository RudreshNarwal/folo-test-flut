import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:folomoney/config/colors.dart';
import 'package:folomoney/layout/device.dart';
import 'package:folomoney/models/occupation_response.dart';
import 'package:folomoney/reactive/blocs/master/master_bloc.dart';
import 'package:folomoney/reactive/blocs/user/user_bloc.dart';
import 'package:folomoney/utilities/get_folo.dart';
import 'package:folomoney/widgets/folo_button.dart';
import 'package:folomoney/widgets/loader.dart';
import 'package:form_builder_validators/form_builder_validators.dart';

class BridgeAdditionalDetails extends StatelessWidget {
  const BridgeAdditionalDetails({
    super.key,
    required this.pageController,
    required this.countryCode,
  });

  final PageController pageController;
  final String countryCode;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => MasterBloc()..add(FetchOccupationsEvent()),
      child: _BridgeAdditionalDetailsView(
        pageController: pageController,
        countryCode: countryCode,
      ),
    );
  }
}

class _BridgeAdditionalDetailsView extends StatefulWidget {
  final PageController pageController;
  final String countryCode;

  const _BridgeAdditionalDetailsView({
    required this.pageController,
    required this.countryCode,
  });

  @override
  State<_BridgeAdditionalDetailsView> createState() => _BridgeAdditionalDetailsViewState();
}

class _BridgeAdditionalDetailsViewState extends State<_BridgeAdditionalDetailsView> {
  final GlobalKey<FormBuilderState> _formKey = GlobalKey<FormBuilderState>();
  bool _isSubmitting = false;

  List<OccupationResponse> _occupations = [];
  OccupationResponse? _selectedOccupation;
  final TextEditingController _occupationSearchController = TextEditingController();
  final TextEditingController _occupationController = TextEditingController();

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _occupationController.dispose();
    _occupationSearchController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState!.saveAndValidate()) {
      setState(() {
        _isSubmitting = true;
      });

      final formData = _formKey.currentState!.value;
      
      final Map<String, dynamic> dataToSubmit = {
        'first_name': formData['first_name'],
        'middle_name': formData['middle_name'],
        'last_name': formData['last_name'],
        'email': formData['email'],
        'dob': formData['dob']?.toIso8601String().substring(0, 10),
        'gender': formData['gender'],
        'marital_status': formData['marital_status'],
        'employment_status': formData['employment_status'],
        'expected_monthly_payments': formData['expected_monthly_payments'],
        'account_purpose': formData['account_purpose'],
        'account_purpose_other': formData['account_purpose_other'],
        'source_of_funds': formData['source_of_funds'],
        'acting_as_intermediary': formData['acting_as_intermediary'],
        'occupation': _selectedOccupation?.id,
      };

      BlocProvider.of<UserBloc>(context).add(
        UpdateUserEvent(data: dataToSubmit),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = GetFolo.user();

    return BlocListener<UserBloc, UserState>(
      listener: (context, state) {
        if (state is UserUpdatedState) {
          setState(() {
            _isSubmitting = false;
          });
          widget.pageController.nextPage(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOut,
          );
        } else if (state is UpdatingUserErrorState) {
          setState(() {
            _isSubmitting = false;
          });
          GetFolo.errorSnackBar(context, content: state.message);
        }
      },
      child: Padding(
        padding: EdgeInsets.all(Device.margin(context)),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: BlocConsumer<MasterBloc, MasterState>(
                  listener: (context, state) {
                    if (state is OccupationsLoaded) {
                      setState(() {
                        _occupations = state.occupations;
                        // Prefill occupation if user has one
                        final user = GetFolo.user();
                        if (user.occupationId != null) {
                          try {
                            _selectedOccupation = _occupations.firstWhere(
                              (occ) => occ.id == user.occupationId,
                            );
                            // Update the controller and the form field value
                            _occupationController.text = _selectedOccupation!.name;
                            _formKey.currentState?.fields['occupation']?.didChange(_selectedOccupation!.name);
                            print('Occupation prefilled: ${_selectedOccupation!.name} (ID: ${user.occupationId})');
                          } catch (e) {
                            // Occupation not found, keep null
                            print('Occupation not found for ID: ${user.occupationId}');
                          }
                        } else {
                          print('No occupation ID found for user');
                        }
                      });
                    }
                  },
                  builder: (context, state) {
                    return FormBuilder(
                      key: _formKey,
                      initialValue: {
                        'first_name': user.firstName,
                        'middle_name': user.middleName,
                        'last_name': user.lastName,
                        'email': user.email,
                        'dob': user.dob,
                        'gender': user.gender,
                        'marital_status': user.maritalStatus,
                        'employment_status': user.employmentStatus,
                        'expected_monthly_payments': user.expectedMonthlyPayments,
                        'account_purpose': user.accountPurpose,
                        'account_purpose_other': user.accountPurposeOther,
                        'source_of_funds': user.sourceOfFunds,
                        'acting_as_intermediary': user.actingAsIntermediary ?? false,
                      },
                      child: Column(
                        children: [
                          SizedBox(height: Device.margin(context)),
                          _buildBasicFields(),
                          if (widget.countryCode != '+1' && widget.countryCode != '+44')
                            _buildAdditionalFields(state),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
            _buildBottomButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildBasicFields() {
    return Column(
      children: [
        FormBuilderTextField(
          name: 'first_name',
          decoration: _inputDecoration('First Name'),
          validator: FormBuilderValidators.required(),
        ),
        const SizedBox(height: 16),
        FormBuilderTextField(
          name: 'middle_name',
          decoration: _inputDecoration('Middle Name (Optional)'),
        ),
        const SizedBox(height: 16),
        FormBuilderTextField(
          name: 'last_name',
          decoration: _inputDecoration('Last Name'),
          validator: FormBuilderValidators.required(),
        ),
        const SizedBox(height: 16),
        FormBuilderTextField(
          name: 'email',
          decoration: _inputDecoration('Email'),
          validator: FormBuilderValidators.compose([
            FormBuilderValidators.required(),
            FormBuilderValidators.email(),
          ]),
        ),
        const SizedBox(height: 16),
        
        // Date of Birth
        FormBuilderDateTimePicker(
          name: 'dob',
          decoration: _inputDecoration('Date of Birth'),
          inputType: InputType.date,
          validator: FormBuilderValidators.required(),
          firstDate: DateTime(1900), // Allow dates from 1900
          lastDate: DateTime.now().subtract(const Duration(days: 365 * 18)), // Must be 18+
          initialDate: GetFolo.user().dob != null && GetFolo.user().dob!.isBefore(DateTime.now().subtract(const Duration(days: 365 * 18)))
              ? GetFolo.user().dob
              : DateTime.now().subtract(const Duration(days: 365 * 25)), // Default to 25 years ago
        ),
        const SizedBox(height: 16),
        
        // Gender
        FormBuilderDropdown<String>(
          name: 'gender',
          decoration: _inputDecoration('Gender'),
          items: const [
            DropdownMenuItem(value: 'Male', child: Text('Male')),
            DropdownMenuItem(value: 'Female', child: Text('Female')),
            DropdownMenuItem(value: 'Other', child: Text('Other')),
          ],
          validator: FormBuilderValidators.required(),
        ),
        const SizedBox(height: 16),
        
        // Marital Status
        FormBuilderDropdown<String>(
          name: 'marital_status',
          decoration: _inputDecoration('Marital Status'),
          items: const [
            DropdownMenuItem(value: 'Single', child: Text('Single')),
            DropdownMenuItem(value: 'Married', child: Text('Married')),
            DropdownMenuItem(value: 'Divorced', child: Text('Divorced')),
            DropdownMenuItem(value: 'Widowed', child: Text('Widowed')),
          ],
          validator: FormBuilderValidators.required(),
        ),
      ],
    );
  }

  Widget _buildAdditionalFields(MasterState state) {
    return Column(
      children: [
        const SizedBox(height: 32),
        
        // Employment Status
        FormBuilderDropdown<String>(
          name: 'employment_status',
          decoration: _inputDecoration('Employment Status'),
          items: const [
            DropdownMenuItem(value: 'Employed', child: Text('Employed')),
            DropdownMenuItem(value: 'Unemployed', child: Text('Unemployed')),
            DropdownMenuItem(value: 'Student', child: Text('Student')),
            DropdownMenuItem(value: 'Retired', child: Text('Retired')),
            DropdownMenuItem(value: 'Homemaker', child: Text('Homemaker')),
            DropdownMenuItem(value: 'Self Employed', child: Text('Self Employed')),
          ],
          validator: FormBuilderValidators.required(),
        ),
        const SizedBox(height: 16),
        
        // Occupation
        _buildOccupationField(state),
        const SizedBox(height: 16),
        
        // Expected Monthly Payments
        FormBuilderTextField(
          name: 'expected_monthly_payments',
          decoration: _inputDecoration('Expected Monthly Payments (\$)'),
          keyboardType: TextInputType.number,
          validator: FormBuilderValidators.compose([
            FormBuilderValidators.required(),
            FormBuilderValidators.numeric(),
          ]),
        ),
        const SizedBox(height: 16),
        
        // Account Purpose
        FormBuilderDropdown<String>(
          name: 'account_purpose',
          decoration: _inputDecoration('Account Purpose'),
          items: const [
            DropdownMenuItem(value: 'Personal or Living Expenses', child: Text('Personal or Living Expenses')),
            DropdownMenuItem(value: 'Payments to Friends or Family Abroad', child: Text('Payments to Friends or Family Abroad')),
            DropdownMenuItem(value: 'Purchase Goods and Services', child: Text('Purchase Goods and Services')),
            DropdownMenuItem(value: 'Investment Purposes', child: Text('Investment Purposes')),
            DropdownMenuItem(value: 'Operating a Company', child: Text('Operating a Company')),
            DropdownMenuItem(value: 'Receive Salary', child: Text('Receive Salary')),
            DropdownMenuItem(value: 'Receive Payment for Freelancing', child: Text('Receive Payment for Freelancing')),
            DropdownMenuItem(value: 'E-commerce Retail Payments', child: Text('E-commerce Retail Payments')),
            DropdownMenuItem(value: 'Charitable Donations', child: Text('Charitable Donations')),
            DropdownMenuItem(value: 'Protect Wealth', child: Text('Protect Wealth')),
            DropdownMenuItem(value: 'Other', child: Text('Other')),
          ],
          validator: FormBuilderValidators.required(),
          onChanged: (value) {
            setState(() {
              // Trigger rebuild to show/hide "Other" field
            });
          },
        ),
        const SizedBox(height: 16),
        
        // Account Purpose Other (conditional)
        if (_formKey.currentState?.fields['account_purpose']?.value == 'Other')
          Column(
            children: [
              FormBuilderTextField(
                name: 'account_purpose_other',
                decoration: _inputDecoration('Please specify account purpose'),
                validator: FormBuilderValidators.required(),
              ),
              const SizedBox(height: 16),
            ],
          ),
        
        // Source of Funds
        FormBuilderDropdown<String>(
          name: 'source_of_funds',
          decoration: _inputDecoration('Source of Funds'),
          items: const [
            DropdownMenuItem(value: 'Salary', child: Text('Salary')),
            DropdownMenuItem(value: 'Company Funds', child: Text('Company Funds')),
            DropdownMenuItem(value: 'Savings', child: Text('Savings')),
            DropdownMenuItem(value: 'Investments/Loans', child: Text('Investments/Loans')),
            DropdownMenuItem(value: 'Inheritance', child: Text('Inheritance')),
            DropdownMenuItem(value: 'Gifts', child: Text('Gifts')),
            DropdownMenuItem(value: 'Sale of Assets/Real Estate', child: Text('Sale of Assets/Real Estate')),
            DropdownMenuItem(value: 'Pension/Retirement', child: Text('Pension/Retirement')),
            DropdownMenuItem(value: 'Government Benefits', child: Text('Government Benefits')),
            DropdownMenuItem(value: 'E-commerce Reseller', child: Text('E-commerce Reseller')),
            DropdownMenuItem(value: 'Gambling Proceeds', child: Text('Gambling Proceeds')),
            DropdownMenuItem(value: 'Someone Else\'s Funds', child: Text('Someone Else\'s Funds')),
          ],
          validator: FormBuilderValidators.required(),
        ),
        const SizedBox(height: 16),
        
        // Acting as Intermediary
        FormBuilderChoiceChip<bool>(
          name: 'acting_as_intermediary',
          decoration: _inputDecoration('Are you acting as an intermediary?'),
          options: const [
            FormBuilderChipOption(value: false, child: Text('No')),
            FormBuilderChipOption(value: true, child: Text('Yes')),
          ],
          validator: FormBuilderValidators.required(),
        ),
      ],
    );
  }

  Widget _buildOccupationField(MasterState state) {
    if (state is OccupationsLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    
    return InkWell(
      onTap: () => _showOccupationPicker(),
      child: AbsorbPointer(
        child: FormBuilderTextField(
          name: 'occupation',
          controller: _occupationController,
          decoration: _inputDecoration('Occupation'),
          validator: FormBuilderValidators.required(errorText: 'Occupation is required'),
        ),
      ),
    );
  }

  void _showOccupationPicker() {
    // Similar to country picker in signin.dart
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            final filteredOccupations = _occupations.where((occ) {
              return occ.name.toLowerCase().contains(_occupationSearchController.text.toLowerCase());
            }).toList();
            
            return Container(
              height: MediaQuery.of(context).size.height * 0.7,
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextField(
                    controller: _occupationSearchController,
                    decoration: InputDecoration(
                      hintText: 'Search occupations...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onChanged: (value) => setModalState(() {}),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: ListView.builder(
                      itemCount: filteredOccupations.length,
                      itemBuilder: (context, index) {
                        final occupation = filteredOccupations[index];
                        return ListTile(
                          title: Text(occupation.name),
                          trailing: _selectedOccupation?.id == occupation.id
                              ? Icon(Icons.check, color: kPrimaryLight)
                              : null,
                          onTap: () {
                            setState(() {
                              _selectedOccupation = occupation;
                              _occupationController.text = occupation.name;
                            });
                            Navigator.of(context).pop();
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: kPrimaryLight, width: 2),
      ),
      filled: true,
      fillColor: Colors.grey.shade50,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }

  Widget _buildBottomButton() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(top: 16),
        child: SizedBox(
          width: double.infinity,
          child: FoloButton(
            onPressed: _isSubmitting ? (){} : _submitForm,
            child: _isSubmitting ? const FoloLoader() : const Text('Continue'),
          ),
        ),
      ),
    );
  }
} 