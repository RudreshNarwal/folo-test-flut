import 'package:flutter/material.dart';

class NoInternetScreen extends StatelessWidget {
  const NoInternetScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
        onWillPop: () async => false,
        child: Scaffold(
            body: SafeArea(
                child: Center(
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Image.network(
                  'https://w7.pngwing.com/pngs/454/308/png-transparent-technology-no-wifi-wireless-internet-connection-disconnected-disconnect-azure-illustration-set.png')),
          const SizedBox(height: 80),
          const Text('No Internet Connection', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18)),
          const SizedBox(height: 20),
          const Text('No internet connection found. Check your \n connection or try again!',
              textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w400, fontSize: 14)),
          const SizedBox(height: 50)
        ])))));
  }
}
