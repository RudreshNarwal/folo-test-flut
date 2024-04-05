import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../config/lottie.dart';
import '../layout/device.dart';

class WorkInProgress extends StatelessWidget {
  const WorkInProgress({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
          padding: EdgeInsets.all(Device.margin(context)),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text('Get Rewards!...coming soon', style: Theme.of(context).textTheme.headlineMedium),
            SizedBox(height: Device.margin(context) * 2),
            Padding(padding: EdgeInsets.all(Device.margin(context)), child: Lottie.asset(LottieLocal.workInProgress, height: 500))
          ])),
    );
  }
}
