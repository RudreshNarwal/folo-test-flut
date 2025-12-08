import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:folomoney/app_router.dart';
import 'package:folomoney/config/colors.dart';
import 'package:folomoney/layout/shimmer.dart';
import 'package:folomoney/widgets/loader.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

import 'dart:convert';
import 'package:folomoney/utilities/get_folo.dart';

import '../../config/keys.dart';
import '../../reactive/blocs/wallet/wallet_bloc.dart';

// Define enum for payment options (can be outside the class)
enum PaymentOption { dtbBank, mpesa, airtelMoney, pesaLink }

class EnterAmountPage extends StatefulWidget {
  final int? walletId;
  final String? personName;
  final String? phoneNumber;
  final int? beneficiaryId; // For bank transfers
  final String? bankName; // For bank transfers
  final String? paymentType; // 'bank' or 'wallet'

  const EnterAmountPage({
    super.key, 
    this.walletId,
    this.personName,
    this.phoneNumber,
    this.beneficiaryId,
    this.bankName,
    this.paymentType,
  });

  @override
  State<EnterAmountPage> createState() => _EnterAmountPageState();
}

class _EnterAmountPageState extends State<EnterAmountPage> {
  late TextEditingController _amountController;
  final TextEditingController _messageController = TextEditingController();
  PaymentOption? _selectedPaymentOption;
  double _paymentFee = 0.0;
  String? _amountString;
  bool _isLoading = false;
  String _name = "";
  String _phoneNumber = "";
  String _account = "";
  bool _isVerified = false;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(text: _amountString);
    _amountController.addListener(() {
      setState(() {
        _amountString = _amountController.text.isEmpty ? "0" : _amountController.text;
      });
    });
    
    // Set default payment option based on walletId presence or payment type
    if (widget.paymentType == 'bank') {
      _selectedPaymentOption = PaymentOption.pesaLink; // Use PESALINK for bank transfers
    } else {
      _selectedPaymentOption = widget.walletId != null 
          ? PaymentOption.dtbBank 
          : PaymentOption.mpesa;
    }
    
