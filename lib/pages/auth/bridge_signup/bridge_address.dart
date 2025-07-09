import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:folomoney/config/colors.dart';
import 'package:folomoney/layout/device.dart';
import 'package:folomoney/reactive/blocs/user/user_bloc.dart';
import 'package:folomoney/utilities/get_folo.dart';
import 'package:folomoney/widgets/folo_button.dart';
import 'package:folomoney/widgets/loader.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';
import 'package:folomoney/app_router.dart';

class BridgeAddress extends StatefulWidget {
  final PageController pageController;

  const BridgeAddress({
    super.key,
    required this.pageController,
  });

  @override
  State<BridgeAddress> createState() => _BridgeAddressState();
}

class _BridgeAddressState extends State<BridgeAddress> {
  final GlobalKey<FormBuilderState> _formKey = GlobalKey<FormBuilderState>();
  bool _isSubmitting = false;

  void _submitAddress() async {
    if (_formKey.currentState!.saveAndValidate()) {
      setState(() {
        _isSubmitting = true;
      });

      final formData = _formKey.currentState!.value;
      
      try {
        // Update user with address data
        BlocProvider.of<UserBloc>(context).add(
          UpdateUserEvent(data: {
            'street_line_1': formData['streetLine1'],
            'street_line_2': formData['streetLine2'],
            'city': formData['city'],
            'state': formData['state'],
            'postal_code': formData['postalCode'],
            'country': 'US', // Default for now
          }),
        );
      } catch (e) {
        setState(() {
          _isSubmitting = false;
        });
        GetFolo.errorSnackBar(context, content: 'Failed to update address');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<UserBloc, UserState>(
      listener: (context, state) {
        if (state is UserUpdatedState) {
          setState(() {
            _isSubmitting = false;
          });
          GetFolo.successSnackBar(context, content: 'Account setup completed! 🎉');
          Get.offAllNamed(AppRouter.homePageRoute);
        } else if (state is UpdatingUserErrorState) {
          setState(() {
            _isSubmitting = false;
          });
          GetFolo.errorSnackBar(context, content: 'Setup failed. Please try again.');
        }
      },
      child: Padding(
        padding: EdgeInsets.all(Device.margin(context)),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: FormBuilder(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: Device.margin(context)),
                      _buildAddressInfo(),
                      SizedBox(height: Device.margin(context) * 2),
                      _buildAddressForm(),
                    ],
                  ),
                ),
              ),
            ),
            _buildBottomButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressInfo() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: kPrimaryLight.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kPrimaryLight.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: kPrimaryLight.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.home,
              size: 40,
              color: kPrimaryLight,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Residential Address',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xff0F172A),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'Enter your current residential address for verification.',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xff64748B),
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildAddressForm() {
    return Column(
      children: [
        FormBuilderTextField(
          name: 'streetLine1',
          decoration: _inputDecoration('Street Address Line 1'),
          validator: FormBuilderValidators.required(),
        ),
        const SizedBox(height: 16),
        FormBuilderTextField(
          name: 'streetLine2',
          decoration: _inputDecoration('Street Address Line 2 (Optional)'),
        ),
        const SizedBox(height: 16),
        FormBuilderTextField(
          name: 'city',
          decoration: _inputDecoration('City'),
          validator: FormBuilderValidators.required(),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: FormBuilderTextField(
                name: 'state',
                decoration: _inputDecoration('State/Province'),
                validator: FormBuilderValidators.required(),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: FormBuilderTextField(
                name: 'postalCode',
                decoration: _inputDecoration('Postal Code'),
                validator: FormBuilderValidators.required(),
              ),
            ),
          ],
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
            onPressed: !_isSubmitting ? _submitAddress : null,
            child: _isSubmitting
                ? const FoloLoader()
                : const Text('Complete Setup'),
          ),
        ),
      ),
    );
  }
} 