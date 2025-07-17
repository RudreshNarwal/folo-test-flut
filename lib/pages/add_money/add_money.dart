import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:folomoney/app_router.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';

import '../../../config/keys.dart';
import '../../../layout/device.dart';
import '../../../reactive/blocs/wallet/wallet_bloc.dart';
import '../../../utilities/get_folo.dart';
import '../../../widgets/loader.dart';

class AddMoneyPage extends StatefulWidget {
  const AddMoneyPage({super.key});

  @override
  State<AddMoneyPage> createState() => _AddMoneyPageState();
}

class _AddMoneyPageState extends State<AddMoneyPage> {
  final GlobalKey<FormBuilderState> _formKey = GlobalKey<FormBuilderState>();
  final ValueNotifier<String?> _amountNotifier = ValueNotifier(null);
  int? walletId;
  final FocusNode _amountFocusNode = FocusNode();
  late WalletBloc _walletBloc;
  String? _availableBalance;

  @override
  void initState() {
    super.initState();
    _walletBloc = BlocProvider.of<WalletBloc>(context);
    // Dispatch the event to retrieve wallet information when the page loads
    _walletBloc.add(RetrieveWalletEvent());

    // Set initial focus on amount field
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _amountFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _amountFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(child: Scaffold(appBar: _appbar(), body: _body()));
  }

