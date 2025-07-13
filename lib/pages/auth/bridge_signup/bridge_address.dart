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
import 'package:lottie/lottie.dart';
import 'package:animate_do/animate_do.dart';
import 'package:folomoney/utilities/helper.dart'; // Added import for Helper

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
        // Update user with address data - backend expects address as separate object
        BlocProvider.of<UserBloc>(context).add(
          UpdateUserEvent(data: {
            'address': {
              'address_type': 'PRIMARY',
              'line1': formData['line1'],
              'line2': formData['line2'],
              'city': formData['city'],
              'state': formData['state'],
              'code': formData['code'],
              'country': formData['country'],
            }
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

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return FadeInUp(
          duration: const Duration(milliseconds: 500),
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            contentPadding: const EdgeInsets.all(24),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Lottie.asset(
                  'assets/lottie/success_rocket.json', // Assuming you have a cool success animation
                  height: 120,
                  repeat: false,
                ),
                const SizedBox(height: 24),
                const Text(
                  'You\'re All Set! 🚀',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Your international wallet is ready. Time to conquer the world!',
                  style: TextStyle(
                    fontSize: 16,
                    color: Color(0xff64748B),
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                _buildFeatureHighlight(
                  icon: Icons.flash_on,
                  text: 'Global transfers at lightning speed',
                ),
                const SizedBox(height: 8),
                _buildFeatureHighlight(
                  icon: Icons.shield_moon,
                  text: 'Bank-level security to keep your funds safe',
                ),
                const SizedBox(height: 8),
                _buildFeatureHighlight(
                  icon: Icons.local_offer,
                  text: 'The lowest fees in the universe (probably)',
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Get.offAllNamed(AppRouter.homePageRoute),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kPrimaryLight,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Let\'s Go!', style: TextStyle(fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFeatureHighlight({required IconData icon, required String text}) {
    return Row(
      children: [
        Icon(icon, color: kPrimaryLight, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 14),
          ),
        ),
      ],
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return FadeInUp(
          duration: const Duration(milliseconds: 500),
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            contentPadding: const EdgeInsets.all(24),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Lottie.asset(
                  'assets/lottie/error_cloud.json', // Assuming you have an error animation
                  height: 120,
                  repeat: false,
                ),
                const SizedBox(height: 24),
                const Text(
                  'Uh Oh, Houston!',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'We have a problem. Your setup couldn\'t be completed.\n\nError: $message',
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xff64748B),
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      _submitAddress();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kPrimaryLight,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Try Again', style: TextStyle(fontSize: 16)),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () {
                      // Open WhatsApp support chat
                      Helper.openUrl(url: 'https://wa.me/254111222333'); // Replace with your support number
                    },
                    child: const Text('Contact Support'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final address = GetFolo.user().address;
    
    return BlocListener<UserBloc, UserState>(
      listener: (context, state) {
        if (state is UserUpdatedState) {
          // Address updated, now create Bridge customer
          context.read<UserBloc>().add(CreateBridgeCustomerEvent());
        } else if (state is BridgeCustomerCreatedState) {
          setState(() {
            _isSubmitting = false;
          });
          _showSuccessDialog();
        } else if (state is UpdatingUserErrorState || state is CreatingBridgeCustomerErrorState) {
          setState(() {
            _isSubmitting = false;
          });
          final message = state is UpdatingUserErrorState ? state.message : (state as CreatingBridgeCustomerErrorState).message;
          _showErrorDialog(message);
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
                  initialValue: {
                    if (address != null) ...{
                      'line1': address.line1,
                      'line2': address.line2,
                      'city': address.city,
                      'state': address.state,
                      'code': address.code,
                      'country': address.country,
                    }
                  },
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
          name: 'line1',
          decoration: _inputDecoration('Street Address Line 1'),
          validator: FormBuilderValidators.required(),
        ),
        const SizedBox(height: 16),
        FormBuilderTextField(
          name: 'line2',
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
                name: 'code',
                decoration: _inputDecoration('Postal Code'),
                validator: FormBuilderValidators.required(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        FormBuilderDropdown<String>(
          name: 'country',
          decoration: _inputDecoration('Country'),
          items: const [
            DropdownMenuItem(value: 'US', child: Text('United States')),
            DropdownMenuItem(value: 'GB', child: Text('United Kingdom')),
            DropdownMenuItem(value: 'CA', child: Text('Canada')),
            DropdownMenuItem(value: 'AU', child: Text('Australia')),
            DropdownMenuItem(value: 'DE', child: Text('Germany')),
            DropdownMenuItem(value: 'FR', child: Text('France')),
            // Add more countries as needed
          ],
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