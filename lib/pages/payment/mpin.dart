import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:folomoney/reactive/blocs/wallet/wallet_bloc.dart';
import 'package:folomoney/widgets/loader.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:get/get.dart';
import 'package:folomoney/app_router.dart';

import '../../config/images.dart';
import '../../config/keys.dart';
import '../../layout/device.dart';
import '../../models/wallet_response.dart';
import '../../utilities/get_folo.dart';
import '../../utilities/preferences.dart'; // Import package

class MpinPage extends StatefulWidget {
  // Parameters likely needed for a real scenario
  final String amount;
  final String recipientName;
  final String sourceAccountMasked;
  final String sourceBankName;
  final String sourceBankLogoText; // Or use an image path/widget
  final String description;
  final String paymentOption;
  final String toWalletId;
  final String recipientPhone; // New field for recipient phone
  final String beneficiaryId; // For bank transfers
  final String bankName; // For bank transfers  
  final String paymentType; // 'bank' or 'wallet'

  const MpinPage(
      {super.key,
      // Default values from screenshot for demonstration
      required this.amount,
      required this.recipientName,
      this.sourceBankName = "Folo Account",
      this.sourceBankLogoText = "DTB",
      required this.toWalletId,
      required this.description,
      required this.paymentOption,
      required this.sourceAccountMasked,
      required this.recipientPhone,
      this.beneficiaryId = '',
      this.bankName = '',
      this.paymentType = ''});

  @override
  State<MpinPage> createState() => _MpinPageState();
}

class _MpinPageState extends State<MpinPage> {
  final TextEditingController _pinController = TextEditingController();
  final TextEditingController _confirmPinController = TextEditingController();
  final FocusNode _pinFocusNode = FocusNode();
  final FocusNode _confirmPinFocusNode = FocusNode();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>(); // Optional: for validation
  String _currentPin = ""; // To track entered PIN length
  bool hasMpin = GetFolo.wallet().hasMpin;
  late WalletBloc _walletBloc;

  @override
  void initState() {
    super.initState();
    print('Has MPIN: ${GetFolo.wallet().hasMpin} ${GetFolo.wallet().toJson()}');
    _walletBloc = BlocProvider.of<WalletBloc>(context);
  }

  @override
  void dispose() {
    _pinController.dispose();
    _pinFocusNode.dispose();
    super.dispose();
  }

