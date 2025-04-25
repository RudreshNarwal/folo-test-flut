import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:folomoney/reactive/blocs/payment/payment_bloc.dart';
import 'package:intl/intl.dart';

import '../../../config/colors.dart';

class ProfilePaymentHistory extends StatefulWidget {
  const ProfilePaymentHistory({super.key});

  @override
  State<ProfilePaymentHistory> createState() => _ProfilePaymentHistoryState();
}

class _ProfilePaymentHistoryState extends State<ProfilePaymentHistory> {
  @override
  void initState() {
    BlocProvider.of<PaymentBloc>(context).add(GetPaymentHistoryEvent());
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
            appBar: AppBar(leading: BackButton()),
            body: ListView(children: [
              Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Payment Notifications',
                      style: TextStyle(fontSize: 14, color: Color(0xff0F172A), height: 1.75, fontWeight: FontWeight.bold))),
              BlocBuilder<PaymentBloc, PaymentState>(builder: (context, state) {
                if (state is PaymentHistoryReceivedState) {
                  return Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: ListView.separated(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          itemBuilder: (context, index) => ListTile(
                              onTap: () {},
                              leading: _getTransactionStatus(status: state.transactions[index].status),
                              title: Text(state.transactions[index].type,
                                  style:
                                      TextStyle(fontSize: 12, height: 2, color: Color(0xff0F172A), fontWeight: FontWeight.bold)),
                              subtitle: Text(
                                  'Transaction ID: ${state.transactions[index].pkid}  Date: ${DateFormat('yyyy-MM-dd – kk:mm').format(state.transactions[index].createdOn)}',
                                  style: TextStyle(fontSize: 10, height: 1.4, color: Color(0xff475569)))),
                          separatorBuilder: (context, index) => Divider(indent: 24, endIndent: 24, color: Color(0xffF1F5F9)),
                          itemCount: state.transactions.length));
                }
                return Center(child: CircularProgressIndicator());
              })
            ])));
  }

  Widget _getTransactionStatus({required String status}) {
    if (status == 'Successful') {
      return Card(
          margin: EdgeInsets.zero,
          elevation: 0,
          color: Color(0xffF8FAFC),
          child: Container(height: 45, width: 45, child: Icon(Icons.verified_outlined, color: Colors.green)));
    } else if (status == 'Failed') {
      return Card(
          margin: EdgeInsets.zero,
          elevation: 0,
          color: Color(0xfffcf8f9),
          child: Container(height: 45, width: 45, child: Icon(Icons.error_outline, color: Color(0xFF991B32))));
    } else {
      return Card(
          margin: EdgeInsets.zero,
          elevation: 0,
          color: Color(0xfffcfcf8),
          child: Container(height: 45, width: 45, child: Icon(Icons.schedule, color: Color(0xFF998F1B))));
    }
  }
}
