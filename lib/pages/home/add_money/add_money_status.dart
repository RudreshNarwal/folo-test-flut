import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

import '../../../../../config/lottie.dart';
import '../../../../../layout/device.dart';
import '../../../app_router.dart';

class AddMoneyStatusPage extends StatefulWidget {
  const AddMoneyStatusPage({Key? key}) : super(key: key);

  @override
  State<AddMoneyStatusPage> createState() => _AddMoneyStatusPageState();
}

enum TransactionStatus { processing, failed, success, pending }

class _AddMoneyStatusPageState extends State<AddMoneyStatusPage> {
  late TransactionStatus _transactionStatus;
  String? rpOrderId;

  @override
  void initState() {
    _initialize();
    super.initState();
  }

  Future<void> _initialize() async {
    _transactionStatus = TransactionStatus.processing;
    await Future.delayed(const Duration(seconds: 2));
    // _p2pBlocContext.add(AddAmountEvent(data: {Keys.amount: widget.amount, Keys.productId: widget.productId}));
  }

  @override
  Widget build(BuildContext context) {
    return Device(desktopMobileView: true, child: _desktop());
  }

  Widget _desktop() => SafeArea(
          child: Scaffold(
              body: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 600),
                  transitionBuilder: (Widget child, Animation<double> animation) {
                    return ScaleTransition(scale: animation, child: child);
                  },
                  child: _renderBody())));

  Widget _renderBody() {
    if (_transactionStatus == TransactionStatus.success) {
      return const LoadingScreen(
          heading: 'Transaction Successful',
          subHeading: 'Congratulations!!',
          lottie: LottieLocal.success,
          headingColor: Colors.green);
    } else if (_transactionStatus == TransactionStatus.failed) {
      return const LoadingScreen(
          heading: 'Transaction Failed!',
          subHeading: 'Don’t worry. Amount will not be deducted.',
          lottie: LottieLocal.failed,
          headingColor: Colors.red);
    } else if (_transactionStatus == TransactionStatus.pending) {
      return const LoadingScreen(
          heading: 'Transaction Pending!',
          subHeading: 'We will Update the status in 1-2 business working hours',
          lottie: LottieLocal.failed,
          headingColor: Colors.red);
    }
    return const LoadingScreen(
        heading: 'Transaction in Progress',
        subHeading: 'This may take a few seconds.',
        lottie: LottieLocal.processingTransaction);
  }

  Future<void> _reRoute({required String status}) async {
    setState(() {
      _transactionStatus = status == 'Sucess' ? TransactionStatus.success : TransactionStatus.failed;
    });
    await Future.delayed(const Duration(seconds: 4));
    Get.offNamedUntil(AppRouter.homePageRoute, (route) => route.settings.name == AppRouter.homePageRoute);
  }

}

class LoadingScreen extends StatelessWidget {
  const LoadingScreen(
      {Key? key,
        required this.subHeading,
        required this.heading,
        this.lottie = LottieLocal.processingTransaction,
        this.headingColor = Colors.black, this.bottomNavigationBar})
      : super(key: key);
  final String heading;
  final String subHeading;
  final String lottie;
  final Color headingColor;
  final Widget? bottomNavigationBar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: SingleChildScrollView(
            padding: EdgeInsets.all(Device.margin(context)),
            child: Column(children: [
              SizedBox(height: Device.column(context), width: double.infinity),
              Device.isDesktop(context) ? Lottie.asset(lottie, height: 300) : Lottie.asset(lottie),
              SizedBox(height: Device.column(context)),
              Text(heading, style: Theme.of(context).textTheme.headline5?.copyWith(color: headingColor)),
              SizedBox(height: Device.margin(context)),
              Text(subHeading, style: Theme.of(context).textTheme.caption?.copyWith(color: Colors.grey), textAlign: TextAlign.center)
            ])),
        // bottomNavigationBar: bottomNavigationBar ??
        //     Column(mainAxisSize: MainAxisSize.min, children: [
        //       Text('Brought to you by', style: Theme.of(context).textTheme.overline?.copyWith(color: kUnoDarkGrey)),
        //       SizedBox(height: Device.margin(context) * 0.5),
        //       Image.asset(Images.logo, height: 20, filterQuality: FilterQuality.high),
        //       SizedBox(height: Device.margin(context) * 1.5)
        //     ])
        );
  }
}