  PreferredSizeWidget _appbar() => AppBar(leading: BackButton(), title: Text('Add Money'), actions: [
        PopupMenuButton<String>(
            icon: Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'history') {
                Get.toNamed(AppRouter.addMoneyHistoryPageRoute);
                // Handle support action
                // For example: Navigate to support page or show support dialog
              }
            },
            itemBuilder: (context) => [
                  PopupMenuItem<String>(
                      value: 'history',
                      child: Row(children: [Icon(Icons.history, color: Theme.of(context).colorScheme.primary), SizedBox(width: 8), Text('History')])),
                  PopupMenuItem<String>(
                      value: 'support',
                      child: Row(children: [Icon(Icons.support_agent, color: Theme.of(context).colorScheme.primary), SizedBox(width: 8), Text('Support')]))
                ])
      ]);

  Widget _body() => Column(children: [
        Expanded(
            child: SingleChildScrollView(
                padding: EdgeInsets.all(Device.margin(context)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  // Enhanced wallet balance card
                  BlocConsumer<WalletBloc, WalletState>(
                    bloc: _walletBloc,
                    listener: (context, state) {
                      if (state is WalletRetrievedState) {
                        _availableBalance = state.wallet.availableBalance;
                      }
                    },
                    builder: (context, state) {
                      return Card(
                          elevation: 2,
                          margin: EdgeInsets.symmetric(vertical: Device.margin(context)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                              padding: EdgeInsets.all(Device.margin(context)),
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Row(
                                  children: [
                                    Icon(Icons.account_balance_wallet, color: Theme.of(context).colorScheme.primary),
                                    SizedBox(width: 8),
                                    Text('Current Balance', style: Theme.of(context).textTheme.bodyMedium),
                                    Spacer(),
                                    // Refresh button
                                    if (!(state is RetrievingWalletState))
                                      IconButton(
                                        icon: Icon(Icons.refresh, size: 20),
                                        onPressed: () {
                                          context.read<WalletBloc>().add(RetrieveWalletEvent());
                                        },
                                        tooltip: 'Refresh balance',
                                      ),
                                  ],
                                ),
                                SizedBox(height: 8),

                                // Balance display with improved states
                                if (state is RetrievingWalletState)
                                  Row(
                                    children: [
                                      SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).colorScheme.primary),
                                        ),
                                      ),
                                      SizedBox(width: 12),
                                      Text('Loading balance...', style: Theme.of(context).textTheme.bodyMedium),
                                    ],
                                  )
                                else if (state is WalletRetrievedState || _availableBalance!=null)
                                  Text(
                                    'Ksh ${_availableBalance}',
                                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                          fontWeight: FontWeight.w500,
                                        ),
                                  )
                                else if (state is RetrievingWalletErrorState)
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Unable to load balance',
                                        style: TextStyle(color: Colors.red),
                                      ),
                                      TextButton(
                                          onPressed: () {
                                            context.read<WalletBloc>().add(RetrieveWalletEvent());
                                          },
                                          child: Text('Try Again'))
                                    ],
                                  )
                                else
                                  Text('Ksh 0', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w500))
                              ])));
                    },
                  ),

                  SizedBox(height: Device.column(context)),

                  // Form with amount input
                  FormBuilder(
                      key: _formKey,
                      autovalidateMode: AutovalidateMode.disabled,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Amount to Add', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w500)),
                        SizedBox(height: 8),
                        FormBuilderTextField(
                            name: Keys.amount,
                            decoration: InputDecoration(
                              labelText: 'Enter Amount',
                              prefixIcon: Icon(Icons.payments_outlined),
                              hintText: 'Min: Ksh 10, Max: Ksh 100,000',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            keyboardType: TextInputType.number,
                            validator: FormBuilderValidators.compose([
                              FormBuilderValidators.required(errorText: 'Please enter an amount'),
                              FormBuilderValidators.numeric(errorText: 'Amount must be a number'),
                              FormBuilderValidators.min(10, errorText: 'Minimum amount is Ksh 10'),
                              FormBuilderValidators.max(100000, errorText: 'Maximum amount is Ksh 100,000'),
                            ]),
                            onChanged: (value) {
                              _amountNotifier.value = value;
                            }),

                        SizedBox(height: 24),

                        // Quick Amounts section with improved styling
                        Text('Quick Amounts', style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w500)),
                        SizedBox(height: 12),

                        // Use theme-styled chip widgets
                        SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(children: [
                              _buildAmountChip(context, '500'),
                              SizedBox(width: 8),
                              _buildAmountChip(context, '1,000'),
                              SizedBox(width: 8),
                              _buildAmountChip(context, '2,000'),
                              SizedBox(width: 8),
                              _buildAmountChip(context, '5,000'),
                              SizedBox(width: 8),
                              _buildAmountChip(context, '10,000'),
                              SizedBox(width: 8)
                            ]))
                      ]))
                ]))),

        // Persistent footer with FilledButton
        ValueListenableBuilder<String?>(
            valueListenable: _amountNotifier,
            builder: (context, amountValue, child) {
              bool isButtonEnabled =
                  amountValue != null && int.tryParse(amountValue.replaceAll(',', '')) != null && int.parse(amountValue.replaceAll(',', '')) >= 10;

              final formattedAmount = amountValue != null && amountValue.isNotEmpty
                  ? int.tryParse(amountValue.replaceAll(',', '')) != null
                      ? 'Ksh ${int.parse(amountValue.replaceAll(',', '')).toStringAsFixed(0)}'
                      : 'Ksh 0'
                  : 'Ksh 0';

              return Container(
                  padding: EdgeInsets.all(Device.margin(context)),
                  width: double.infinity,
                  child: BlocConsumer<WalletBloc, WalletState>(listener: (context, state) {
                    if (state is WalletRetrievedState) {
                      walletId = state.wallet.walletId;
                    }
                    if (state is MoneyAddedState) {
                      if(mounted){
                      GetFolo.successSnackBar(context, content: state.topUpResponse.message);
                      Get.toNamed(AppRouter.addMoneyStatusPageRoute,
                          parameters: {Keys.walletId: walletId.toString(), Keys.paymentId: state.topUpResponse.transaction.paymentId.toString()});
                      }
                    } else if (state is AddingMoneyErrorState) {
                     if(mounted){
                       GetFolo.errorSnackBar(context, content: state.message);
                     }
                    }
                  }, builder: (context, state) {
                    final bool isProcessing = state is AddingMoneyState;

                    return FilledButton(
                        onPressed: (isButtonEnabled && !isProcessing)
                            ? () {
                                // Parse the amount properly handling comma separators
                                final parsedAmount = double.tryParse(amountValue.replaceAll(',', ''));
                                if (parsedAmount != null) {
                                  // Create the payload and dispatch the event
                                  final Map<String, dynamic> payload = {"amount": parsedAmount, "currency": "KES", "description": "Wallet Top-Up"};

                                  // Dispatch the AddMoneyEvent with the payload
                                  context.read<WalletBloc>().add(AddMoneyEvent(data: payload));
                                }
                              }
                            : () {
                                // Only show validation errors if not in loading state
                                if (!isProcessing) {
                                  // Show error in snackbar when validation fails
                                  if (amountValue == null || amountValue.isEmpty) {
                                    GetFolo.errorSnackBar(context, content: 'Please enter an amount');
                                  } else if (int.tryParse(amountValue.replaceAll(',', '')) == null) {
                                    GetFolo.errorSnackBar(context, content: 'Please enter a valid amount');
                                  } else if (int.parse(amountValue.replaceAll(',', '')) < 10) {
                                    GetFolo.errorSnackBar(context, content: 'Minimum amount is Ksh 10');
                                  } else if (int.parse(amountValue.replaceAll(',', '')) > 100000) {
                                    GetFolo.errorSnackBar(context, content: 'Maximum amount is Ksh 100,000');
                                  } else if (walletId == null) {
                                    GetFolo.errorSnackBar(context, content: 'Retrieving your current balance. Please wait briefly');
                                  }
                                }
                              },
                        style: Theme.of(context).filledButtonTheme.style,
                        child: isProcessing
                            ? FoloLoader(color: Colors.white, size: 24.0)
                            : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                                Icon(Icons.add_circle_outline),
                                SizedBox(width: 8),
                                Text(
                                    isButtonEnabled
                                        ? 'Add $formattedAmount'
                                        : amountValue == null || amountValue.isEmpty
                                            ? 'Enter an Amount'
                                            : 'Add $formattedAmount',
                                    style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.bold, color: Colors.white))
                              ]));
                  }));
            })
      ]);

  // Custom chip widget using theme styling
  Widget _buildAmountChip(BuildContext context, String amount) {
    return InkWell(
        onTap: () {
          // Set the amount in the form field and notifier
          final cleanAmount = amount.replaceAll(',', '');
          _formKey.currentState?.fields[Keys.amount]?.didChange(cleanAmount);
          _amountNotifier.value = cleanAmount;

          // Set focus back to amount field after selection
          _amountFocusNode.requestFocus();
        },
        borderRadius: BorderRadius.circular(8),
        child: Ink(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceVariant,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Text('Ksh $amount',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w500, color: Theme.of(context).colorScheme.onSurfaceVariant)))));
  }
}
