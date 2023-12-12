import 'package:flutter/material.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
            appBar: AppBar(leading: BackButton()),
            body: SingleChildScrollView(
                padding: EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('About Us',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, height: 1.83, color: Color(0xff0F172A))),
                  SizedBox(height: 32),
                  Text('Together, lets rule your financial well-being.'),
                  SizedBox(height: 8),
                  Text(
                      'Folo has one single goal in mind: to help people make great decisions about finances. Our mission to enable you take control of your financial health with solutions that are easy to use, transparent, and unconventionally fun. we focus on bringing innovation toa world dominated by big banks, hidden fees, and old ways of dealing with credit.'),
                  SizedBox(height: 24),
                  Text('Contact Us',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, height: 1.83, color: Color(0xff0F172A))),
                  SizedBox(height: 8),
                  Text('care@folomoney.com')
                ]))));
  }
}
