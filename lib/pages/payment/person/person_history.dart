import 'package:flutter/material.dart';
import 'package:folomoney/config/colors.dart';
import 'package:folomoney/layout/device.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:folomoney/layout/shimmer.dart';
import 'package:folomoney/reactive/blocs/person/person_bloc.dart';
import 'package:get/get.dart';
import 'package:folomoney/app_router.dart';
import 'package:folomoney/config/keys.dart';
import 'package:folomoney/models/person_history_response.dart';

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

class _PersonHistoryPageState extends State<PersonHistoryPage>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  List<TransactionHistory> _transactions = [];
  bool _isLoading = false;
  late AnimationController _animationController;

  // Create local BLoC instances
  late final PersonBloc _walletBloc;
  late final PersonBloc _historyBloc;

  bool _isContactVerified = false;
  String? _walletId;
  String? _contactId; // Added to store contact ID for history fetching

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

    // Listener for pagination
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _animationController.dispose();
    _walletBloc.close();
    _historyBloc.close();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_hasMore() &&
        _scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent * 0.9 &&
        !(_historyBloc.state is LoadingMorePersonHistoryState) &&
        _contactId != null) {
      final currentState = _historyBloc.state;
      int nextPage = 1;
      if (currentState is PersonHistoryFetchedState) {
        nextPage = currentState.currentPage + 1;
      }

      _historyBloc.add(FetchPersonHistoryEvent(
        contactId: int.parse(_contactId!),
        page: nextPage,
        loadMore: true,
      ));
    }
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
                  _contactId = state.response.contact.id.toString();
                });

                // Trigger history fetch now that we have the contact ID
                _historyBloc.add(FetchPersonHistoryEvent(
                  contactId: state.response.contact.id,
                ));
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
                            Icon(Icons.verified,
                                color: colorScheme.primary, size: 18)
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
                              // Warning: We need contactId to retry, but we might not have it easily here if we lost state.
                              // Ideally retry should just re-dispatch the last event if possible or we store contactId.
                              // For simplicity, we disable retry or just show error.
                              Text(
                                'Please try again later',
                                style: textTheme.bodySmall,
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
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                        child: OutlinedButton.icon(
                          onPressed: _navigateToEnterAmount,
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('Enter amount'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.black,
                            side: BorderSide(color: Colors.grey.shade300),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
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

  Widget _buildTransactionsList(
      ThemeData theme, List<TransactionHistory> transactions) {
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
      reverse: true, // Chat style: bottom to top
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      // Add +1 for loader if hasMore or loading more
      itemCount: sortedDates.length + (_hasMore() ? 1 : 0),
      itemBuilder: (context, index) {
        // If hasMore is true, the last item (index == sortedDates.length) is the loader
        // In a reverse list, this means the loader is physically at the TOP of the scrollable area.
        if (_hasMore() && index == sortedDates.length) {
          return _buildLoader();
        }

        // For a reverse list, index 0 is the most recent date group.
        // So we need to map the ListView index to the sortedDates list in reverse order.
        final date = sortedDates[sortedDates.length - 1 - index];
        final dateTransactions = dateGroups[date]!;

        // Reverse transactions within the date group so they appear chronologically top-to-bottom
        // Wait, if the whole list is reverse, the bottom-most item is index 0.
        // For chat:
        // [Older Date Header]
        // [Older Transaction]
        // [Newer Transaction]
        // [Newer Date Header]
        // [Newest Transaction] (Bottom)

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // In reverse mode, children are laid out bottom-to-top if we don't be careful.
            // But Column lays out top-to-bottom.
            // We want the Header to be ABOVE the transactions.
            // In a reverse ListView:
            // Item 0 (Bottom): [Header] + [Transactions] ? No.

            // Let's rethink. Reverse ListView:
            // Index 0: Most Recent Group (Today).
            // Index 1: Yesterday.
            // ...
            // Index N: Oldest.

            // Inside Index 0 (Today):
            // We want:
            // [Header: Today]
            // [Tx 1 (10:00 AM)]
            // [Tx 2 (11:00 AM)]

            // If we just put them in a Column:
            // Column[Header, Tx1, Tx2]
            // The ListView renders this block. Next block (Yesterday) is ABOVE it.

            // So:
            // [Yesterday Block]
            // [Today Block]

            // Inside Today Block:
            // Header
            // Tx 1
            // Tx 2

            // This looks correct.

            // Date header
            Center(
              child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 16),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Expanded(child: Divider(color: Colors.grey.shade300)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          date,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ),
                      Expanded(child: Divider(color: Colors.grey.shade300)),
                    ],
                  )),
            ),

            // Transactions for this date
            // Note: dateTransactions are ordered by creation time usually.
            // If they come from API sorted DESC (newest first).
            // We want oldest at top of this block, newest at bottom?
            // Or newest at top?
            // Chat usually: Newest at bottom.
            // API returns: [Newest, ..., Oldest]
            // We need to REVERSE this list to display Oldest -> Newest within the block.
            ...dateTransactions.reversed.map((transaction) =>
                _buildApiTransactionBubble(transaction, theme)),
          ],
        );
      },
    );
  }

  bool _hasMore() {
    // Check if we have more pages to load using the BLoC state
    // We need to access the explicit state, but simpler is to check a local flag or the last state type
    if (_historyBloc.state is PersonHistoryFetchedState) {
      return (_historyBloc.state as PersonHistoryFetchedState).hasMore;
    }
    if (_historyBloc.state is LoadingMorePersonHistoryState) {
      return true;
    }
    return false;
  }

  Widget _buildLoader() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Center(
          child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: kPrimaryLight))),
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
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];
    return months[month - 1];
  }

  Widget _buildApiTransactionBubble(
      TransactionHistory transaction, ThemeData theme) {
    final textTheme = theme.textTheme;

    // Determine if transaction is incoming
    final isIncoming = transaction.isIncoming;

    // Choose color based on status and direction
    Color bubbleColor;
    if (isIncoming) {
      bubbleColor = Colors.grey.shade200;
    } else {
      bubbleColor = Colors.blue.shade100;
    }

    // Status Icon
    IconData statusIconData;
    Color statusColor;
    if (transaction.isSuccessful) {
      statusIconData = Icons.verified; // Checkmark
      statusColor = Colors.green;
    } else if (transaction.isFailed) {
      statusIconData = Icons.error;
      statusColor = Colors.red;
    } else {
      statusIconData = Icons.access_time_filled;
      statusColor = Colors.orange;
    }

    final alignment = isIncoming ? Alignment.centerLeft : Alignment.centerRight;

    return Align(
      alignment: alignment,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.circular(16),
          // Add subtle shadow
        ),
        child: InkWell(
          onTap: () => _showTransactionDetails(transaction),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isIncoming
                      ? 'Payment to You'
                      : 'Payment to ${widget.personName}',
                  style: textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w500, color: Colors.black87),
                ),
                const SizedBox(height: 8),
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: transaction.currency,
                        style: textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 14, // Smaller currency
                          color: textTheme.headlineSmall?.color,
                        ),
                      ),
                      TextSpan(
                        text: ' ${transaction.amount.toStringAsFixed(0)}',
                        style: textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 20,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _getStatusText(transaction),
                      style: textTheme.bodySmall
                          ?.copyWith(color: Colors.black54, fontSize: 11),
                    ),
                    const SizedBox(width: 4),
                    Icon(statusIconData, size: 14, color: statusColor),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showTransactionDetails(TransactionHistory transaction) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(28),
            topRight: Radius.circular(28),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              width: 32,
              height: 4,
              margin: const EdgeInsets.only(bottom: 32),
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .onSurfaceVariant
                    .withOpacity(0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Transaction amount and status
            CircleAvatar(
              radius: 40,
              backgroundColor: _getAvatarBackgroundColor(transaction),
              child: _getTransactionIcon(transaction) ??
                  Text(
                    _getInitials(transaction.contactName ?? widget.personName),
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: _getAvatarForegroundColor(transaction),
                          fontWeight: FontWeight.w600,
                        ),
                  ),
            ),
            const SizedBox(height: 24),
            Text(
              transaction.contactName ?? widget.personName,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: transaction.isIncoming
                        ? '+${transaction.currency}'
                        : transaction.currency,
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          color: _getAmountColorMD3(
                              transaction, Theme.of(context).colorScheme),
                          fontWeight: FontWeight.w600,
                          fontSize: 20, // Smaller currency
                        ),
                  ),
                  TextSpan(
                    text: ' ${transaction.amount.toStringAsFixed(0)}',
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          color: _getAmountColorMD3(
                              transaction, Theme.of(context).colorScheme),
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _getStatusChipColor(transaction),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                _getStatusDisplayTextMD3(transaction),
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: _getStatusChipTextColor(transaction),
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ),

            const SizedBox(height: 32),

            // Transaction details with MD3 styling
            Card(
              color: kCardBgColor,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .surfaceVariant
                      .withOpacity(0.3),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    _buildDetailRowMD3('Date',
                        _formatTransactionDate(transaction.createdAtDateTime)),
                    const SizedBox(height: 12),
                    _buildDetailRowMD3(
                        'Txn ID',
                        transaction.transactionId.length > 20
                            ? '${transaction.transactionId.substring(0, 20)}...'
                            : transaction.transactionId),
                    const SizedBox(height: 12),
                    _buildDetailRowMD3(
                        'Type',
                        _getTransactionTypeDisplayText(
                            transaction.transactionType)),
                    const SizedBox(height: 12),
                    _buildDetailRowMD3('Transaction Fee',
                        '${transaction.currency} ${transaction.fee.toStringAsFixed(2)}'),
                    if (transaction.description != null &&
                        transaction.description!.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      _buildDetailRowMD3('Note', transaction.description!),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Action button
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  Navigator.pop(context);
                  // Handle repeat transaction - For now just validation or ignore
                },
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                child: const Text('Repeat Transaction'),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Close'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRowMD3(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }

  String _getStatusText(TransactionHistory transaction) {
    if (transaction.isSuccessful)
      return 'Paid at ${_formatTime(transaction.createdAtDateTime)}';
    if (transaction.isFailed)
      return 'Failed at ${_formatTime(transaction.createdAtDateTime)}';
    return 'Pending';
  }

  String _formatTime(DateTime date) {
    // 2 Dec
    return '${date.day} ${_getMonthShortName(date.month)}';
  }

  String _formatTransactionDate(DateTime date) {
    final month = _getMonthShortName(date.month);
    final day = date.day;
    final hour =
        date.hour > 12 ? date.hour - 12 : (date.hour == 0 ? 12 : date.hour);
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'pm' : 'am';

    return '$day $month, $hour:$minute $period';
  }

  String _getMonthShortName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return months[month - 1];
  }

  // Helpers adapted from PaymentHistoryPage

  String _getInitials(String name) {
    if (name.isEmpty) return '';
    return name
        .trim()
        .split(' ')
        .map((l) => l.isNotEmpty ? l[0] : '')
        .take(2)
        .join()
        .toUpperCase();
  }

  Color _getAmountColorMD3(
      TransactionHistory transaction, ColorScheme colorScheme) {
    // Only use color for successful incoming transactions
    if (transaction.isSuccessful && transaction.isIncoming) {
      return colorScheme.primary;
    }
    // All other cases use default text color
    return colorScheme.onSurface;
  }

  String _getStatusDisplayTextMD3(TransactionHistory transaction) {
    if (transaction.isSuccessful) return 'Completed';
    if (transaction.isPending) return 'Processing';
    if (transaction.isFailed) return 'Failed';
    if (transaction.status == TransactionStatus.expired) return 'Expired';
    return 'Unknown';
  }

  String _getTransactionTypeDisplayText(String transactionType) {
    switch (transactionType) {
      case 'TOPUP':
        return 'Wallet Top-Up';
      case 'ADJUSTMENT':
        return 'Wallet Top-Up';
      case 'WALLET_TO_PESALINK':
        return 'Bank Transfer ';
      case 'WALLET_TO_MPESA':
        return 'M-Pesa Transfer';
      case 'WALLET_TO_AIRTEL':
        return 'Airtel Money';
      case 'WALLET_TO_WALLET':
        return 'Wallet Transfer';
      default:
        return transactionType.replaceAll('_', ' ');
    }
  }

  Color _getStatusChipColor(TransactionHistory transaction) {
    final colorScheme = Theme.of(context).colorScheme;
    if (transaction.isSuccessful) return colorScheme.primaryContainer;
    if (transaction.isPending) return colorScheme.tertiaryContainer;
    if (transaction.isFailed) return colorScheme.errorContainer;
    return colorScheme.surfaceVariant;
  }

  Color _getStatusChipTextColor(TransactionHistory transaction) {
    final colorScheme = Theme.of(context).colorScheme;
    if (transaction.isSuccessful) return colorScheme.onPrimaryContainer;
    if (transaction.isPending) return colorScheme.onTertiaryContainer;
    if (transaction.isFailed) return colorScheme.onErrorContainer;
    return colorScheme.onSurfaceVariant;
  }

  Color _getAvatarBackgroundColor(TransactionHistory transaction) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (transaction.isFailed) {
      return colorScheme.errorContainer;
    }

    // Simplified logic for PersonHistory where mostly wallet/mpesa
    if (transaction.transactionType == 'TOPUP' ||
        (transaction.transactionType == "ADJUSTMENT")) {
      return colorScheme.primaryContainer;
    } else if (transaction.transactionType.contains('PESALINK')) {
      return colorScheme.secondaryContainer;
    } else if (transaction.transactionType.contains('MPESA')) {
      return const Color(0xFFE8F5E9); // Light green for M-Pesa
    } else {
      return colorScheme.tertiaryContainer;
    }
  }

  Color _getAvatarForegroundColor(TransactionHistory transaction) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (transaction.isFailed) {
      return colorScheme.onErrorContainer;
    }

    if (transaction.transactionType == 'TOPUP' ||
        (transaction.transactionType == "ADJUSTMENT")) {
      return colorScheme.onPrimaryContainer;
    } else if (transaction.transactionType.contains('PESALINK')) {
      return colorScheme.onSecondaryContainer;
    } else if (transaction.transactionType.contains('MPESA')) {
      return const Color(0xFF1B5E20); // Dark green for M-Pesa
    } else {
      return colorScheme.onTertiaryContainer;
    }
  }

  Widget? _getTransactionIcon(TransactionHistory transaction) {
    IconData? iconData;

    if (transaction.transactionType == 'TOPUP' ||
        (transaction.transactionType == "ADJUSTMENT")) {
      iconData = Icons.add_circle_outline;
    } else if (transaction.transactionType.contains('PESALINK')) {
      iconData = Icons.account_balance;
    } else if (transaction.transactionType.contains('MPESA')) {
      iconData = Icons.phone_android;
    } else if (transaction.transactionType.contains('WALLET')) {
      iconData = Icons.account_balance_wallet;
    }

    if (iconData != null) {
      return Icon(
        iconData,
        size: 24,
        color: _getAvatarForegroundColor(transaction),
      );
    }

    return null;
  }
}
