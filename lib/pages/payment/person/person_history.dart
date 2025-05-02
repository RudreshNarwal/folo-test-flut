import 'package:flutter/material.dart';
import 'package:folomoney/config/colors.dart';
import 'package:folomoney/layout/device.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:folomoney/layout/shimmer.dart';
import 'package:folomoney/models/contact_wallet_response.dart';
import 'package:folomoney/reactive/blocs/person/person_bloc.dart';
import 'package:get/get.dart';
import 'package:folomoney/app_router.dart';
import 'package:folomoney/config/keys.dart';

class PersonHistoryPage extends StatefulWidget {
  final String personName;
  final String phoneNumber;
  
  const PersonHistoryPage({
    super.key, 
    required this.personName,
    required this.phoneNumber,
  });

  @override
  State<PersonHistoryPage> createState() => _PersonHistoryPageState();
}

class _PersonHistoryPageState extends State<PersonHistoryPage> with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  List<PersonTransaction> _transactions = [];
  bool _isLoading = false;
  late AnimationController _animationController;
  late PersonBloc _personBloc;
  bool _isContactVerified = false;
  String? _walletId;
  
  @override
  void initState() {
    super.initState();
    
    // Setup animation controller
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    
    // Initialize person bloc
    _personBloc = BlocProvider.of<PersonBloc>(context);
    
    // Format phone number: remove '+' and any spaces or non-numeric characters
    final cleanedPhoneNumber = widget.phoneNumber
        .replaceAll('+', '')     // Remove plus sign
        .replaceAll(' ', '')     // Remove spaces
        .replaceAll(RegExp(r'[^0-9]'), '');  // Remove any other non-numeric chars
    
    // Check if the contact has a wallet
    _personBloc.add(CheckContactWalletEvent(
      phoneNumber: cleanedPhoneNumber,
      name: widget.personName,
    ));
    
    // Load transaction history
    _loadTransactions();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  // Load transaction history for this person
  Future<void> _loadTransactions() async {
    setState(() {
      _isLoading = true;
    });

    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 800));

    // Mock data based on the provided image
    final transactions = [
      PersonTransaction(
        amount: "200",
        isIncoming: true,
        timestamp: DateTime.now().subtract(const Duration(days: 2)),
        isSuccessful: true,
        personName: widget.personName,
        phoneNumber: widget.phoneNumber,
      ),
      PersonTransaction(
        amount: "150",
        isIncoming: false,
        timestamp: DateTime.now().subtract(const Duration(days: 2, hours: 3)),
        isSuccessful: true,
        personName: widget.personName,
        phoneNumber: widget.phoneNumber,
      ),
      PersonTransaction(
        amount: "200",
        isIncoming: false,
        timestamp: DateTime.now().subtract(const Duration(days: 1)),
        isSuccessful: false,
        personName: widget.personName,
        phoneNumber: widget.phoneNumber,
      ),
      PersonTransaction(
        amount: "20000",
        isIncoming: true,
        timestamp: DateTime.now().subtract(const Duration(hours: 5)),
        isSuccessful: true,
        personName: widget.personName,
        phoneNumber: widget.phoneNumber,
      ),
    ];

    // Sort transactions by date (newest first)
    transactions.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    setState(() {
      _transactions = transactions;
      _isLoading = false;
    });

    // Scroll to bottom after loading
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _navigateToPaymentScreen() {
    if (_walletId != null && _walletId!.isNotEmpty) {
      // Navigate to payment screen with wallet ID
      Get.toNamed(AppRouter.enterAmountPageRoute, parameters: {
        Keys.walletId: _walletId!,
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This contact doesn\'t have a Folo wallet yet'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _navigateToAmountScreen() {
    if (_walletId != null && _walletId!.isNotEmpty) {
      // Navigate to amount screen with wallet ID
      Get.toNamed(AppRouter.enterAmountPageRoute, parameters: {
        Keys.walletId: _walletId!,
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This contact doesn\'t have a Folo wallet yet'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return BlocListener<PersonBloc, PersonState>(
      bloc: _personBloc,
      listener: (context, state) {
        if (state is ContactWalletCheckedState) {
          setState(() {
            _isContactVerified = state.response.hasWallet;
            _walletId = state.response.walletId;
          });
        } else if (state is CheckingContactWalletErrorState) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error checking contact: ${state.error}'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: Colors.grey.shade50,
        appBar: AppBar(
          centerTitle: false,
          title: BlocBuilder<PersonBloc, PersonState>(
            bloc: _personBloc,
            builder: (context, state) {
              if (state is CheckingContactWalletState) {
                return const AppBarTitleShimmer();
              } else {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(widget.personName, style: textTheme.titleMedium),
                        if (_isContactVerified) ...[
                          const SizedBox(width: 4),
                          Icon(Icons.verified, color: colorScheme.primary, size: 18)
                        ],
                      ],
                    ),
                    Text(
                      widget.phoneNumber,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                );
              }
            },
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.more_vert, size: 20),
              tooltip: 'More options',
              onPressed: () {
                // Options menu implementation
              },
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              // Transaction history list
              Expanded(
                child: _isLoading
                  ? Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: kPrimaryLight,
                      ),
                    )
                  : _transactions.isEmpty
                    ? _buildEmptyState(theme)
                    : _buildTransactionsList(theme),
              ),
              
              // Action buttons
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 5,
                      offset: const Offset(0, -1),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _navigateToPaymentScreen,
                        icon: const Icon(Icons.payment, size: 18),
                        label: const Text('Pay now'),
                        style: FilledButton.styleFrom(
                          backgroundColor: kPrimaryLight,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _navigateToAmountScreen,
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Enter amount'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: kPrimaryLight,
                          side: BorderSide(color: kPrimaryLight),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    
    return Center(
      child: Padding(
        padding: EdgeInsets.all(Device.margin(context)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Image or icon
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: kPrimaryLight.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.swap_horiz_rounded,
                size: 60,
                color: kPrimaryLight,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No transactions yet',
              style: textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                'You haven\'t sent or received money with ${widget.personName} yet. Make your first transaction!',
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              icon: const Icon(Icons.add, size: 18),
              onPressed: _navigateToPaymentScreen,
              label: const Text('SEND MONEY'),
              style: FilledButton.styleFrom(
                backgroundColor: kPrimaryLight,
                minimumSize: const Size(200, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionsList(ThemeData theme) {
    final dateGroups = <String, List<PersonTransaction>>{};
    
    // Group transactions by date
    for (final transaction in _transactions) {
      final date = _getDateHeader(transaction.timestamp);
      if (!dateGroups.containsKey(date)) {
        dateGroups[date] = [];
      }
      dateGroups[date]!.add(transaction);
    }
    
    // Sort date keys
    final sortedDates = dateGroups.keys.toList()
      ..sort((a, b) {
        // Special case for "Today" and "Yesterday"
        if (a == "Today") return 1;
        if (b == "Today") return -1;
        if (a == "Yesterday") return 1;
        if (b == "Yesterday") return -1;
        
        // Otherwise compare date strings
        return a.compareTo(b);
      });
    
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      itemCount: sortedDates.length,
      itemBuilder: (context, dateIndex) {
        final date = sortedDates[dateIndex];
        final transactions = dateGroups[date]!;
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Date header
            Center(
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 16),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  date,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.grey.shade700,
                  ),
                ),
              ),
            ),
            
            // Transactions for this date
            ...transactions.map((transaction) => _buildTransactionBubble(transaction, theme)),
          ],
        );
      },
    );
  }

  String _getDateHeader(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final transactionDate = DateTime(date.year, date.month, date.day);

    if (transactionDate == today) {
      return 'Today';
    } else if (transactionDate == yesterday) {
      return 'Yesterday';
    } else {
      return '${date.day} ${_getMonthName(date.month)}';
    }
  }

  String _getMonthName(int month) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return months[month - 1];
  }

  Widget _buildTransactionBubble(PersonTransaction transaction, ThemeData theme) {
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    
    // Determine bubble style based on incoming/outgoing
    final isIncoming = transaction.isIncoming;
    final bubbleColor = isIncoming 
        ? Colors.grey.shade200
        : Colors.blue.shade50;
    final alignment = isIncoming
        ? CrossAxisAlignment.start
        : CrossAxisAlignment.end;
    final statusIcon = transaction.isSuccessful
        ? Icon(Icons.check_circle, size: 16, color: kStatusCompletedColor)
        : Icon(Icons.error, size: 16, color: kStatusFailedColor);
    
    return Align(
      alignment: isIncoming ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: alignment,
          children: [
            Text(
              isIncoming ? 'Payment to You' : 'Payment to ${widget.personName}',
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Ksh${transaction.amount}',
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Paid at ${transaction.timestamp.day} ${_getMonthShortName(transaction.timestamp.month)}',
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 4),
                statusIcon,
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  String _getMonthShortName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month - 1];
  }
}

// Model for person-to-person transaction
class PersonTransaction {
  final String amount;
  final bool isIncoming;
  final DateTime timestamp;
  final bool isSuccessful;
  final String personName;
  final String phoneNumber;

  PersonTransaction({
    required this.amount,
    required this.isIncoming,
    required this.timestamp,
    required this.isSuccessful,
    required this.personName,
    required this.phoneNumber,
  });

  String get formattedDate {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final transactionDate = DateTime(
        timestamp.year, timestamp.month, timestamp.day);

    if (transactionDate == today) {
      return _formatTime(timestamp);
    } else if (transactionDate == yesterday) {
      return 'Yesterday, ${_formatTime(timestamp)}';
    } else {
      return '${timestamp.day} ${_getMonthName(timestamp.month)}, ${_formatTime(timestamp)}';
    }
  }

  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'pm' : 'am';
    final hour12 = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$hour12:$minute $period';
  }

  String _getMonthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month - 1];
  }
}
