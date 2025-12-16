import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:folomoney/config/colors.dart';
import 'package:folomoney/layout/device.dart';
import 'package:folomoney/models/wallet_history_response.dart';
import 'package:folomoney/reactive/blocs/wallet/wallet_bloc.dart';

// Model for transaction data
class Transaction {
  final String name;
  final String date;
  final double amount;
  final bool isIncoming;
  final String initials;
  final String transactionType;
  final String status;
  final String? description;
  final String transactionId;

  Transaction({
    required this.name,
    required this.date,
    required this.amount,
    required this.isIncoming,
    required this.transactionType,
    required this.status,
    this.description,
    required this.transactionId,
  }) : initials = name.isNotEmpty ? name.trim().split(' ').map((l) => l.isNotEmpty ? l[0] : '').take(2).join().toUpperCase() : '';
}

class PaymentHistoryPage extends StatefulWidget {
  const PaymentHistoryPage({super.key});

  @override
  State<PaymentHistoryPage> createState() => _PaymentHistoryPageState();
}

class _PaymentHistoryPageState extends State<PaymentHistoryPage> {
  List<Transaction> _transactions = [];
  List<Transaction> _filteredTransactions = [];
  bool _isLoading = true;
  bool _hasSearched = false;
  int _currentPage = 1;
  bool _hasMore = true;
  bool _isLoadingMore = false;
  final ScrollController _scrollController = ScrollController();

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();

    // Setup search listener
    _searchController.addListener(_filterTransactions);

    // Setup scroll listener for pagination
    _scrollController.addListener(_onScroll);

    // Load transaction history using BLoC
    _loadTransactions();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // Load transaction history from API
  void _loadTransactions({bool loadMore = false}) {
    if (!loadMore) {
      _currentPage = 1;
    }

    // Dispatch event to load wallet history
    context.read<WalletBloc>().add(GetWalletHistoryEvent(
          page: _currentPage,
          loadMore: loadMore,
        ));
  }

