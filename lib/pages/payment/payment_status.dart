import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../config/colors.dart';
import '../../../config/keys.dart';
import '../../../config/lottie.dart';
import '../../../layout/device.dart';
import '../../../app_router.dart';
import '../../../models/transaction_status_response.dart';
import '../../../reactive/blocs/wallet/wallet_bloc.dart';

class PaymentStatusPage extends StatefulWidget {
  final String transactionId;
  final String? amount;
  final String? currency;

  const PaymentStatusPage({
    Key? key,
    required this.transactionId,
    this.amount,
    this.currency,
  }) : super(key: key);

  @override
  State<PaymentStatusPage> createState() => _PaymentStatusPageState();
}

enum TransactionStatus { processing, failed, success, pending, timedOut }

class _PaymentStatusPageState extends State<PaymentStatusPage> {
  late TransactionStatus _transactionStatus;
  Timer? _pollingTimer;
  late WalletBloc _walletBloc;
  TransactionDetails? _transactionDetails;
  int _pollingSeconds = 0;

  @override
  void initState() {
    _initialize();
    super.initState();
  }

  Future<void> _initialize() async {
    _transactionStatus = TransactionStatus.processing;
    _walletBloc = WalletBloc();
    // Do initial status check
    _fetchTransactionStatus();
    // Start polling every 5 seconds
    _startPollingTimer();
  }

  void _startPollingTimer() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      _pollingSeconds += 5;
      if (_pollingSeconds >= 50) {
        _pollingTimer?.cancel();
        setState(() {
          _transactionStatus = TransactionStatus.timedOut;
        });
        return;
      }

      if (_transactionStatus == TransactionStatus.processing || _transactionStatus == TransactionStatus.pending) {
        _fetchTransactionStatus();
      } else {
        _pollingTimer?.cancel();
      }
    });
  }

  void _fetchTransactionStatus() {
    _walletBloc.add(GetTransactionStatusEvent(transactionId: widget.transactionId));
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _walletBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<WalletBloc, WalletState>(
      bloc: _walletBloc,
      listener: (context, state) {
        if (state is TransactionStatusReceivedState) {
          final status = state.statusResponse.data?.status;
          setState(() {
            _transactionDetails = state.statusResponse.data;
          });
          if (status == 'SUCCESSFUL') {
            setState(() {
              _transactionStatus = TransactionStatus.success;
            });
            _reRoute();
          } else if (status == 'FAILED' || status == 'ERROR_PERM') {
            setState(() {
              _transactionStatus = TransactionStatus.failed;
            });
            _reRoute();
          } else if (status == 'PENDING') {
            setState(() {
              _transactionStatus = TransactionStatus.pending;
            });
          }
        } else if (state is GettingTransactionStatusErrorState) {
          // Keep polling even if one request fails
        }
      },
      child: Device(desktopMobileView: true, child: _desktop()),
    );
  }

  Widget _desktop() => SafeArea(
        child: WillPopScope(
          onWillPop: () async => false,
          child: Scaffold(
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              automaticallyImplyLeading: false,
              actions: [
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.black),
                  onPressed: () => Get.offAllNamed(AppRouter.homePageRoute),
                )
              ],
            ),
            body: AnimatedSwitcher(
              duration: const Duration(milliseconds: 600),
              transitionBuilder: (Widget child, Animation<double> animation) {
                return ScaleTransition(scale: animation, child: child);
              },
              child: _renderBody(),
            ),
            bottomNavigationBar: _renderBottomButtons(),
          ),
        ),
      );

  Widget? _renderBottomButtons() {
    if (_transactionStatus == TransactionStatus.processing) {
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Verifying transaction status. Please wait...',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const LinearProgressIndicator(),
          ],
        ),
      );
    }
    
    if (_transactionStatus == TransactionStatus.success || _transactionStatus == TransactionStatus.failed || _transactionStatus == TransactionStatus.pending) {
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                onPressed: () => Get.offAllNamed(AppRouter.homePageRoute),
                child: const Text('Go to Home'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                onPressed: () {
                  Get.toNamed(AppRouter.paymentHistoryRoute);
                },
                child: const Text('View History'),
              ),
            ),
          ],
        ),
      );
    }
    return null;
  }

  Widget _renderBody() {
    switch (_transactionStatus) {
      case TransactionStatus.success:
        return _statusScreen(
          heading: 'Transaction Successful',
          subHeading: 'Your payment was completed successfully.',
          lottie: LottieLocal.success,
          headingColor: Colors.green,
          showInfo: true,
        );
      case TransactionStatus.failed:
        return _statusScreen(
          heading: 'Transaction Failed!',
          subHeading: _transactionDetails?.errorInfo?[Keys.errorMessage] as String? ?? 'There was an issue processing your payment. Please try again.',
          lottie: LottieLocal.failed,
          headingColor: Colors.red,
          showInfo: true,
        );
      case TransactionStatus.pending:
        return _statusScreen(
          heading: 'Transaction Pending',
          subHeading: 'Your transaction is being processed. We will notify you once completed.',
          lottie: LottieLocal.pending,
          headingColor: Colors.orange,
          showInfo: true,
        );
      case TransactionStatus.timedOut:
        return _statusScreen(
          heading: 'Transaction Timed Out',
          subHeading: 'We are still processing your request. The status will be updated in 10-15 minutes, and we will notify you once it is complete.',
          lottie: LottieLocal.pending,
          headingColor: Colors.blueGrey,
          showInfo: true,
        );
      default: // Processing
        return _statusScreen(
          heading: 'Transaction in Progress',
          subHeading: 'This may take a few moments. Please wait while we confirm the transaction status.',
          lottie: LottieLocal.processingTransaction,
        );
    }
  }

  Future<void> _reRoute() async {
    _pollingTimer?.cancel();
    await Future.delayed(const Duration(seconds: 8));
    if (mounted) {
      Get.offNamedUntil(AppRouter.homePageRoute, (route) => false);
    }
  }

  Widget _statusScreen({
    required String subHeading,
    required String heading,
    String lottie = LottieLocal.processingTransaction,
    Color headingColor = Colors.black,
    bool showInfo = false,
  }) =>
      SingleChildScrollView(
        padding: EdgeInsets.all(Device.margin(context)),
        child: Column(
          children: [
            SizedBox(height: Device.column(context) * .5, width: double.infinity),
            Device.isDesktop(context) ? Lottie.asset(lottie, height: 300) : Lottie.asset(lottie),
            SizedBox(height: Device.column(context) * .5),
            Text(
              heading,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: headingColor,
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: Device.margin(context)),
            Text(
              subHeading,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            if (showInfo)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24.0),
                child: _buildTransactionInfoBox(),
              )
          ],
        ),
      );

  Widget _buildTransactionInfoBox() {
    final amountToShow = _transactionDetails?.amount ?? widget.amount;
    final currencyToShow = _transactionDetails?.currency ?? widget.currency ?? '';
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 30),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: kCardBgColor.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          if (amountToShow != null) ...[
            _buildInfoRow(
              'Amount:',
              '$currencyToShow ${double.tryParse(amountToShow)?.toStringAsFixed(2) ?? amountToShow}',
              _transactionStatus == TransactionStatus.success ? kPrimaryLight : (_transactionStatus == TransactionStatus.failed ? Colors.red[700] : Colors.black87),
            ),
            const SizedBox(height: 12),
          ],
          _buildInfoRow('Transaction ID:', widget.transactionId, Colors.black87),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, Color? valueColor) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.black54,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: valueColor),
          ),
        ),
      ],
    );
  }
} 