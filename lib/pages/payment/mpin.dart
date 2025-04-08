import 'package:flutter/material.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../../config/images.dart';
import '../../layout/device.dart'; // Import package

class MpinPage extends StatefulWidget {
  // Parameters likely needed for a real scenario
  final String amount;
  final String recipientName;
  final String sourceAccountMasked;
  final String sourceBankName;
  final String sourceBankLogoText; // Or use an image path/widget

  const MpinPage({
    super.key,
    // Default values from screenshot for demonstration
    this.amount = "200",
    this.recipientName = "Rudresh Narwal",
    this.sourceAccountMasked = "XXXXX07643",
    this.sourceBankName = "Folo Account",
    this.sourceBankLogoText = "DTB",
  });

  @override
  State<MpinPage> createState() => _MpinPageState();
}

class _MpinPageState extends State<MpinPage> {
  final TextEditingController _pinController = TextEditingController();
  final FocusNode _pinFocusNode = FocusNode();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>(); // Optional: for validation
  String _currentPin = ""; // To track entered PIN length

  @override
  void dispose() {
    _pinController.dispose();
    _pinFocusNode.dispose();
    super.dispose();
  }

  // Function to handle PIN submission
  void _submitPin(String pin) {
    // --- Add your actual PIN verification and submission logic here ---
    print("Submitting PIN: $pin");
    FocusScope.of(context).unfocus(); // Hide keyboard

    // Show feedback to the user
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Processing payment with PIN $pin...")),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(
        elevation: 2,
        leadingWidth: 90,
        leading: TextButton(
          onPressed: () => Navigator.pop(context), // Go back on cancel
          child: const Text("Cancel"),
          style: TextButton.styleFrom(foregroundColor: colorScheme.onSurface), // Ensure visibility
        ),
        title: null,
        actions: [IconButton(icon: const Icon(Icons.more_vert), onPressed: () {})],
        backgroundColor: theme.scaffoldBackgroundColor,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          // Stretch children horizontally where appropriate (like the button)
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- Source Account Information ---
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.start, children: [
              // Bank Name and Account Number (Left Aligned)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.sourceBankName, style: textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    widget.sourceAccountMasked,
                    style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant), // Muted color
                  ),
                ],
              ),
              // Bank Logo/Text (Right Aligned) - Placeholder Styling
              Column(mainAxisSize: MainAxisSize.min,children: [
                // Text('Powered By', style: textTheme.bodySmall?.copyWith(color: Colors.grey)),
                Image.asset(Images.dtb, height: 30)])
            ]),
            const SizedBox(height: 24), // Spacing

            // --- Transaction Details Container ---
            Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  // Use a subtle background color from the theme
                  color: colorScheme.tertiaryContainer,
                  borderRadius: BorderRadius.circular(12), // Rounded corners
                ),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  // Recipient Info (Left Aligned)
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text("To", style: textTheme.bodySmall),
                    const SizedBox(height: 2),
                    Text(widget.recipientName, style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500))
                  ]),
                  // Amount (Right Aligned)
                  Text("Ksh ${widget.amount}", style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold))
                ])),
            const SizedBox(height: 48), // More spacing before MPIN

            // --- MPIN Input Section ---
            Center(
              child: Text(
                "Enter 4-Digit MPIN",
                style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 16),

            // Using pin_code_fields package for the input
            Padding(
              padding: EdgeInsets.symmetric(horizontal: Device.width(context) * 0.1),
              child: Form(
                key: _formKey,
                child: PinCodeTextField(
                  appContext: context,
                  length: 4,
                  // 4 digit PIN
                  controller: _pinController,
                  focusNode: _pinFocusNode,
                  autoFocus: true,
                  keyboardType: TextInputType.number,
                  obscureText: true,
                  obscuringCharacter: '*',
                  blinkWhenObscuring: false,
                  animationType: AnimationType.fade,
                  pinTheme: PinTheme(
                    shape: PinCodeFieldShape.box,
                    borderRadius: BorderRadius.circular(12),
                    fieldHeight: 55,
                    fieldWidth: 55,
                    borderWidth: 1.5,
                    activeFillColor: colorScheme.surface,
                    inactiveFillColor: colorScheme.surface,
                    selectedFillColor: colorScheme.surface,
                    activeColor: colorScheme.primary,
                    inactiveColor: colorScheme.outlineVariant,
                    selectedColor: colorScheme.primary, // Border color when selected by cursor
                  ),
                  cursorColor: colorScheme.primary,
                  animationDuration: const Duration(milliseconds: 200),
                  enableActiveFill: true,
                  onChanged: (value) {
                    setState(() {
                      _currentPin = value;
                    });
                  },
                  onCompleted: (value) {
                    print("PIN Completed: $value");
                    _submitPin(value);
                  },
                  beforeTextPaste: (text) {
                    return false;
                  },
                ),
              ),
            ),

            const Spacer(), // Pushes the Submit button to the bottom

            FilledButton(
              onPressed: () {
                if (_currentPin.length == 4) {
                  _submitPin(_currentPin);
                }
              },
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14), // Button height
                textStyle: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              child: const Text('Submit'),
            ),
          ],
        ),
      ),
    );
  }
}
