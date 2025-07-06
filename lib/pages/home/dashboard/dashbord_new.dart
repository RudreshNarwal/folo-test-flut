import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:folomoney/app_router.dart';
import 'package:folomoney/config/images.dart';
import 'package:folomoney/layout/device.dart';
import 'package:folomoney/models/cr_response.dart';
import 'package:folomoney/reactive/blocs/tu/tu_bloc.dart';
import 'package:folomoney/reactive/blocs/wallet/wallet_bloc.dart';
import 'package:folomoney/utilities/get_folo.dart';
import 'package:folomoney/widgets/folo_button.dart';
import 'package:folomoney/widgets/loader.dart';
import 'package:geekyants_flutter_gauges/geekyants_flutter_gauges.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

import '../../../config/colors.dart';
import '../../../models/user.dart';
import '../../../reactive/providers/app_provider.dart';
import '../../../utilities/credit_info.dart';
import '../../../utilities/helper.dart';
import '../../../utilities/preferences.dart';
import '../../../widgets/bottom_sheet.dart';
import '../../../reactive/blocs/person/person_bloc.dart';
import '../../../models/recent_person_response.dart';

class DashboardNewPage extends StatefulWidget {
  const DashboardNewPage({super.key});

  @override
  State<DashboardNewPage> createState() => _DashboardNewPageState();
}

class _DashboardNewPageState extends State<DashboardNewPage> with SingleTickerProviderStateMixin {
  static const _creditFactors = ['Outstanding\nLoans', 'Performing\nAccounts', 'Non-Performing\nAccounts'];

  bool hasActiveSubscription = false;
  CrResponse? res;

  Offset offset = Offset.zero;
  late AnimationController _controller;
  late Animation<double> _animation;
  User? _user;
  
  // Make wallet bloc private and local
  late final WalletBloc _walletBloc;
  String? _balance;

