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
import 'package:folomoney/models/person_history_response.dart';
import 'package:folomoney/services/person_service.dart';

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
  List<TransactionHistory> _transactions = [];
  bool _isLoading = false;
  late AnimationController _animationController;
  
  // Create local BLoC instances
  late final PersonBloc _walletBloc;
  late final PersonBloc _historyBloc;
  
  bool _isContactVerified = false;
  String? _walletId;
  String _myWalletId = "wallet_123"; // Replace with actual wallet ID from user data
  
  @override
  void initState() {
    super.initState();
    
    // Setup animation controller
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    
    // Initialize local BLoC instances with the same service as the global ones
    _walletBloc = PersonBloc();
    _historyBloc = PersonBloc();

    // Format phone number: remove '+' and any spaces or non-numeric characters
    final cleanedPhoneNumber = widget.phoneNumber
        .replaceAll('+', '')     
        .replaceAll(' ', '')     
        .replaceAll(RegExp(r'[^0-9]'), '');
    
    // Check if the contact has a wallet
    _walletBloc.add(CheckContactWalletEvent(
      phoneNumber: cleanedPhoneNumber,
      name: widget.personName,
    ));
    
    // Fetch transaction history
    _historyBloc.add(FetchPersonHistoryEvent(
      phoneNumber: cleanedPhoneNumber,
    ));
  }

  @override
  void dispose() {
    // Clean up resources
    _scrollController.dispose();
    _animationController.dispose();
    
    // Close BLoC instances when the page is disposed
    _walletBloc.close();
    _historyBloc.close();
    
    super.dispose();
  }

  void _navigateToEnterAmount() {
    // Pass person data regardless of whether they have a wallet
    Map<String, String> params = {
      'name': widget.personName,
      'phoneNumber': widget.phoneNumber,
    };
    
    // Add walletId if available
    if (_walletId != null && _walletId!.isNotEmpty) {
      params[Keys.walletId] = _walletId!;
    }
    
    Get.toNamed(AppRouter.enterAmountPageRoute, parameters: params);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return MultiBlocProvider(
      providers: [
        BlocProvider<PersonBloc>.value(value: _walletBloc),
        BlocProvider<PersonBloc>.value(value: _historyBloc),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<PersonBloc, PersonState>(
            bloc: _walletBloc,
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
          ),
          BlocListener<PersonBloc, PersonState>(
            bloc: _historyBloc,
            listener: (context, state) {
              if (state is FetchingPersonHistoryState) {
                setState(() {
                  _isLoading = true;
                });
              } else if (state is PersonHistoryFetchedState) {
                setState(() {
                  _isLoading = false;
                  _transactions = state.historyResponse.results;
                });
              } else if (state is FetchingPersonHistoryErrorState) {
                setState(() {
                  _isLoading = false;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error fetching history: ${state.error}'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
          ),
        ],
        child: Scaffold(
          backgroundColor: Colors.grey.shade50,
          appBar: AppBar(
            centerTitle: false,
            title: BlocBuilder<PersonBloc, PersonState>(
              bloc: _walletBloc,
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
                  child: BlocBuilder<PersonBloc, PersonState>(
                    bloc: _historyBloc,
                    builder: (context, state) {
                      if (state is FetchingPersonHistoryState) {
                        return Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: kPrimaryLight,
                          ),
                        );
                      } else if (state is PersonHistoryFetchedState) {
                        final transactions = state.historyResponse.results;
                        
                        if (transactions.isEmpty) {
                          return _buildEmptyState(theme);
                        }
                        
                        return _buildTransactionsList(theme, transactions);
                      } else if (state is FetchingPersonHistoryErrorState) {
                        return Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.error_outline,
                                size: 48,
                                color: colorScheme.error,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Could not load transaction history',
                                style: textTheme.bodyLarge,
                              ),
                              const SizedBox(height: 8),
                              TextButton(
                                onPressed: () {
                                  // Retry loading history
                                  final cleanedPhoneNumber = widget.phoneNumber
                                      .replaceAll('+', '')
                                      .replaceAll(' ', '')
                                      .replaceAll(RegExp(r'[^0-9]'), '');
                                      
                                  _historyBloc.add(FetchPersonHistoryEvent(
                                    phoneNumber: cleanedPhoneNumber,
                                  ));
                                },
                                child: const Text('RETRY'),
                              ),
                            ],
                          ),
                        );
                      } else {
                        return const SizedBox.shrink();
                      }
                    },
                  ),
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
                          onPressed: _navigateToEnterAmount,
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
                          onPressed: _navigateToEnterAmount,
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
              onPressed: _navigateToEnterAmount,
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

  Widget _buildTransactionsList(ThemeData theme, List<TransactionHistory> transactions) {
    final dateGroups = <String, List<TransactionHistory>>{};
    
    // Group transactions by date
    for (final transaction in transactions) {
      final date = _getDateHeader(transaction.createdAtDateTime);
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
        final dateTransactions = dateGroups[date]!;
        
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
            ...dateTransactions.map((transaction) => _buildApiTransactionBubble(transaction, theme)),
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

  Widget _buildApiTransactionBubble(TransactionHistory transaction, ThemeData theme) {
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    
    // Determine if transaction is incoming
    final isIncoming = transaction.isIncoming(_myWalletId);
    
    // Choose color based on status and direction
    Color bubbleColor;
    if (transaction.isPending) {
      bubbleColor = Colors.amber.shade50;
    } else if (transaction.isSuccessful) {
      bubbleColor = isIncoming ? Colors.grey.shade200 : Colors.blue.shade50;
    } else {
      bubbleColor = Colors.red.shade50;
    }
    
    final alignment = isIncoming ? CrossAxisAlignment.start : CrossAxisAlignment.end;
    
    // Choose status icon based on status
    Widget statusIcon;
    if (transaction.isPending) {
      statusIcon = Icon(Icons.hourglass_bottom, size: 16, color: Colors.amber.shade700);
    } else if (transaction.isSuccessful) {
      statusIcon = Icon(Icons.check_circle, size: 16, color: kStatusCompletedColor);
    } else {
      statusIcon = Icon(Icons.error, size: 16, color: kStatusFailedColor);
    }
    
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
              '${transaction.currency} ${transaction.amount}',
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (transaction.description != null && transaction.description!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                transaction.description!,
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _formatTransactionDate(transaction.createdAtDateTime),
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
  
  String _formatTransactionDate(DateTime date) {
    final month = _getMonthShortName(date.month);
    final day = date.day;
    final hour = date.hour > 12 ? date.hour - 12 : (date.hour == 0 ? 12 : date.hour);
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'pm' : 'am';
    
    return '$day $month, $hour:$minute $period';
  }

  String _getMonthShortName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month - 1];
  }
}
