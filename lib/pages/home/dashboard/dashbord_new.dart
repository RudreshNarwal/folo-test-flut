import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:folomoney/app_router.dart';
import 'package:folomoney/config/images.dart';
import 'package:folomoney/layout/device.dart';
import 'package:folomoney/reactive/blocs/wallet/wallet_bloc.dart';
import 'package:folomoney/utilities/get_folo.dart';
import 'package:folomoney/widgets/loader.dart';
import 'package:get/get.dart';

import '../../../config/colors.dart';
import '../../../models/user.dart';
import '../../../utilities/helper.dart';
import '../../../widgets/bottom_sheet.dart';
import '../../../reactive/blocs/person/person_bloc.dart';
import '../../../models/recent_person_response.dart';

class DashboardNewPage extends StatefulWidget {
  const DashboardNewPage({super.key});

  @override
  State<DashboardNewPage> createState() => _DashboardNewPageState();
}

class _DashboardNewPageState extends State<DashboardNewPage>
    with SingleTickerProviderStateMixin {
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
        if (_user!.gender == null ||
            _user!.gender!.isEmpty ||
            _user!.email.isEmpty ||
            _user!.documents.length <= 1) {
          _completeKycSheet();
        }
      } catch (e) {
        print('user Details doesn\'t exist');
      }
    });
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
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
            backgroundColor: const Color(0xffF2F8FF), // Light background
            body: SingleChildScrollView(
                child: Padding(
              padding: EdgeInsets.all(Device.margin(context)),
              child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header (Profile & Greeting)
                    _buildHeader(),

                    SizedBox(height: 20),

                    // Primary Balance Card
                    _buildPrimaryBalanceCard(),

                    SizedBox(height: 32),

                    // Quick Actions (Tonal Buttons)
                    _buildQuickActions(),

                    SizedBox(height: 32),

                    _peopleSection(),

                    SizedBox(height: 24),

                    _payBillsSection(),

                    SizedBox(height: 32),

                    _quickBoostSection(),

                    SizedBox(height: 80)
                  ]),
            ))));
  }

  Widget _buildHeader() {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      GestureDetector(
          onTap: () {
            Get.toNamed(AppRouter.profilePageRoute);
          },
          child: Row(children: [
            CircleAvatar(
                radius: 22, backgroundImage: AssetImage(Images.profilePicture)),
            SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Hello,',
                  style: TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 13,
                      fontWeight: FontWeight.w500)),
              Text(
                  '${GetFolo.user().firstName.isEmpty ? 'Guest' : GetFolo.user().firstName}!',
                  style: TextStyle(
                      color: Color(0xFF0F172A),
                      fontSize: 18,
                      fontWeight: FontWeight.bold))
            ])
          ])),
      Container(
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.grey.withOpacity(0.1)),
        ),
        child: IconButton(
            onPressed: () {
              Get.toNamed(AppRouter.profilePageRoute);
            },
            icon: Icon(Icons.settings_outlined,
                color: Color(0xFF0F172A), size: 22)),
      )
    ]);
  }

  Widget _buildPrimaryBalanceCard() {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          // Layered shadows for depth (MD3 elevation level 2)
          BoxShadow(
            color: colorScheme.shadow.withOpacity(0.08),
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
          BoxShadow(
            color: colorScheme.shadow.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.account_balance_wallet_outlined,
                      color: colorScheme.onPrimaryContainer,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Primary Account',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.more_horiz,
                  color: colorScheme.onSurfaceVariant,
                  size: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          // Balance label
          Text(
            'Available Balance',
            style: textTheme.labelLarge?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 6),
          // Balance amount
          BlocBuilder<WalletBloc, WalletState>(
              bloc: _walletBloc,
              builder: (context, state) {
                if (state is WalletRetrievedState) {
                  _balance = state.wallet.availableBalance;
                  return Text(
                    'KES ${Helper.displayAmount(_balance)}',
                    style: textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onSurface,
                      letterSpacing: -0.5,
                    ),
                  );
                }
                if (_balance != null) {
                  return Text(
                    'KES ${Helper.displayAmount(_balance)}',
                    style: textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onSurface,
                      letterSpacing: -0.5,
                    ),
                  );
                }
                if (state is RetrievingWalletErrorState) {
                  return Text(
                    'KES 0.00',
                    style: textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onSurface,
                      letterSpacing: -0.5,
                    ),
                  );
                }
                return SizedBox(
                    height: 36,
                    child: FoloLoader(color: colorScheme.primary));
              }),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      children: [
        Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _buildNavItem(Icons.qr_code_scanner_rounded, 'Scan & Pay',
                  AppRouter.scanQrPageRoute, Color(0xFF6200EA)), // Deep Purple
              _buildNavItem(Icons.contacts_rounded, 'To Contact',
                  AppRouter.payViaPhoneRoute, Color(0xFF00C853)), // Green
              _buildNavItem(Icons.account_balance_rounded, 'To Bank',
                  AppRouter.payToBankRoute, Color(0xFF2962FF)), // Blue
              _buildNavItem(Icons.arrow_downward_rounded, 'Receive',
                  AppRouter.receiveMoneyPageRoute, Color(0xFF00B8D4)), // Cyan
            ]),
        SizedBox(height: 24),
        Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _buildNavItem(Icons.add_circle_rounded, 'Add Money',
                  AppRouter.addMoneyPageRoute, Color(0xFFFF6D00)), // Orange
              _buildNavItem(Icons.receipt_long_rounded, 'Pay Bills', null,
                  Color(0xFFFFD600)), // Amber
              _buildNavItem(Icons.person_rounded, 'Self', null,
                  Color(0xFFC51162)), // Pink
              _buildNavItem(
                  Icons.history_rounded,
                  'History',
                  AppRouter.paymentHistoryRoute,
                  Color(0xFF607D8B)), // Blue Grey
            ])
      ],
    );
  }

  Widget _buildNavItem(
      IconData icon, String label, String? route, Color color) {
    return InkWell(
        onTap: () {
          if (_user?.gender == null ||
              _user!.email.isEmpty ||
              _user!.documents.length <= 1) {
            AppRouter.navigateToSignup();
          } else {
            if (route != null) {
              Get.toNamed(route);
            } else {
              GetFolo.snackBar(context,
                  content:
                      'Full access is on the way! Please allow 24-48 hours for activation');
            }
          }
        },
        child: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1), // Tonal background
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          SizedBox(height: 8),
          Text(label,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF0F172A)))
        ]));
  }

  Widget _payBillsSection() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.0),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Bills & Airtime',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A))),
            SizedBox(height: 4),
            Text('No bills due. Try again these!',
                style: TextStyle(fontSize: 13, color: Color(0xFF64748B)))
          ])),
      SizedBox(height: 16),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        _billButton(
            icon: Icons.water_drop_rounded, label: 'Water', color: Colors.blue),
        _billButton(
            icon: Icons.electric_bolt_rounded,
            label: 'Power',
            color: Colors.orange),
        _billButton(
            icon: Icons.wifi_rounded, label: 'Airtime', color: Colors.green),
        _billButton(
            icon: Icons.grid_view_rounded, label: 'More', color: Colors.grey)
      ])
    ]);
  }

  Widget _billButton(
          {required IconData icon,
          required String label,
          required Color color}) =>
      InkWell(
        onTap: () {
          GetFolo.snackBar(context,
              content:
                  'Full access is on the way! Please allow 24-48 hours for activation');
        },
        child: Column(children: [
          Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200)),
              child: Icon(icon, color: color, size: 24)),
          const SizedBox(height: 8),
          Text(label,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF0F172A)))
        ]),
      );

  Widget _peopleSection() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: EdgeInsets.symmetric(horizontal: 4.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text('People',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A))),
            SizedBox(width: 8.0),
            Image.asset(Images.kenyaFlag, height: 16)
          ])
        ]),
      ),
      SizedBox(height: 16, width: double.infinity),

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
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: kPrimaryLight),
                ),
              ),
            );
          } else if (state is RecentPersonsFetchedState) {
            // Store fetched persons in class variable
            if (_recentPersons.isEmpty ||
                _recentPersons.length != state.persons.length) {
              _recentPersons = state.persons;
            }

            if (_recentPersons.isNotEmpty) {
              // Define max visible contacts and determine if we need "More" button
              const int maxVisibleContacts =
                  7; // Show max 7 contacts in the grid
              final bool shouldShowMoreButton =
                  _recentPersons.length > maxVisibleContacts;
              final int displayCount = shouldShowMoreButton
                  ? maxVisibleContacts
                  : _recentPersons.length;

              return GridView.count(
                padding: EdgeInsets.symmetric(horizontal: 4),
                physics: NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                crossAxisCount: 4,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                children: [
                  // Only show the first maxVisibleContacts persons if we have more
                  ..._recentPersons
                      .take(displayCount)
                      .map((person) => _buildPerson(
                          name: person.name,
                          onTap: () {
                            // Navigate to person history page instead of pay via phone
                            Get.toNamed(AppRouter.personHistoryRoute,
                                parameters: {
                                  'personName': person.name,
                                  'phoneNumber': person.phoneNumber
                                });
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
            return Padding(
                padding: EdgeInsets.only(left: 4.0),
                child: Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200)),
                  child: Row(
                    children: [
                      Icon(Icons.history, color: Colors.grey),
                      SizedBox(width: 12),
                      Expanded(
                          child: Text(
                              'People you\'ve recently paid will show up here.',
                              style: TextStyle(color: Colors.grey.shade600))),
                    ],
                  ),
                ));
          } else if (state is FetchingRecentPersonsErrorState) {
            // Show error state
            return Padding(
              padding: EdgeInsets.only(left: 4.0),
              child: Text(
                  'Could not load recent contacts. Please try again later.'),
            );
          } else {
            // Initial state
            return Padding(
                padding: EdgeInsets.only(left: 4.0),
                child: Text('People you\'ve recently paid will show up here.'));
          }
        },
      ),
    ]);
  }

  Widget _buildPerson(
      {required String name, String? imagePath, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(children: [
        CircleAvatar(
            radius: 26, // Slightly larger
            backgroundColor: imagePath == null
                ? _getAvatarColor(Helper.getInitials(name))
                : null,
            backgroundImage: imagePath != null ? AssetImage(imagePath) : null,
            child: imagePath == null
                ? Text(Helper.getInitials(name),
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color:
                            Colors.white)) // Fixed dead_null_aware_expression
                : null),
        const SizedBox(height: 8),
        Text(name,
            style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF3C4043),
                letterSpacing: 0.1),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis)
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
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(color: const Color(0xFFE2E8F0), width: 1)),
              child: const Icon(Icons.arrow_forward,
                  size: 24, color: Color(0xFF64748B)))),
      const SizedBox(height: 8),
      const Text('More',
          style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF3C4043)),
          textAlign: TextAlign.center)
    ]);
  }

  Widget _quickBoostSection() => GestureDetector(
      onTap: () {
        // context.read<AppProvider>().selectedNavigationRailIndex = 1;
        Get.toNamed(AppRouter.loanPageRoute);
      },
      child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 4),
          child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(Images.quickBoost))));

  Future<void> _completeKycSheet() => foloBottomSheet(context,
      isDismissible: true,
      barrierColor: Color(0xCB151313),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Image.asset(Images.money, height: 200),
        SizedBox(height: Device.margin(context)),
        Text('Get a Quick Boost',
            style: TextStyle(
                height: 1.45,
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Color(0xff0F172A))),
        Padding(
            padding: EdgeInsets.symmetric(horizontal: Device.margin(context)),
            child: Text("Complete your KYC for instant access",
                style: TextStyle(
                    height: 1.83,
                    fontWeight: FontWeight.normal,
                    fontSize: 13,
                    color: Color(0xff94A3B8)),
                textAlign: TextAlign.center)),
        Container(
            padding: EdgeInsets.all(Device.margin(context)),
            width: double.infinity,
            child: FilledButton(
                onPressed: () async {
                  AppRouter.navigateToSignup();
                },
                child: const Text('Proceed')))
      ]));
}