  // Keep PersonBloc private and add stored response
  late final PersonBloc _personBloc;
  late List<RecentPersonResponse> _recentPersons;

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        _user = GetFolo.user();
        if (_user!.gender == null || _user!.gender!.isEmpty || _user!.email.isEmpty || _user!.documents.length <= 1) {
          _completeKycSheet();
        }
      } catch (e) {
        print('user Details doesn\'t exist');
      }
    });
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _animation = Tween<double>(begin: 0, end: 400.0).animate(_controller);
    _animation.addListener(() {
      setState(() {});
    });
    _controller.forward();
    _recentPersons = [];
    
    // Create local BLoC instances instead of using provider
    _personBloc = PersonBloc();
    _personBloc.add(FetchRecentPersonsEvent());
    
    _walletBloc = WalletBloc();
    _walletBloc.add(RetrieveWalletEvent());
    
    super.initState();
  }

  @override
  void dispose() {
    _controller.dispose();
    _personBloc.close(); // Close person bloc
    _walletBloc.close(); // Close wallet bloc
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _personBloc),
        BlocProvider.value(value: _walletBloc),
      ],
      child: Scaffold(
        body: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
      Stack(children: [
        Container(
            decoration: BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [
              Color(0xFF007BFF), // Bottom color
              Color(0xFF2E3192) // Top color
            ])),
            child: Center(
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: <Widget>[
              // Profile Picture and Greeting
              Padding(
                  padding: EdgeInsets.all(Device.margin(context)),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    GestureDetector(
                        onTap: () {
                          Get.toNamed(AppRouter.profilePageRoute);
                        },
                        child: Row(children: [
                          CircleAvatar(radius: 22, backgroundImage: AssetImage(Images.profilePicture)),
                          SizedBox(width: Device.margin(context) * 0.5),
                          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('Hello,', style: TextStyle(color: Colors.white, fontSize: 12)),
                            Text('${GetFolo.user().firstName.isEmpty ? 'Guest' : GetFolo.user().firstName}!',
                                style: TextStyle(color: Colors.white, fontSize: 14))
                          ])
                        ])),
                    IconButton(
                        onPressed: () {
                          Get.toNamed(AppRouter.profilePageRoute);
                          // GetFolo.snackBar(context, content: 'Your wallet creation is under review. You\'ll have full access to all features once approved');
                        },
                        icon: Icon(Icons.settings, color: Colors.white))
                  ])),
              SizedBox(height: 27),
              // Available Balance
              Text('Available Balance', style: TextStyle(color: Colors.white, fontSize: 14)),
              BlocBuilder<WalletBloc, WalletState>(
                  bloc: _walletBloc,
                  builder: (context, state) {
                    if (state is WalletRetrievedState) {
                      _balance = state.wallet.availableBalance;
                      return Text('KES ${Helper.displayAmount(_balance)}', style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold));
                    }
                    if (_balance != null) {
                      return Text('KES ${Helper.displayAmount(_balance)}', style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold));
                    }
                    if (state is RetrievingWalletErrorState) {
                      return Text('KES 0.00', style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold));
                    }
                    return FoloLoader();
                  }),
              SizedBox(height: 36),
              Container(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  height: 25,
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.only(topLeft: Radius.circular(40), topRight: Radius.circular(40))))
            ])))
      ]),
      Padding(
          padding: EdgeInsets.symmetric(horizontal: Device.margin(context) * 2),
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
              _buildNavItem(Icons.qr_code_scanner, 'Scan\n& Pay', AppRouter.scanQrPageRoute),
              _buildNavItem(Icons.contacts_outlined, 'To Contact\nor Number', AppRouter.payViaPhoneRoute),
              _buildNavItem(Icons.account_balance, 'To Account\nBank', AppRouter.payToBankRoute),
              _buildNavItem(Icons.payments_outlined, 'Receive\nMoney', AppRouter.receiveMoneyPageRoute)
            ]),
            SizedBox(height: Device.margin(context)),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
              _buildNavItem(Icons.add_circle_outline, 'Add\nMoney', AppRouter.addMoneyPageRoute),
              _buildNavItem(Icons.receipt_long, 'Pay\nBills', null),
              _buildNavItem(Icons.person_pin_outlined, 'Self\nTransfer', null),
              _buildNavItem(Icons.history, 'History', AppRouter.paymentHistoryRoute)
            ])
          ])),
      SizedBox(height: Device.margin(context)),
      _peopleSection(),
      _payBillsSection(),
      SizedBox(height: Device.margin(context) * 2),
      _quickBoostSection(),
      // _creditScoreSection(),
      SizedBox(height: 80)
    ]))));
  }

  Widget _buildNavItem(IconData icon, String label, String? route) {
    return InkWell(
        onTap: () {
          if (_user?.gender == null || _user!.email.isEmpty || _user!.documents.length <= 1) {
            Get.toNamed(AppRouter.signUpPageRoute);
          } else {
            if (route != null) {
              Get.toNamed(route);
            } else {
              GetFolo.snackBar(context, content: 'Full access is on the way! Please allow 24-48 hours for activation');
            }
          }
        },
        child: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
          Icon(icon, color: Color(0xff007BFF), size: 30),
          SizedBox(height: 5),
          Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 10))
        ]));
  }

  Widget _payBillsSection() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(height: Device.margin(context)),
      Padding(
          padding: EdgeInsets.only(left: 16.0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Bills & Airtime', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Text('No bills due. Try again these!', style: TextStyle(fontSize: 12, letterSpacing: 0.4))
          ])),
      SizedBox(height: Device.margin(context)),
      Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
        _billButton(icon: Icons.water_drop_outlined, label: 'Water'),
        _billButton(icon: Icons.electric_bolt_outlined, label: 'Power'),
        _billButton(icon: Icons.wifi, label: 'Airtime'),
        _billButton(icon: Icons.keyboard_arrow_down_sharp, label: 'More')
      ])
    ]);
  }

  Widget _billButton({required IconData icon, required String label}) => InkWell(
        onTap: () {
          GetFolo.snackBar(context, content: 'Full access is on the way! Please allow 24-48 hours for activation');
        },
        child: Column(children: [
          Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(color: kCardBgColor, borderRadius: BorderRadius.circular(15)),
              child: Icon(icon, color: kPrimaryLight, size: 28)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 12))
        ]),
      );

  Widget _peopleSection() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: EdgeInsets.only(left: 16.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text('People', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            SizedBox(width: 8.0),
            Image.asset(Images.kenyaFlag, height: 12)
          ])
        ]),
      ),
      SizedBox(height: Device.margin(context), width: double.infinity),

      // Use BlocBuilder to manage person states
      BlocBuilder<PersonBloc, PersonState>(
        bloc: _personBloc,
        builder: (context, state) {
          if (state is FetchingRecentPersonsState) {
            // Show loading state
            return Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: kPrimaryLight),
                ),
              ),
            );
          } else if (state is RecentPersonsFetchedState) {
            // Store fetched persons in class variable
            if(_recentPersons.isEmpty || _recentPersons.length != state.persons.length) {
              _recentPersons = state.persons;
            }

            if (_recentPersons.isNotEmpty) {
              // Define max visible contacts and determine if we need "More" button
              const int maxVisibleContacts = 7; // Show max 7 contacts in the grid
              final bool shouldShowMoreButton = _recentPersons.length > maxVisibleContacts;
              final int displayCount = shouldShowMoreButton ? maxVisibleContacts : _recentPersons.length;

              return GridView.count(
                padding: EdgeInsets.symmetric(horizontal: 8),
                physics: NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                crossAxisCount: 4,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                children: [
                  // Only show the first maxVisibleContacts persons if we have more
                  ..._recentPersons.take(displayCount).map((person) => _buildPerson(
                      name: person.name,
                      onTap: () {
                        // Navigate to person history page instead of pay via phone
                        Get.toNamed(AppRouter.personHistoryRoute, parameters: {'personName': person.name, 'phoneNumber': person.phoneNumber});
                      })),

                  // Show "More" button only if needed
                  if (shouldShowMoreButton)
                    _buildMoreButton(onTap: () {
                      // Navigate to a screen showing all contacts
                      Get.toNamed(AppRouter.payViaPhoneRoute);
                    }),
                ],
              );
            }
            return Padding(padding: EdgeInsets.only(left: 16.0), child: Text('People you\'ve recently paid will show up here.'));
          } else if (state is FetchingRecentPersonsErrorState) {
            // Show error state
            return Padding(
              padding: EdgeInsets.only(left: 16.0),
              child: Text('Could not load recent contacts. Please try again later.'),
            );
          } else {
            // Initial state
            return Padding(padding: EdgeInsets.only(left: 16.0), child: Text('People you\'ve recently paid will show up here.'));
          }
        },
      ),
    ]);
  }

  Widget _buildPerson({required String name, String? imagePath, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(children: [
        CircleAvatar(
            radius: 23,
            backgroundColor: imagePath == null ? _getAvatarColor(Helper.getInitials(name)) : null,
            backgroundImage: imagePath != null ? AssetImage(imagePath) : null,
            child: imagePath == null
                ? Text(Helper.getInitials(name ?? ''), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white))
                : null),
        const SizedBox(height: 8),
        Text(name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFF3C4043), letterSpacing: 0.1), textAlign: TextAlign.center)
      ]),
    );
  }

  Color _getAvatarColor(String initials) {
    if (initials.isEmpty) return Colors.grey.shade400;

    // Vibrant colors for Gen Z appeal
    final colors = [
      const Color(0xFF6200EA), // Deep Purple
      const Color(0xFF2962FF), // Blue
      const Color(0xFF00B8D4), // Cyan
      const Color(0xFF00C853), // Green
      const Color(0xFFFFD600), // Yellow
      const Color(0xFFFF6D00), // Orange
      const Color(0xFFDD2C00), // Deep Orange
      const Color(0xFFC51162), // Pink
    ];

    final hash = initials.codeUnits.fold(0, (prev, curr) => prev + curr);
    return colors[hash % colors.length];
  }

  Widget _buildMoreButton({VoidCallback? onTap}) {
    return Column(children: [
      GestureDetector(
          onTap: onTap,
          child: Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white, border: Border.all(color: const Color(0xFF70709A), width: 1)),
              child: const Icon(Icons.expand_more, size: 23, color: Color(0xFF3C4043)))),
      const SizedBox(height: 8),
      const Text('More', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFF3C4043), letterSpacing: 0.1), textAlign: TextAlign.center)
    ]);
  }

  Widget _quickBoostSection() => GestureDetector(
      onTap: () {
        // context.read<AppProvider>().selectedNavigationRailIndex = 1;
        Get.toNamed(AppRouter.loanPageRoute);
      },
      child: Padding(padding: EdgeInsets.all(Device.margin(context)), child: Image.asset(Images.quickBoost)));

  Widget _creditScoreSection() => Padding(
      padding: EdgeInsets.all(Device.margin(context) * 0.65),
      child: Card(
          child: ListTile(
              onTap: () {
                context.read<AppProvider>().selectedNavigationRailIndex = 2;
              },
              leading: Icon(Icons.speed, size: 30),
              title: Text('Check your credit score'),
              subtitle: Text('Improve you chance of getting loan'),
              trailing: Icon(Icons.arrow_forward_ios_sharp, size: 15))));

  Widget _linearGauge() => LinearGauge(
      gaugeOrientation: GaugeOrientation.horizontal,
      animationDuration: 600,
      enableGaugeAnimation: true,
      start: 0,
      end: 1000,
      linearGaugeBoxDecoration: const LinearGaugeBoxDecoration(
          thickness: 8,
          linearGradient: LinearGradient(colors: [
            Color(0xFF7D1416),
            Color(0xFFD6312D),
            Color(0xFFE0492F),
            Color(0xFFF75F2B),
            Color(0xFFCEC10A),
            Color(0xFCF3F257),
            Color(0xFF2778CD),
            Color(0xFF27A2CD),
            Color(0xFF1F8E3C),
            Color(0xFF138430)
          ])),
      pointers: [
        Pointer(
            value: getCreditDetails(res?.gradeResponse?.grade ?? 'YY').score.toDouble(),
            shape: PointerShape.triangle,
            height: 12,
            width: 15,
            color: Colors.black.withOpacity(0.33),
            labelStyle: const TextStyle(color: Colors.grey, fontSize: 12),
            pointerPosition: PointerPosition.top)
      ],
      extendLinearGauge: 2,
      customLabels: const [
        CustomRulerLabel(text: "0", value: 0),
        CustomRulerLabel(text: "150", value: 150),
        CustomRulerLabel(text: "300", value: 300),
        CustomRulerLabel(text: "500", value: 500),
        CustomRulerLabel(text: "700", value: 700),
        CustomRulerLabel(text: "860", value: 860),
        CustomRulerLabel(text: "999", value: 999)
      ],
      rulers: RulerStyle(
          inverseRulers: false,
          rulerPosition: RulerPosition.bottom,
          labelOffset: 2,
          rulersOffset: 2,
          primaryRulersHeight: 2,
          secondaryRulersHeight: 2,
          textStyle: TextStyle(color: Colors.grey, fontSize: 12)));

  Widget _creditFactorsCard() {
    return Padding(
        padding: EdgeInsets.only(top: 24, bottom: 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text('Personal Credit Accounts', style: TextStyle(height: 1.45, fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xff0F172A)))),
          Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text('Factors that effect your credit score limits',
                  style: TextStyle(height: 1.83, fontWeight: FontWeight.normal, fontSize: 11, color: Color(0xff475569)))),
          if (hasActiveSubscription)
            Column(
                children: List.generate(_creditFactors.length, (index) {
              final data = res?.tlo_response;
              final _accountsData = [
                AccountsArguments(
                    icon: Icons.credit_card,
                    subTitle: data?.tol == null ? 'Amount: --' : 'Amount: Kshs ${data?.tol.toInt()}',
                    title: 'Total Outstanding Loans',
                    trailingIcon: Icon(Icons.pending_outlined, color: Colors.yellow, size: 18)),
                AccountsArguments(
                    icon: Icons.account_balance,
                    subTitle: data?.tol == null ? 'Amount: --' : 'Amount: Kshs ${data?.totalPa.toInt()}',
                    title: 'Total Performing Accounts',
                    trailingIcon: Icon(Icons.check_circle_outlined, color: Colors.green, size: 18)),
                AccountsArguments(
                    icon: Icons.account_balance,
                    subTitle: data?.tol == null ? 'Amount: --' : 'Amount: Kshs ${data?.totalNpa.toInt()}',
                    title: 'Total Non-Performing Accounts',
                    trailingIcon: Icon(Icons.error_outline, color: Colors.red, size: 18)),
              ];
              return ListTile(
                  leading: Card(
                      elevation: 0,
                      color: Color(0xffF8FAFC),
                      child: Container(height: 45, width: 45, child: Icon(_accountsData[index].icon, color: kPrimaryLight))),
                  title: Text(_accountsData[index].title, style: TextStyle(fontSize: 12, height: 2, color: Color(0xff0F172A), fontWeight: FontWeight.bold)),
                  subtitle: Text(_accountsData[index].subTitle, style: TextStyle(fontSize: 11, height: 1.4, color: Color(0xff475569))),
                  trailing: _accountsData[index].trailingIcon);
            }))
          else
            SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                child: Row(
                    children: List.generate(
                        _creditFactors.length,
                        (index) => Card(
                            elevation: 0,
                            color: Color(0xffFFF6E7),
                            child: Container(
                                padding: EdgeInsets.all(12),
                                width: Device.column(context) * 2.4,
                                height: Device.column(context) * 1.9,
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Icon(Icons.lock_outline, color: Color(0xffE9AF40)),
                                  SizedBox(height: 8),
                                  Text(
                                    _creditFactors[index],
                                    style: TextStyle(fontSize: 11, color: Color(0xff0F172A), height: 1.45),
                                  )
                                ])))))),
          if (!hasActiveSubscription)
            Container(
                padding: EdgeInsets.symmetric(horizontal: 16),
                width: double.infinity,
                child: FoloElevatedButtonWithIconAndGradient(
                    onPressed: () {
                      Get.toNamed(AppRouter.youngCreditPageRoute);
                    },
                    label: Text('VIEW YOUR REPORT'),
                    icon: Icon(Icons.arrow_back_rounded, size: 18)))
        ]));
  }

  Future<void> _completeKycSheet() => foloBottomSheet(context,
      isDismissible: true,
      barrierColor: Color(0xCB151313),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Image.asset(Images.money, height: 200),
        SizedBox(height: Device.margin(context)),
        Text('Get a Quick Boost', style: TextStyle(height: 1.45, fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xff0F172A))),
        Padding(
            padding: EdgeInsets.symmetric(horizontal: Device.margin(context)),
            child: Text("Complete your KYC for instant access",
                style: TextStyle(height: 1.83, fontWeight: FontWeight.normal, fontSize: 13, color: Color(0xff94A3B8)), textAlign: TextAlign.center)),
        Container(
            padding: EdgeInsets.all(Device.margin(context)),
            width: double.infinity,
            child: FilledButton(
                onPressed: () async {
                  Get.toNamed(AppRouter.signUpPageRoute);
                },
                child: const Text('Proceed')))
      ]));
}

class AccountsArguments {
  AccountsArguments({required this.icon, required this.subTitle, required this.title, required this.trailingIcon});

  final String title;
  final String subTitle;
  final IconData icon;
  final Widget trailingIcon;
}
