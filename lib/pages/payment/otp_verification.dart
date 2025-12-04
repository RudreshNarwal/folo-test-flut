import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:folomoney/app_router.dart';
import 'package:folomoney/config/images.dart';
import 'package:folomoney/layout/device.dart';
import 'package:folomoney/reactive/blocs/wallet/wallet_bloc.dart';
import 'package:folomoney/utilities/get_folo.dart';
import 'package:folomoney/widgets/loader.dart';
import 'package:get/get.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../../config/keys.dart';

class OtpVerificationPage extends StatefulWidget {
  final String intentId;
  final String transactionId;
  final String transferType;
  final String recipientName;
  final String amount;
  final String originalParams;

  const OtpVerificationPage({
    super.key,
    required this.intentId,
    required this.transactionId,
    required this.transferType,
    required this.recipientName,
    required this.amount,
    required this.originalParams,
  });

  @override
  State<OtpVerificationPage> createState() => _OtpVerificationPageState();
}

class _OtpVerificationPageState extends State<OtpVerificationPage> {
  final TextEditingController _otpController = TextEditingController();
  final FocusNode _otpFocusNode = FocusNode();
  String _currentOtp = '';

  late WalletBloc _walletBloc;

  @override
  void initState() {
    super.initState();
    _walletBloc = BlocProvider.of<WalletBloc>(context);
  }

  @override
  void dispose() {
    _otpController.dispose();
    _otpFocusNode.dispose();
    super.dispose();
  }

  void _submitOtp(String otp) {
    // Backend now handles JWT upgrade and transfer retry internally
    _walletBloc.add(
      VerifyScaAndRetryTransferEvent(
        intentId: widget.intentId,
        otp: otp,
      ),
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
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
          style: TextButton.styleFrom(foregroundColor: colorScheme.onSurface),
        ),
        backgroundColor: theme.scaffoldBackgroundColor,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Folo Wallet', style: textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        GetFolo.wallet().accountNumber ?? '',
                        style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(Images.dtb, height: 30),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: colorScheme.tertiaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('To', style: textTheme.bodySmall),
                        const SizedBox(height: 2),
                        Text(
                          widget.recipientName,
                          style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                    Text(
                      'Ksh ${widget.amount}',
                      style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),
              Center(
                child: Text(
                  'Enter 6-Digit OTP',
                  style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  'Please enter the OTP sent to verify this transaction',
                  style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: Device.width(context) * 0.1),
                child: PinCodeTextField(
                  appContext: context,
                  length: 6,
                  controller: _otpController,
                  focusNode: _otpFocusNode,
                  autoFocus: true,
                  keyboardType: TextInputType.number,
                  animationType: AnimationType.fade,
                  pinTheme: PinTheme(
                    shape: PinCodeFieldShape.box,
                    borderRadius: BorderRadius.circular(12),
                    fieldHeight: 55,
                    fieldWidth: 45,
                    borderWidth: 1.5,
                    activeFillColor: colorScheme.surface,
                    inactiveFillColor: colorScheme.surface,
                    selectedFillColor: colorScheme.surface,
                    activeColor: colorScheme.primary,
                    inactiveColor: colorScheme.outlineVariant,
                    selectedColor: colorScheme.primary,
                  ),
                  cursorColor: colorScheme.primary,
                  animationDuration: const Duration(milliseconds: 200),
                  enableActiveFill: true,
                  onChanged: (value) {
                    setState(() {
                      _currentOtp = value;
                    });
                  },
                  onCompleted: (value) {
                    // _submitOtp(value);
                  },
                  beforeTextPaste: (text) => false,
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: BlocConsumer<WalletBloc, WalletState>(
          bloc: _walletBloc,
          listener: (context, state) {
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
            } else if (state is UpgradingJwtErrorState) {
              GetFolo.dismissSnackBar(context);
              final msg = state.message;
              final isAuth = msg.contains('Authentication credentials were not provided') || msg.contains('401');
              GetFolo.errorSnackBar(
                context,
                content: isAuth
                    ? 'Session expired or missing Authorization. Please sign in again.'
                    : (msg.isNotEmpty ? msg : 'Invalid OTP. Please try again.'),
              );
              if (!isAuth) {
                _otpController.clear();
                _otpFocusNode.requestFocus();
              }
            } else if (state is TransferFailedState) {
              GetFolo.dismissSnackBar(context);
              GetFolo.errorSnackBar(
                context,
                content: state.message.isNotEmpty ? state.message : 'Transaction failed. Please try again.',
              );
            }
          },
          builder: (context, state) {
            final isLoading = state is UpgradingJwtState || state is TransferInProgressState;
            return FilledButton(
              onPressed: isLoading
                  ? () {}
                  : () {
                      if (_currentOtp.length == 6) {
                        _submitOtp(_currentOtp);
                      } else {
                        GetFolo.errorSnackBar(context, content: 'Please enter a 6-digit OTP.');
                      }
                    },
              child: isLoading ? FoloLoader() : const Text('Verify & Submit'),
            );
          },
        ),
      ),
    );
  }
}