  // Handle scroll events for pagination
  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      if (_hasMore && !_isLoadingMore && !_isLoading) {
        setState(() {
          _isLoadingMore = true;
          _currentPage++;
        });
        _loadTransactions(loadMore: true);
      }
    }
  }

  // Convert WalletHistoryResponse to Transaction
  List<Transaction> _mapToTransactions(List<WalletHistoryResponse> transfers) {
    return transfers.map((transfer) {
      // Determine whether transaction is incoming based on transaction type and wallet IDs
      bool isIncoming = false;
      String name = 'Unknown';

      // Check if this is a top-up (incoming)
      if (transfer.transactionType == 'ADJUSTMENT' && transfer.description == 'Wallet Top-Up') {
        isIncoming = true;
        name = 'Wallet Top-Up';
      }
      // Check if this is a bank transfer
      else if (transfer.bankBeneficiaryInfo != null) {
        isIncoming = false; // Bank transfers are always outgoing
        name = transfer.bankBeneficiaryInfo!.accountHolderName;
      }
      // Check if this is a wallet/mpesa transfer
      else if (transfer.contactName != null && transfer.contactName!.isNotEmpty) {
        name = transfer.contactName!;
        // For wallet transfers, check if to_wallet_id is present (outgoing)
        // isIncoming = transfer.toWalletId == null && transfer.fromWalletId != null;
      }

      // Format the date based on transaction timestamp
      final transactionDate = DateTime.parse(transfer.createdAt);
      final date = _formatDate(transactionDate);
      final transactionId =  transfer.gatewayTransactionId ?? transfer.reference ?? transfer.transactionId;

      return Transaction(
        name: name,
        date: date,
        amount: transfer.amount,
        isIncoming: isIncoming,
        transactionType: transfer.transactionType,
        status: transfer.status,
        description: transfer.description,
        transactionId: transactionId
      );
    }).toList();
  }

  String _formatDate(DateTime date) {
    // Format as "day Month" (e.g., "14 December")
    const months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
    return '${date.day} ${months[date.month - 1]}';
  }

  // Filter transactions based on search query
  void _filterTransactions() {
    final query = _searchController.text.toLowerCase();

    setState(() {
      _hasSearched = query.isNotEmpty;

      if (query.isEmpty) {
        _filteredTransactions = _transactions;
      } else {
        _filteredTransactions = _transactions.where((transaction) {
          return transaction.name.toLowerCase().contains(query) ||
              transaction.amount.toString().contains(query) ||
              transaction.date.toLowerCase().contains(query);
        }).toList();
      }
    });
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Filter Transactions',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'Select filters to narrow down your transaction history',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 24),
              _buildFilterOption(
                context: context,
                title: 'Transaction Type',
                options: ['All', 'Money Sent', 'Money Received'],
                selectedIndex: 0,
              ),
              const SizedBox(height: 16),
              _buildFilterOption(
                context: context,
                title: 'Date Range',
                options: ['All Time', 'This Month', 'Last Month', 'Custom Range'],
                selectedIndex: 0,
              ),
              const SizedBox(height: 16),
              _buildFilterOption(
                context: context,
                title: 'Amount',
                options: ['Any Amount', '< KSh. 500', 'KSh. 500 - 1,000', '> KSh. 1,000'],
                selectedIndex: 0,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () {
                      // Reset all filters
                      Navigator.pop(context);
                    },
                    child: const Text('RESET'),
                  ),
                  FilledButton(
                    onPressed: () {
                      // Apply filters
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text('Filters applied'),
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: Theme.of(context).colorScheme.primary,
                      ));
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: kPrimaryLight,
                    ),
                    child: const Text('APPLY'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterOption({
    required BuildContext context,
    required String title,
    required List<String> options,
    required int selectedIndex,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: List.generate(
            options.length,
            (index) => ChoiceChip(
              label: Text(options[index]),
              selected: index == selectedIndex,
              onSelected: (selected) {
                // Handle selection in a real app
              },
              selectedColor: kPrimaryLight.withOpacity(0.2),
              labelStyle: TextStyle(
                color: index == selectedIndex ? kPrimaryLight : Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('Payment History', style: textTheme.titleMedium),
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
            // Search bar with filter
            Padding(
              padding: EdgeInsets.all(Device.margin(context)),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  color: colorScheme.surfaceVariant.withOpacity(0.2),
                  border: Border.all(color: colorScheme.outline.withOpacity(0.3), width: 1),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    const Icon(Icons.search, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Search',
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 12),
                          hintStyle: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant.withOpacity(0.7)),
                        ),
                        style: textTheme.bodyMedium,
                        textInputAction: TextInputAction.search,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.tune, size: 20),
                      onPressed: _showFilterBottomSheet,
                      tooltip: 'Filter',
                    ),
                  ],
                ),
              ),
            ),

            // Transactions list with BLoC integration
            Expanded(
              child: BlocConsumer<WalletBloc, WalletState>(
                listener: (context, state) {
                  if (state is WalletHistoryFetchedState) {
                    // When data is successfully fetched, convert to Transaction objects
                    final transactions = _mapToTransactions(state.transactions);
                    setState(() {
                      if (state.currentPage == 1) {
                        _transactions = transactions;
                        _filteredTransactions = transactions;
                      } else {
                        // For pagination, append new transactions
                        _transactions = transactions;
                        _filteredTransactions = _hasSearched ? _filteredTransactions : transactions;
                      }
                      _isLoading = false;
                      _hasMore = state.hasMore;
                      _isLoadingMore = false;
                    });
                  } else if (state is LoadingMoreWalletHistoryState) {
                    setState(() {
                      _isLoadingMore = true;
                    });
                  } else if (state is FetchingWalletHistoryErrorState) {
                    // Handle error
                    setState(() {
                      _isLoading = false;
                      _isLoadingMore = false;
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Error loading transaction history: ${state.message}'),
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
                builder: (context, state) {
                  // Show loading indicator while fetching
                  if (state is FetchingWalletHistoryState || _isLoading) {
                    return Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: kPrimaryLight,
                      ),
                    );
                  }

                  // Show empty state if no transactions
                  if (_filteredTransactions.isEmpty) {
                    return _buildEmptyState(theme);
                  }

                  // Show transaction list
                  return ListView.builder(
                    controller: _scrollController,
                    itemCount: _filteredTransactions.length + (_isLoadingMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == _filteredTransactions.length && _isLoadingMore) {
                        return Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: kPrimaryLight,
                            ),
                          ),
                        );
                      }
                      final transaction = _filteredTransactions[index];
                      return _buildTransactionItem(transaction, theme);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    final isSearching = _hasSearched;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(Device.margin(context)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: colorScheme.surfaceVariant.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isSearching ? Icons.search_off_rounded : Icons.receipt_long_outlined,
                size: 48,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              isSearching ? 'No transactions found' : 'No transactions yet',
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isSearching ? 'Try adjusting your search' : 'Your payment history will appear here',
              style: textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionItem(Transaction transaction, ThemeData theme) {
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return ListTile(
      contentPadding: EdgeInsets.symmetric(
        horizontal: Device.margin(context),
        vertical: 8,
      ),
      leading: CircleAvatar(
        radius: 24,
        backgroundColor: _getAvatarBackgroundColor(transaction),
        child: _getTransactionIcon(transaction) ??
            Text(
              transaction.initials,
              style: textTheme.labelLarge?.copyWith(
                color: _getAvatarForegroundColor(transaction),
                fontWeight: FontWeight.w600,
              ),
            ),
      ),
      title: Text(
        transaction.name,
        style: textTheme.bodyLarge?.copyWith(
          fontWeight: FontWeight.w500,
        ),
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Row(
        children: [
          Text(
            transaction.date,
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          if (transaction.status == 'FAILED' || transaction.status == 'ERROR_PERM') ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'Failed',
                style: textTheme.labelSmall?.copyWith(
                  color: colorScheme.onErrorContainer,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ],
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            transaction.isIncoming ? '+KES ${transaction.amount.toStringAsFixed(0)}' : 'KES ${transaction.amount.toStringAsFixed(0)}',
            style: textTheme.titleMedium?.copyWith(
              color: _getAmountColorMD3(transaction, colorScheme),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            _getStatusDisplayTextMD3(transaction.status),
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
      onTap: () {
        _showTransactionDetails(transaction);
      },
    );
  }

  void _showTransactionDetails(Transaction transaction) {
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
                color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Transaction amount and status
            CircleAvatar(
              radius: 40,
              backgroundColor: _getAvatarBackgroundColor(transaction),
              child: _getTransactionIcon(transaction) ??
                  Text(
                    transaction.initials,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: _getAvatarForegroundColor(transaction),
                          fontWeight: FontWeight.w600,
                        ),
                  ),
            ),
            const SizedBox(height: 24),
            Text(
              transaction.name,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              transaction.isIncoming ? '+KES ${transaction.amount.toStringAsFixed(0)}' : 'KES ${transaction.amount.toStringAsFixed(0)}',
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    color: _getAmountColorMD3(transaction, Theme.of(context).colorScheme),
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _getStatusChipColor(transaction.status),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                _getStatusDisplayTextMD3(transaction.status),
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: _getStatusChipTextColor(transaction.status),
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
                  color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    _buildDetailRowMD3('Date', transaction.date),
                    const SizedBox(height: 12),
                    _buildDetailRowMD3('Txn ID',
                        transaction.transactionId.length > 20 ? '${transaction.transactionId.substring(0, 20)}...' : transaction.transactionId),
                    const SizedBox(height: 12),
                    _buildDetailRowMD3('Type', _getTransactionTypeDisplayText(transaction.transactionType)),
                    if (transaction.description != null && transaction.description!.isNotEmpty) ...[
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
                  // Handle repeat transaction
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

  String _getTransactionTypeDisplayText(String transactionType) {
    switch (transactionType) {
      case 'TOPUP':
        return 'Wallet Top-Up';
      case 'ADJUSTMENT':
        return 'Wallet Top-Up';
      case 'WALLET_TO_PESALINK':
        return 'Bank Transfer ';
      case 'WALLET_TO_IFT':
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

  Color _getAvatarBackgroundColor(Transaction transaction) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (transaction.status == 'FAILED' || transaction.status == 'ERROR_PERM') {
      return colorScheme.errorContainer;
    }

    if (transaction.transactionType == 'TOPUP' || (transaction.transactionType =="ADJUSTMENT" &&  transaction.description == 'Wallet Top-Up')) {
      return colorScheme.primaryContainer;
    } else if (transaction.transactionType.contains('PESALINK') || transaction.transactionType.contains('IFT')) {
      return const Color(0xFFC5D5EC);
    } else if (transaction.transactionType.contains('MPESA')) {
      return const Color(0xFFE8F5E9); // Light green for M-Pesa
    } else {
      return colorScheme.tertiaryContainer;
    }
  }

  Widget? _getTransactionIcon(Transaction transaction) {
    IconData? iconData;

    if (transaction.transactionType == 'TOPUP' || (transaction.transactionType =="ADJUSTMENT" &&  transaction.description == 'Wallet Top-Up')) {
      iconData = Icons.add_circle_outline;
    } else if (transaction.transactionType.contains('PESALINK') || transaction.transactionType.contains('IFT')) {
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

  Color _getAvatarForegroundColor(Transaction transaction) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (transaction.status == 'FAILED' || transaction.status == 'ERROR_PERM') {
      return colorScheme.onErrorContainer;
    }

    if (transaction.transactionType == 'TOPUP' || (transaction.transactionType =="ADJUSTMENT" &&  transaction.description == 'Wallet Top-Up')) {
      return colorScheme.onPrimaryContainer;
    } else if (transaction.transactionType.contains('PESALINK') || transaction.transactionType.contains('IFT')) {
      return const Color(0xFF1B445E);
    } else if (transaction.transactionType.contains('MPESA')) {
      return const Color(0xFF1B5E20); // Dark green for M-Pesa
    } else {
      return colorScheme.onTertiaryContainer;
    }
  }

  Color _getAmountColorMD3(Transaction transaction, ColorScheme colorScheme) {
    // Only use color for successful incoming transactions
    if (transaction.status == 'SUCCESSFUL' && transaction.isIncoming) {
      return colorScheme.primary;
    }
    // All other cases use default text color
    return colorScheme.onSurface;
  }

  String _getStatusDisplayTextMD3(String status) {
    switch (status.toUpperCase()) {
      case 'SUCCESSFUL':
        return 'Completed';
      case 'PENDING':
        return 'Processing';
      case 'FAILED':
      case 'ERROR_PERM':
        return 'Failed';
      default:
        return status;
    }
  }

  Color _getStatusChipColor(String status) {
    final colorScheme = Theme.of(context).colorScheme;

    switch (status.toUpperCase()) {
      case 'SUCCESSFUL':
        return colorScheme.primaryContainer;
      case 'PENDING':
        return colorScheme.tertiaryContainer;
      case 'FAILED':
      case 'ERROR_PERM':
        return colorScheme.errorContainer;
      default:
        return colorScheme.surfaceVariant;
    }
  }

  Color _getStatusChipTextColor(String status) {
    final colorScheme = Theme.of(context).colorScheme;

    switch (status.toUpperCase()) {
      case 'SUCCESSFUL':
        return colorScheme.onPrimaryContainer;
      case 'PENDING':
        return colorScheme.onTertiaryContainer;
      case 'FAILED':
      case 'ERROR_PERM':
        return colorScheme.onErrorContainer;
      default:
        return colorScheme.onSurfaceVariant;
    }
  }
}
