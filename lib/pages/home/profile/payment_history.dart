import 'package:flutter/material.dart';

import '../../../config/colors.dart';

class PaymentHistory extends StatefulWidget {
  const PaymentHistory({super.key});

  @override
  State<PaymentHistory> createState() => _PaymentHistoryState();
}

class _PaymentHistoryState extends State<PaymentHistory> {
  static final _paymentHistoryData = {
    'Membership purchase for 30 days successful: 1':
        'Transaction ID: 12323-233445-1 Receipt Number: RFU34IONV Date: 2023-07-15 Time: 19:11:12',
    'Membership purchase for 30 days successful: 2':
        'Transaction ID: 12323-233445-1 Receipt Number: RFU34IONV Date: 2023-07-15 Time: 19:11:12',
    'Membership purchase for 30 days successful: 3':
        'Transaction ID: 12323-233445-1 Receipt Number: RFU34IONV Date: 2023-07-15 Time: 19:11:12',
  };

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
      appBar: AppBar(leading: BackButton()),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
              padding: EdgeInsets.all(16),
              child: Text('Payment Notifications',
                  style: TextStyle(fontSize: 14, color: Color(0xff0F172A), height: 1.75, fontWeight: FontWeight.bold))),
          Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: ListView.separated(
                shrinkWrap: true,
                  itemBuilder: (context, index) => ListTile(
                      onTap: () {},
                      leading: Card(
                          elevation: 0,
                          color: Color(0xffF8FAFC),
                          child: Container(height: 45, width: 45, child: Icon(Icons.credit_card, color: kPrimaryLight))),
                      title: Text(_paymentHistoryData.keys.elementAt(index),
                          style: TextStyle(fontSize: 12, height: 2, color: Color(0xff0F172A), fontWeight: FontWeight.bold)),
                      subtitle: Text(_paymentHistoryData.values.elementAt(index),
                          style: TextStyle(fontSize: 10, height: 1.4, color: Color(0xff475569)))),
                  separatorBuilder: (context, index) => Divider(indent: 24, endIndent: 24, color: Color(0xffF1F5F9)),
                  itemCount: _paymentHistoryData.length)),
        ],
      ),
    ));
  }
}
