import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../config/colors.dart';
import '../../../config/lottie.dart';
import '../../../layout/device.dart';
import '../../../app_router.dart';
import '../../../models/topup_status_response.dart';
import '../../../reactive/blocs/wallet/wallet_bloc.dart';

class AddMoneyStatusPage extends StatefulWidget {
  final int paymentId;
  final int walletId;

  const AddMoneyStatusPage({Key? key, required this.paymentId, required this.walletId}) : super(key: key);

  @override
  State<AddMoneyStatusPage> createState() => _AddMoneyStatusPageState();
}

enum TransactionStatus { processing, failed, success, pending }

class _AddMoneyStatusPageState extends State<AddMoneyStatusPage> {
  late TransactionStatus _transactionStatus;
  int _timerSeconds = 20;
  Timer? _timer;
  Timer? _pollingTimer;
  String? rpOrderId;
  late WalletBloc _topUpStatusBloc;
  TopupStatusResponse? _statusResponse;

  @override
  void initState() {
    _initialize();
    super.initState();
  }

  Future<void> _initialize() async {
    _transactionStatus = TransactionStatus.processing;
    _startTimer();

    // Create a private bloc for polling
    _topUpStatusBloc = WalletBloc();

    // Simulating processing -> pending transition after timer completes
    await Future.delayed(Duration(seconds: _timerSeconds));
    if (mounted) {
      setState(() {
        _transactionStatus = TransactionStatus.pending;

        // Do initial status check
        _fetchTopUpStatus();
        // Start polling every 3 seconds
        _startPollingTimer();
      });
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timerSeconds > 0) {
        setState(() {
          _timerSeconds--;
        });
      } else {
        _timer?.cancel();
      }
    });
  }

  void _startPollingTimer() {
    int _count = 0;
    // Cancel any existing polling timer
    _pollingTimer?.cancel();

    // Create a new polling timer that runs every 6 seconds
    _pollingTimer = Timer.periodic(const Duration(seconds: 6), (_) {
      // Only fetch status if we're still in pending state
      if (_transactionStatus == TransactionStatus.pending && _count < 6) {
        _count++;
        _fetchTopUpStatus();
      } else {
        // If we're not in pending state anymore, cancel the timer
        _pollingTimer?.cancel();
      }
    });
  }

  void _fetchTopUpStatus() {
    // Direct event dispatch that doesn't rely on complex timer logic in the bloc
    _topUpStatusBloc.add(GetTopUpStatusEvent(paymentId: widget.paymentId, walletId: widget.walletId));
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pollingTimer?.cancel();
    _topUpStatusBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<WalletBloc, WalletState>(
        bloc: _topUpStatusBloc,
        listener: (context, state) {
          if (state is TopUpStatusReceivedState) {
            final status = state.statusResponse.status;
            setState(() {
              _statusResponse = state.statusResponse;
            });
            if (status == 'SUCCESSFUL') {
              setState(() {
                _transactionStatus = TransactionStatus.success;
              });
              _reRoute();
            } else if (status == 'ERROR_PERM') {
              setState(() {
                _transactionStatus = TransactionStatus.failed;
              });
              _reRoute();
            }
          }
        },
        child: Device(desktopMobileView: true, child: _desktop()));
  }

  Widget _desktop() => SafeArea(
      child: WillPopScope(
          // Wrap with WillPopScope to disable back navigation
          onWillPop: () async => false, // This prevents back button/gesture from working
          child: Scaffold(
              appBar: AppBar(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  automaticallyImplyLeading: false, // Disable automatic back button
                  actions: [
                    // Add cross icon for navigation
                    IconButton(
                        icon: const Icon(Icons.close, color: Colors.black),
                        onPressed: () {
                          if (_transactionStatus == TransactionStatus.processing) {
                            _showCancelConfirmationDialog();
                          } else {
                            Get.offAllNamed(AppRouter.homePageRoute);
                          }
                        })
                  ]),
              body: AnimatedSwitcher(
                duration: const Duration(milliseconds: 600),
                transitionBuilder: (Widget child, Animation<double> animation) {
                  return ScaleTransition(scale: animation, child: child);
                },
                child: _renderBody(),
              ),
              bottomNavigationBar: _renderBottomButtons())));

  Widget? _renderBottomButtons() {
    if (_transactionStatus == TransactionStatus.processing) {
      return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(
              'Processing your transaction. Please wait...',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: (_timerSeconds <= 0) ? null : (20 - _timerSeconds) / 20,
            ),
            const SizedBox(height: 8),
            Text(
              'Time remaining: $_timerSeconds seconds',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            OutlinedButton(
                onPressed: () {
                  // Handle cancel transaction
                  _showCancelConfirmationDialog();
                },
                child: const Text('Cancel Transaction'))
          ]));
    } else if (_transactionStatus == TransactionStatus.pending) {
      return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const SizedBox(height: 16),
            Row(children: [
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
                        // Navigate to transaction history
                        Get.toNamed(AppRouter.addMoneyHistoryPageRoute);
                      },
                      child: const Text('View History')))
            ])
          ]));
    } else if (_transactionStatus == TransactionStatus.success || _transactionStatus == TransactionStatus.failed) {
      return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(children: [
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
                      style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
                      onPressed: () {
                        // Navigate to transaction history
                        Get.toNamed(AppRouter.addMoneyHistoryPageRoute);
                      },
                      child: const Text('View History')))
            ])
          ]));
    }
    return null;
  }

  void _showCancelConfirmationDialog() {
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
              title: const Text('Cancel Transaction?'),
              content: const Text(
                'Are you sure you want to cancel this transaction? The process may still complete if it has been submitted to the payment gateway.',
              ),
              actions: [
                TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      Get.offAllNamed(AppRouter.homePageRoute);
                    },
                    child: const Text('Yes, Cancel')),
                FilledButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: const Text('No, Continue'))
              ]);
        });
  }

  Widget _renderBody() {
    if (_transactionStatus == TransactionStatus.success) {
      return _loadingScreen(
        heading: 'Transaction Successful',
        subHeading: 'Your wallet has been successfully topped up',
        lottie: LottieLocal.success,
        headingColor: Colors.green,
        showInfo: true,
      );
    } else if (_transactionStatus == TransactionStatus.failed) {
      return _loadingScreen(
        heading: 'Transaction Failed!',
        subHeading: 'There was an issue processing your payment. Please try again',
        lottie: LottieLocal.failed,
        headingColor: Colors.red,
        showInfo: true,
      );
    } else if (_transactionStatus == TransactionStatus.pending) {
      return _loadingScreen(
        heading: 'Transaction Pending',
        subHeading: 'Request initiated successfully. We will update payment status once payment is made and confirmed.',
        lottie: LottieLocal.pending,
        headingColor: Colors.orange,
        showInfo: true,
      );
    }
    return _loadingScreen(
      heading: 'Transaction in Progress',
      subHeading: 'This may take a few seconds. Please wait while we process your request.',
      lottie: LottieLocal.processingTransaction,
      timer: _timerSeconds,
    );
  }

  Future<void> _reRoute() async {
    _pollingTimer?.cancel();
    await Future.delayed(const Duration(seconds: 8));
    Get.offNamedUntil(AppRouter.homePageRoute, (route) => route.settings.name == AppRouter.homePageRoute);
  }

  Widget _loadingScreen(
          {required String subHeading,
          required String heading,
          String lottie = LottieLocal.processingTransaction,
          Color headingColor = Colors.black,
          bool showInfo = false,
          int? timer}) =>
      SingleChildScrollView(
          padding: EdgeInsets.all(Device.margin(context)),
          child: Column(children: [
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
            if (timer != null) ...[
              SizedBox(height: Device.column(context)),
              Text('Processing will complete in $timer seconds',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontStyle: FontStyle.italic,
                        color: Colors.grey[600],
                      ),
                  textAlign: TextAlign.center)
            ],
            if (showInfo && _statusResponse != null) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10.0),
                child: _buildTransactionInfoBox(isPending: heading == 'Transaction Pending', isSuccess: heading == 'Transaction Successful'),
              )
            ]
          ]));

  Widget _buildTransactionInfoBox({bool isSuccess = false, bool isPending = false}) {
    return Container(
        margin: const EdgeInsets.symmetric(horizontal: 30),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: kCardBgColor.withOpacity(0.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(children: [
          _buildInfoRow(
            'Amount:',
            _statusResponse == null ? '...' : '${_statusResponse!.currency} ${_statusResponse!.amount.toStringAsFixed(2)}',
            isSuccess || isPending ? kPrimaryLight : Colors.red[700],
          ),
          const SizedBox(height: 12),
          _buildInfoRow('Transaction ID:', _statusResponse == null ? '...' : '${_statusResponse!.topupId}', Colors.black87)
        ]));
  }

  Widget _buildInfoRow(String label, String value, Color? valueColor) {
    return Row(children: [
      Text(
        label,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: Colors.black54,
        ),
      ),
      const SizedBox(width: 8),
      Expanded(child: Text(value, textAlign: TextAlign.right, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: valueColor)))
    ]);
  }
}