    // Pre-fill data if available or fetch from API if not
    if (widget.personName != null && widget.phoneNumber != null) {
        _name = widget.personName!;
        _phoneNumber = widget.phoneNumber!;
        _isVerified = widget.walletId != null || widget.paymentType == 'bank';
        _isLoading = false;
        if (widget.walletId != null) {
          _account = widget.phoneNumber!;  // Use phone number as account if wallet exists
        } else if (widget.paymentType == 'bank') {
          _account = widget.phoneNumber!;  // Use account number for bank transfers
        }
    } else if (widget.walletId != null) {
      // Only fetch wallet details if we don't have person info but have wallet ID
      context.read<WalletBloc>().add(GetWalletDetailsEvent(walletId: widget.walletId!));
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Access theme data for Material 3 styling
    final theme = Theme.of(context);
    final textTheme = theme.textTheme.copyWith(
      displayLarge: TextStyle(fontSize: 50, fontWeight: FontWeight.bold, color: Colors.black),
      headlineMedium: TextStyle(fontSize: 36, fontWeight: FontWeight.normal, color: Colors.grey[600]),
    );
    final colorScheme = theme.colorScheme.copyWith(
      onSurface: Colors.black,
      onSurfaceVariant: Colors.grey[600],
    );
    
    return BlocListener<WalletBloc, WalletState>(
        listener: (context, state) {
          if (state is WalletDetailsRetrievedState) {
            setState(() {
              _isLoading = false;
              _name = "${state.walletDetails.firstName} ${state.walletDetails.lastName}";
              _phoneNumber = state.walletDetails.accountNumber;
              _isVerified = state.walletDetails.status == 'ACTIVE';
              _account = state.walletDetails.accountNumber;
            });
          } else if (state is RetrievingWalletDetailsState) {
            setState(() {
              _isLoading = true;
            });
          } else if (state is RetrievingWalletDetailsErrorState) {
            setState(() {
              _isLoading = false;
            });
            // Handle error
          } else if (state is TransferSuccessfulState) {
            Get.offAllNamed(
              AppRouter.paymentStatusPageRoute,
              parameters: {
                Keys.transaction_id: state.transferResponse.transactionId,
                Keys.amount: state.transferResponse.amount?.toString() ?? _amountString ?? '0',
                Keys.currency: GetFolo.wallet().currency,
              },
            );
          } else if (state is TransferFailedState) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Transfer failed. Please try again.')),
            );
          } else if (state is ScaChallengeRequiredState) {
            // Wait for bottom sheet to close before navigating to OTP page
            Future.delayed(const Duration(milliseconds: 300), () {
              Get.toNamed(
                AppRouter.otpVerificationPageRoute,
                parameters: {
                  Keys.intentId: state.scaChallenge.intentId,
                  Keys.transaction_id: state.transactionId,
                  Keys.transferType: state.transferType,
                  Keys.originalParams: jsonEncode(state.originalParams),
                  Keys.recipientName: _name,
                  Keys.amount: _amountString ?? '0',
                },
              );
            });
          }
        },
        child: Scaffold(
            appBar: AppBar(
                centerTitle: false,
                surfaceTintColor: Colors.transparent,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => Navigator.pop(context),
                ),
                title: _isLoading
                    ? AppBarTitleShimmer()
                    : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(mainAxisSize: MainAxisSize.min, children: [
                          Text(
                            _name,
                            style: textTheme.titleMedium,
                          ),
                          if (_isVerified) ...[const SizedBox(width: 4), Icon(Icons.verified, color: colorScheme.primary, size: 18)]
                        ]),
                        Text(_phoneNumber, style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant))
                      ]),
                actions: [
                  PopupMenuButton<String>(
                      icon: Icon(Icons.more_vert),
                      onSelected: (String item) {
                        if (item == 'report') {
                          // Handle report action
                        }
                      },
                      itemBuilder: (BuildContext context) => [const PopupMenuItem<String>(value: 'report', child: Text('Report'))])
                ]),
            body: Padding(
                // Add padding around the body content
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                child: Column(children: [
                  // Spacer pushes the amount entry towards the vertical center
                  const Spacer(),

                  // --- Amount Input TextField ---
                  Padding(
                      // Vertical padding around the text field
                      padding: const EdgeInsets.symmetric(vertical: 16.0),
                      // Center the IntrinsicWidth widget
                      child: Center(
                          child: IntrinsicWidth(
                              child: TextField(
                                  controller: _amountController,
                                  // Uncomment when using in your app
                                  autofocus: true,
                                  // Automatically focus the field on load
                                  keyboardType: TextInputType.numberWithOptions(decimal: false),
                                  // Show numeric keyboard (no decimal)
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly // Allow only digits
                                  ],
                                  textAlign: TextAlign.left,
                                  // Align text to the left *within* the TextField itself
                                  style: textTheme.displayLarge?.copyWith(
                                    // Use a large display style
                                    color: colorScheme.onSurface,
                                  ),
                                  decoration: InputDecoration(
                                    border: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    errorBorder: InputBorder.none,
                                    disabledBorder: InputBorder.none,
                                    prefix: Text(
                                      'KES ', // Currency prefix (ensure space if needed)
                                      style: textTheme.headlineMedium?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                      strutStyle: StrutStyle(
                                        fontSize: textTheme.headlineMedium?.fontSize, // Match the font size
                                        height: 1.5, // Provide some line height factor
                                        forceStrutHeight: true, // Ensure strut height is applied
                                      ),
                                    ),
                                    hintText: '0',
                                    hintStyle: textTheme.displayLarge?.copyWith(fontWeight: FontWeight.bold, color: colorScheme.onSurface.withOpacity(0.4)),
                                    contentPadding: EdgeInsets.zero,
                                    isCollapsed: true,
                                  ))))),

                  const SizedBox(height: 24), // Space between amount and message field

                  Center(
                      child: SizedBox(
                          width: 120, // 1. Fixed width
                          child: TextField(
                              controller: _messageController,
                              // Uncomment when using in your app
                              textAlign: TextAlign.center,
                              // 2. Center the input text horizontally
                              keyboardType: TextInputType.multiline,
                              // Allow multi-line input
                              textCapitalization: TextCapitalization.sentences,
                              // maxLines: null, // 3. Allow the field to grow vertically (height)
                              // maxLength: 120, // 4. Set max character length limit
                              inputFormatters: [
                                LengthLimitingTextInputFormatter(120), // Enforce max length reliably
                              ],
                              decoration: InputDecoration(
                                hintText: 'Add note',
                                hintStyle: TextStyle(color: Colors.blue.shade700.withOpacity(0.9)),
                                filled: true,
                                fillColor: Colors.blue.shade50.withOpacity(0.8),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16.0), // Rounded corners
                                  borderSide: BorderSide.none, // No outline border
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16.0),
                                  borderSide: BorderSide.none, // No border when focused
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16.0),
                                  borderSide: BorderSide.none, // No border when enabled
                                ),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                // counterText: "", // Uncomment this line to hide the counter (e.g., "5/120")
                              ),
                              onChanged: (value) {
                                // Optional: Handle text changes
                              }))),

                  const Spacer(),
                  SizedBox(
                      width: double.infinity, // Make button stretch full width
                      child: BlocConsumer<WalletBloc, WalletState>(listener: (context, state) {
                        if (state is WithdrawalFeeReceivedState) {
                          setState(() {
                            _paymentFee = state.feeAmount;
                          });
                          _showPaymentOptionsBottomSheet();
                        }
                      }, builder: (context, state) {
                        return FilledButton.icon(
                            icon: const Icon(Icons.payments), // Payment icon
                            label: state is FetchingWithdrawalFeeState ? FoloLoader() :  const Text('Pay now'),
                            onPressed: () {
                              if (_amountString != null && _amountString!.isNotEmpty && _amountString != "0") {
                                double amount = double.tryParse(_amountString!) ?? 0.0;
                                
                                // For bank transfers, go directly to MPIN page (no fee)
                                if (widget.paymentType == 'bank') {
                                  // Fetch withdrawal fee for PESALINK transfers
                                  context.read<WalletBloc>().add(GetWithdrawalFeeEvent(
                                    amount: amount,
                                    withdrawalType: 'PESALINK',
                                  ));
                                } else {
                                  // For wallet transfers, fetch fee and show bottom sheet
                                  context.read<WalletBloc>().add(GetWithdrawalFeeEvent(amount: amount));
                                }
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter an amount')));
                              }
                            });
                      })),

                  const SizedBox(height: 8)
                ]))));
  }

  void _showPaymentOptionsBottomSheet() {
    // Ensure context is still valid before showing sheet
    if (!mounted) return;
    // Ensure an amount has been entered
    if (_amountController.text.isEmpty || double.tryParse(_amountController.text) == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a valid amount first.")),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.0)),
      ),
      backgroundColor: Colors.white,
      // showDragHandle: true, // Optional: Use built-in drag handle if desired
      builder: (context) {
        bool isProcessingPayment = false;
        
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter sheetSetState) {
            return BlocConsumer<WalletBloc, WalletState>(
              listener: (context, state) {
                if (state is WithdrawalFeeReceivedState) {
                  sheetSetState(() {
                    _paymentFee = state.feeAmount;
                  });
                } else if (state is FetchingWithdrawalFeeErrorState) {
                  sheetSetState(() {
                    _paymentFee = 0.0;
                  });
                } else if (state is TransferInProgressState) {
                  sheetSetState(() {
                    isProcessingPayment = true;
                  });
                } else if (state is TransferSuccessfulState || state is ScaChallengeRequiredState) {
                  // Close the sheet - main listener will handle navigation
                  Navigator.pop(context);
                } else if (state is TransferFailedState) {
                  // Close the sheet - main listener will show error
                  Navigator.pop(context);
                }
              },
              builder: (context, state) {
                return _buildPaymentOptionsSheetContent(context, sheetSetState, _amountController.text, isProcessingPayment);
              },
            );
          },
        );
      },
    );
  }

  // --- End of bottom sheet method ---

  Widget _buildPaymentOptionsSheetContent(BuildContext context, StateSetter sheetSetState, String currentAmount, bool isProcessingPayment) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    // This will be updated based on API response
    bool isLoadingFee = false;
    
    // Check if we're currently loading fee
    final walletState = context.watch<WalletBloc>().state;
    if (walletState is FetchingWithdrawalFeeState) {
      isLoadingFee = true;
    }

    // Helper function nested inside the builder to create styled ListTiles
    Widget buildPaymentOptionTile({
      required PaymentOption value,
      required String title,
      required Widget leadingIcon,
    }) {
      final bool isSelected = _selectedPaymentOption == value; // Check against main state variable

      return ListTile(
        leading: leadingIcon,
        title: Text(title, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal, color: Colors.black)),
        selected: isSelected,
        selectedColor: colorScheme.onPrimaryContainer,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        trailing: isSelected ? Icon(Icons.check_circle, color: colorScheme.primary) : Icon(Icons.radio_button_off),
        onTap: () {
          // Only fetch fee if a different option is selected and not the bank option
          if (_selectedPaymentOption != value) {
            _selectedPaymentOption = value;

            // Fetch fee for non-wallet transfers (M-Pesa, Airtel Money, and PESALINK)
            if (value != PaymentOption.dtbBank) {
              String withdrawalType = '';
              switch (value) {
                case PaymentOption.mpesa:
                  withdrawalType = 'KE_DTB_MPESA';
                  break;
                case PaymentOption.airtelMoney:
                  withdrawalType = 'KE_DTB_AIRTEL';
                  break;
                case PaymentOption.pesaLink:
                  withdrawalType = 'PESALINK';
                  break;
                default:
                  break;
              }
              
              if (withdrawalType.isNotEmpty) {
                // Fetch the fee with the appropriate withdrawal type
                context.read<WalletBloc>().add(GetWithdrawalFeeEvent(
                  amount: double.tryParse(currentAmount) ?? 0.0,
                  withdrawalType: withdrawalType,
                ));
              }

              sheetSetState(() {
                _selectedPaymentOption = value;
              });

              setState(() {
                _selectedPaymentOption = value;
              });
            }
          }
        },
      );
    }

    return Padding(
        padding: EdgeInsets.only(
          top: 8.0, // Space for drag handle area
          left: 16.0,
          right: 16.0,
          bottom: MediaQuery.of(context).padding.bottom + 16.0, // Padding below button + safe area
        ),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Manual Drag Handle (alternative to showDragHandle: true)
          Center(
            child: Container(
              width: 40,
              height: 5,
              decoration: BoxDecoration(
                color: theme.dividerColor.withOpacity(0.5),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Title
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0), // Padding for title
              child: Text(
                widget.paymentType == 'bank' 
                  ? "Select Payment Method" 
                  : "Select ${_name} Account to Top Up", 
                style: textTheme.titleMedium
              )),
          const SizedBox(height: 16),
          Card(
              elevation: 0,
              child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(children: [
                    // Show PESALINK for bank transfers
                    if (widget.paymentType == 'bank') 
                      buildPaymentOptionTile(
                        value: PaymentOption.pesaLink,
                        title: "PesaLink Transfer",
                        leadingIcon: CircleAvatar(
                          backgroundColor: Colors.orange.shade100,
                          child: Text("P", style: TextStyle(color: Colors.orange.shade900, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    // Show wallet and other options for non-bank transfers
                    if (widget.paymentType != 'bank') ...[
                      // Only show DTB Bank option if wallet ID exists
                      if (widget.walletId != null)
                        buildPaymentOptionTile(
                          value: PaymentOption.dtbBank,
                          title: "Folo Wallet",
                          leadingIcon: CircleAvatar(
                            backgroundColor: Colors.blue.shade100,
                            child: Text("F", style: TextStyle(color: kPrimaryLight, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      if (widget.walletId != null)
                        const SizedBox(height: 8),
                      buildPaymentOptionTile(
                        value: PaymentOption.mpesa,
                        title: "M-Pesa",
                        leadingIcon: CircleAvatar(
                          backgroundColor: Colors.green.shade100,
                          child: Text("M", style: TextStyle(color: Colors.green.shade900, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Uncomment if you want to include Airtel Money option
                      // buildPaymentOptionTile(
                      //     value: PaymentOption.airtelMoney,
                      //     title: "Airtel Money",
                      //     leadingIcon: CircleAvatar(
                      //       backgroundColor: Colors.red.shade100,
                      //       child: Text("A", style: TextStyle(color: Colors.red.shade900, fontWeight: FontWeight.bold)),
                      //     ))
                    ],
                  ]))),

          const SizedBox(height: 12),

          // Fee Information with Shimmer when loading
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_selectedPaymentOption == PaymentOption.dtbBank)
                Text("Enjoy free Folo to Folo transfers.", style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant))
              else if (isLoadingFee)
                Shimmer.fromColors(
                    baseColor: Colors.grey.shade300, highlightColor: Colors.grey.shade100, child: Container(width: 200, height: 16, color: Colors.white))
              else
                Text(
                  "Including a KES ${_paymentFee.toStringAsFixed(2)} fee",
                  style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                ),
              const SizedBox(width: 4),
              Icon(
                Icons.info_outline,
                size: 16,
                color: colorScheme.onSurfaceVariant,
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Divider
          const Divider(),
          // Final Action Button
          SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                  icon: isProcessingPayment ? const SizedBox.shrink() : const Icon(Icons.verified_user),
                  label: isProcessingPayment 
                      ? FoloLoader() 
                      : Text('Pay Securely KES ${(double.tryParse(_amountString ?? "0") ?? 0 + _paymentFee).toStringAsFixed(2)}'),
                  onPressed: (_selectedPaymentOption == null || isProcessingPayment)
                      ? null
                      : () {
                          // Determine payment type based on selected payment option
                          String paymentType = widget.paymentType ?? '';
                          if (paymentType.isEmpty) {
                            switch (_selectedPaymentOption) {
                              case PaymentOption.dtbBank:
                                paymentType = 'wallet';
                                break;
                              case PaymentOption.mpesa:
                                paymentType = 'mpesa';
                                break;
                              case PaymentOption.airtelMoney:
                                paymentType = 'airtel';
                                break;
                              case PaymentOption.pesaLink:
                                paymentType = 'bank';
                                break;
                              default:
                                paymentType = '';
                            }
                          }

                          final amountVal = double.tryParse(_amountString ?? '0') ?? 0;

                          if (paymentType == 'bank' && widget.beneficiaryId != null) {
                            context.read<WalletBloc>().add(
                              MakeTransferEvent(
                                transferType: 'bank',
                                beneficiaryId: widget.beneficiaryId,
                                amount: amountVal,
                                description: _messageController.text.isEmpty ? 'Bank transfer' : _messageController.text,
                                reference: 'REF${DateTime.now().millisecondsSinceEpoch}',
                              ),
                            );
                          } else if (paymentType == 'wallet' && widget.walletId != null) {
                            context.read<WalletBloc>().add(
                              MakeTransferEvent(
                                transferType: 'wallet',
                                toWalletId: widget.walletId,
                                amount: amountVal,
                                description: _messageController.text.isEmpty ? 'Wallet transfer' : _messageController.text,
                              ),
                            );
                          } else if (paymentType == 'mpesa' && _phoneNumber.isNotEmpty) {
                            context.read<WalletBloc>().add(
                              MakeTransferEvent(
                                transferType: 'mpesa',
                                amount: amountVal,
                                phoneNumber: _phoneNumber.startsWith('254') ? _phoneNumber : _phoneNumber.startsWith('+254') ? _phoneNumber.replaceAll('+','') : '254$_phoneNumber',
                                contactName: _name,
                                description: _messageController.text.isEmpty ? 'M-Pesa transfer' : _messageController.text,
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Invalid payment selection.')),
                            );
                          }
                        })),
          const SizedBox(height: 8)
        ]));
  }
}
