import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:folomoney/config/colors.dart';
import 'package:folomoney/layout/device.dart';
import 'package:folomoney/widgets/folo_button.dart';
import 'package:form_builder_validators/form_builder_validators.dart';

class BridgeAdditionalDetails extends StatefulWidget {
  final PageController pageController;
  final String countryCode;

  const BridgeAdditionalDetails({
    super.key,
    required this.pageController,
    required this.countryCode,
  });

  @override
  State<BridgeAdditionalDetails> createState() => _BridgeAdditionalDetailsState();
}

class _BridgeAdditionalDetailsState extends State<BridgeAdditionalDetails> {
  final GlobalKey<FormBuilderState> _formKey = GlobalKey<FormBuilderState>();

  void _submitForm() {
    if (_formKey.currentState!.saveAndValidate()) {
      // Proceed to next page
      widget.pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(Device.margin(context)),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: FormBuilder(
                key: _formKey,
                child: Column(
                  children: [
                    SizedBox(height: Device.margin(context)),
                    _buildBasicFields(),
                    if (widget.countryCode != '+1' && widget.countryCode != '+44')
                      _buildAdditionalFields(),
                  ],
                ),
              ),
            ),
          ),
          _buildBottomButton(),
        ],
      ),
    );
  }

  Widget _buildBasicFields() {
    return Column(
      children: [
        FormBuilderTextField(
          name: 'firstName',
          decoration: _inputDecoration('First Name'),
          validator: FormBuilderValidators.required(),
        ),
        const SizedBox(height: 16),
        FormBuilderTextField(
          name: 'lastName',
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
      ],
    );
  }

  Widget _buildAdditionalFields() {
    return Column(
      children: [
        const SizedBox(height: 32),
        FormBuilderDropdown(
          name: 'employmentStatus',
          decoration: _inputDecoration('Employment Status'),
          items: ['employed', 'self_employed', 'unemployed']
              .map((e) => DropdownMenuItem(value: e, child: Text(e.replaceAll('_', ' ').toUpperCase())))
              .toList(),
          validator: FormBuilderValidators.required(),
        ),
        const SizedBox(height: 16),
        FormBuilderTextField(
          name: 'expectedMonthlyPayments',
          decoration: _inputDecoration('Expected Monthly Payments'),
          keyboardType: TextInputType.number,
          validator: FormBuilderValidators.required(),
        ),
      ],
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
            onPressed: _submitForm,
            child: const Text('Continue'),
          ),
        ),
      ),
    );
  }
} 