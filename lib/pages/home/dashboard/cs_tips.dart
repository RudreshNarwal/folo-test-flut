import 'package:flutter/material.dart';
import 'package:folomoney/layout/device.dart';

import '../../../config/icons.dart';

class CsTips extends StatefulWidget {
  const CsTips({super.key});

  @override
  State<CsTips> createState() => _CsTipsState();
}

class _CsTipsState extends State<CsTips> {
  static const Map<String, dynamic> _content = {
    'Pay your credit card bills & loans repayments before due dates':
        'Consistency of timely payment & credit card bills & repayments the most important factor to impact your Credit Score',
    'Reduce utilization of credit card limits':
        'While you may be paying back your credit card bills on time, high uses of credit cards still indicates too kuch dependence on available credit line & possible lack of inflow of your own funds',
    'Don’t apply for loans & credit cards with multiple banks':
        'When you apply for any credit card or loan with a financial institution, that financial institution fetches your credit history & score from one or more Credit bureaus.',
    'Obtain your credit report regularly & check for errors':
        'While you think you have a good credit history, in rare cases there may be certain errors in your credit history reported by your lenders to Credit Bureaus.'
  };

  static const _icons = [LocalIcons.dueOnTime, LocalIcons.walletReduce, LocalIcons.receiptTime, LocalIcons.obtainReport];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
            appBar: AppBar(leading: BackButton()),
            body: SingleChildScrollView(
                padding: EdgeInsets.all(Device.margin(context)),
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Credit score improvement tips', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  SizedBox(height: Device.margin(context)*2),
                  ...List.generate(
                      _content.length,
                      (index) => Column(
                        children: [
                          ListTile(
                              title: Text(_content.keys.elementAt(index), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                              subtitle: Text(_content.values.elementAt(index), style: TextStyle(fontSize: 12)),
                              trailing: Image.asset(_icons.elementAt(index), height: 60, width: 60)),
                          Divider(endIndent: 16, indent: 16)
                        ],
                      ))
                ]))));
  }
}