  // Function to handle PIN submission
  void _submitPin(String pin) {
      if (widget.paymentType == 'bank' && widget.beneficiaryId.isNotEmpty) {
      _walletBloc.add(
        MakeTransferEvent(
          transferType: 'bank',
          beneficiaryId: int.parse(widget.beneficiaryId),
          amount: double.parse(widget.amount),
          description: widget.description.isEmpty ? 'Transfer to bank' : widget.description,
          reference: 'REF${DateTime.now().millisecondsSinceEpoch}',
          mpin: pin,
        ),
      );
    } else if (widget.paymentType == 'wallet' && widget.toWalletId.isNotEmpty) {
      _walletBloc.add(
        MakeTransferEvent(
          transferType: 'wallet',
          toWalletId: int.parse(widget.toWalletId),
          amount: double.parse(widget.amount),
          description: widget.description.isEmpty ? 'Transfer to wallet' : widget.description,
          mpin: pin,
        ),
      );
    } else if (widget.paymentType == 'mpesa' && widget.recipientPhone.isNotEmpty) {
      _walletBloc.add(
        MakeTransferEvent(
          transferType: 'mpesa',
          amount: double.parse(widget.amount),
          phoneNumber: widget.recipientPhone,
          contactName: widget.recipientName,
          description: widget.description.isEmpty ? 'Transfer to M-Pesa' : widget.description,
          mpin: pin,
        ),
      );
      } else {
      GetFolo.errorSnackBar(context, content: 'Invalid payment type or missing details.');
    }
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
        body: SingleChildScrollView(
          child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Column(
                  // Stretch children horizontally where appropriate (like the button)
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // --- Source Account Information ---
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.start, children: [
                      // Bank Name and Account Number (Left Aligned)
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(
                          // Show appropriate source based on payment option
                          widget.paymentOption == 'pesaLink' ? 'Folo Wallet' : widget.sourceBankName, 
                          style: textTheme.titleMedium
                        ),
                        const SizedBox(height: 2),
                        Text(
                          // If account number is empty or too short, show current user's phone instead
                          (widget.sourceAccountMasked.isEmpty || widget.sourceAccountMasked.length < 4)
                              ? _maskPhoneNumber(GetFolo.wallet().accountNumber ?? GetFolo.user().mobile) // Get current user's phone
                              : 'X' * (widget.sourceAccountMasked.length - 4) + widget.sourceAccountMasked.substring(widget.sourceAccountMasked.length - 4),
                          style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant)
                        )
                      ]),
                      // Bank Logo/Text (Right Aligned) - Placeholder Styling
                      Column(mainAxisSize: MainAxisSize.min, children: [
                        // Text('Powered By', style: textTheme.bodySmall?.copyWith(color: Colors.grey)),
                        Image.asset(Images.dtb, height: 30)
                      ])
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
                          // Recipient Info with phone number display when no account
                          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text("To", style: textTheme.bodySmall),
                            const SizedBox(height: 2),
                            Text(widget.recipientName, style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500)),
                            if (widget.paymentType == 'bank' && widget.bankName.isNotEmpty)
                              Text(widget.bankName, style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant))
                          ]),
                          // Amount (Right Aligned)
                          Text("Ksh ${widget.amount}", style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold))
                        ])),
                    const SizedBox(height: 48), // More spacing before MPIN

                    // --- MPIN Input Section ---
                    Center(
                        child: Text(hasMpin ? "Enter 4-Digit MPIN" : "Set 4-Digit MPIN", style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold))),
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
                            if (hasMpin) {
                              _submitPin(value);
                            } else {
                              // If setting new MPIN, move focus to confirm field
                              _confirmPinFocusNode.requestFocus();
                            }
                          },
                          beforeTextPaste: (text) {
                            return false;
                          },
                        ),
                      ),
                    ),

                    if (!hasMpin) ...[
                      const SizedBox(height: 16),
                      Center(child: Text("Confirm 4-Digit MPIN", style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold))),
                      const SizedBox(height: 8),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: Device.width(context) * 0.1),
                        child: PinCodeTextField(
                          appContext: context,
                          length: 4,
                          // 4 digit PIN
                          controller: _confirmPinController,
                          focusNode: _confirmPinFocusNode,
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
                            setState(() {});
                          },
                          onCompleted: (value) {
                            // Check if PINs match when confirm PIN is completed
                            if (_pinController.text == _confirmPinController.text) {
                              _walletBloc.add(UpdateMpinEvent(newMpin: _pinController.text, confirmMpin: _confirmPinController.text));
                            } else {
                              // Show error message
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("PINs don't match. Please try again.")),
                              );
                              // Clear fields to try again
                              _pinController.clear();
                              _confirmPinController.clear();
                              _pinFocusNode.requestFocus();
                            }
                          },
                          beforeTextPaste: (text) {
                            return false;
                          },
                        ),
                      ),
                    ]
                  ])),
        ),
        bottomNavigationBar: Padding(
          padding: EdgeInsets.all(16.0),
          child: BlocConsumer<WalletBloc, WalletState>(
              bloc: _walletBloc,
              listener: (context, state) {
                if (state is MpinUpdatedState) {
                  // Update wallet response to set hasMpin to true
                  final walletJson = jsonDecode(Preferences.getString(Keys.wallet));
                  final currentWallet = WalletResponse.fromJson(walletJson);
                  final updatedWallet = WalletResponse(
                      walletId: currentWallet.walletId,
                      name: currentWallet.name,
                      description: currentWallet.description,
                      status: currentWallet.status,
                      currency: currentWallet.currency,
                      availableBalance: currentWallet.availableBalance,
                      currentBalance: currentWallet.currentBalance,
                      accountNumber: currentWallet.accountNumber,
                      hasMpin: true
                  );
                  Preferences.setString(Keys.wallet, jsonEncode(updatedWallet.toJson()));
                  setState(() {
                    hasMpin = true;
                  });
                  _submitPin(_pinController.text);
                }
                if (state is UpdatingMpinErrorState) {
                  GetFolo.dismissSnackBar(context);
                  GetFolo.errorSnackBar(context, content: 'Something went wrong!');
                }
                if (state is TransferSuccessfulState) {
                  GetFolo.dismissSnackBar(context);
                  Get.offAllNamed(
                    AppRouter.paymentStatusPageRoute,
                    parameters: {
                      Keys.transaction_id: state.transferResponse.transactionId,
                      Keys.amount: state.transferResponse.amount?.toString() ?? widget.amount,
                      Keys.currency: GetFolo.wallet().currency,
                    },
                  );
                }
                if (state is TransferFailedState) {
                  GetFolo.dismissSnackBar(context);
                  GetFolo.errorSnackBar(context, content: "Your request could not be completed. This may be due to an incorrect MPIN or a temporary technical issue.");
                }
              },
              builder: (context, state) {
                final isLoading = state is UpdatingMpinState || state is TransferInProgressState;
                return FilledButton(
                    onPressed: isLoading ? () {}: () {
                      if (_currentPin.length == 4) {
                        if (hasMpin) {
                          _submitPin(_currentPin);
                        } else {
                          // If setting new MPIN, check if PINs match
                          if (_pinController.text == _confirmPinController.text) {
                             if (_confirmPinController.text.length == 4) {
                            _walletBloc.add(UpdateMpinEvent(newMpin: _pinController.text, confirmMpin: _confirmPinController.text));
                             } else {
                                GetFolo.errorSnackBar(context, content: "Please enter a 4-digit PIN.");
                             }
                          } else {
                            // Show error message
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("PINs don't match. Please try again.")));
                            // Clear fields to try again
                            _pinController.clear();
                            _confirmPinController.clear();
                            _pinFocusNode.requestFocus();
                          }
                        }
                      }
                    },
                    child: isLoading ? FoloLoader() : Text('Submit'));
              }),
        ));
  }

  // Add helper method to mask phone number
  String _maskPhoneNumber(String phone) {
    if (phone.length < 4) return phone;
    return 'X' * (phone.length - 4) + phone.substring(phone.length - 4);
  }
}
