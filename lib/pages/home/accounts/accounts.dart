import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:folomoney/app_router.dart';
import 'package:folomoney/config/colors.dart';
import 'package:folomoney/reactive/blocs/tu/tu_bloc.dart';
import 'package:get/get.dart';

class AccountsPage extends StatefulWidget {
  const AccountsPage({super.key});

  @override
  State<AccountsPage> createState() => _AccountsPageState();
}

class _AccountsPageState extends State<AccountsPage> {


  @override
  void initState() {
    BlocProvider.of<TuBloc>(context).add(GetCreditScoreEvent());
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(automaticallyImplyLeading: false, elevation: 0, title: Text('My Accounts'), centerTitle: true),
        body: BlocBuilder<TuBloc, TuState>(
            builder: (context, state) {
              if (state is CreditScoreRetrievedState) {
                final data = state.crResponse.tlo_response!;
                final _accountsData = [
                  AccountsArguments(
                      icon: Icons.credit_card, subTitle: 'Amount: Kshs ${data.tol.toInt()}', title: 'Total Outstanding Loans', trailingIcon: Icon(Icons.pending_outlined, color: Colors.yellow, size: 18)),
                  AccountsArguments(
                      icon: Icons.account_balance, subTitle: 'Amount: Kshs ${data.totalPa.toInt()}', title: 'Total Performing Accounts', trailingIcon: Icon(Icons.check_circle_outlined, color: Colors.green, size: 18)),
                  AccountsArguments(
                      icon: Icons.account_balance, subTitle: 'Amount: Kshs ${data.totalNpa.toInt()}', title: 'Total Non-Performing Accounts', trailingIcon: Icon(Icons.error_outline, color: Colors.red, size: 18)),
                ];
                return Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: ListView.separated(
                        itemBuilder: (context, index) =>
                            ListTile(
                                onTap: () {
                                  Get.toNamed(AppRouter.premiumPageRoute);
                                },
                                leading: Card(
                                    elevation: 0,
                                    color: Color(0xffF8FAFC),
                                    child: Container(
                                        height: 45, width: 45, child: Icon(_accountsData[index].icon, color: kPrimaryLight))),
                                title: Text(_accountsData[index].title,
                                    style: TextStyle(
                                        fontSize: 12, height: 2, color: Color(0xff0F172A), fontWeight: FontWeight.bold)),
                                subtitle: Text(_accountsData[index].subTitle,
                                    style: TextStyle(fontSize: 10, height: 1.4, color: Color(0xff475569))),
                                trailing: _accountsData[index].trailingIcon),
                        separatorBuilder: (context, index) => Divider(indent: 24, endIndent: 24, color: Color(0xffF1F5F9)),
                        itemCount: _accountsData.length));
              }

              return Center(child: CircularProgressIndicator());
            }
        ));
  }
}

class AccountsArguments {
  AccountsArguments({required this.icon, required this.subTitle, required this.title, required this.trailingIcon});

  final String title;
  final String subTitle;
  final IconData icon;
  final Widget trailingIcon;
}
