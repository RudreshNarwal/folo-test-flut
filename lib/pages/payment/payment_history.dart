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

  Transaction({
    required this.name,
    required this.date,
    required this.amount,
    required this.isIncoming,
  }) : initials = name.isNotEmpty
      ? name.trim().split(' ').map((l) => l.isNotEmpty ? l[0] : '').take(1).join().toUpperCase()
      : '';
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

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    
    // Setup search listener
    _searchController.addListener(_filterTransactions);
    
    // Load transaction history using BLoC
    _loadTransactions();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Load transaction history from API
  void _loadTransactions() {
    // Dispatch event to load transfer history
    context.read<WalletBloc>().add(GetTransferHistoryEvent());
  }

  // Convert WalletHistoryResponse to Transaction
  List<Transaction> _mapToTransactions(List<WalletHistoryResponse> transfers) {
    return transfers.map((transfer) {
      // Determine whether transaction is incoming based on transaction type
      // This logic may need adjustment based on your API response structure
      bool isIncoming = transfer.transactionType.toLowerCase().contains('receive') ||
                        transfer.transactionType.toLowerCase().contains('income');
      
      // Format the date based on transaction timestamp
      final transactionDate = DateTime.parse(transfer.createdAt);
      final date = _formatDate(transactionDate);
      
      // Get the name from contactName or use a default
      final name = transfer.contactName ?? 'Unknown';
      
      return Transaction(
        name: name,
        date: date,
        amount: transfer.amount,
        isIncoming: isIncoming,
      );
    }).toList();
  }
  
  String _formatDate(DateTime date) {
    // Format as "day Month" (e.g., "14 December")
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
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
                  if (state is TransferHistoryFetchedState) {
                    // When data is successfully fetched, convert to Transaction objects
                    final transactions = _mapToTransactions(state.transfers);
                    setState(() {
                      _transactions = transactions;
                      _filteredTransactions = transactions;
                      _isLoading = false;
                    });
                  } else if (state is FetchingTransferHistoryErrorState) {
                    // Handle error
                    setState(() {
                      _isLoading = false;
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
                  if (state is FetchingTransferHistoryState || _isLoading) {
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
                    itemCount: _filteredTransactions.length,
                    itemBuilder: (context, index) {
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
            Icon(
              isSearching ? Icons.search_off_rounded : Icons.receipt_long,
              size: 56,
              color: colorScheme.onSurfaceVariant.withOpacity(0.4),
            ),
            const SizedBox(height: 16),
            Text(
              isSearching ? 'No transactions found' : 'No transaction history yet',
              style: textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              isSearching ? 'Try different search terms' : 'Your transactions will appear here once you start making payments',
              style: textTheme.bodySmall?.copyWith(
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
        vertical: 4,
      ),
      leading: CircleAvatar(
        radius: 20,
        backgroundColor: _getAvatarColor(transaction.initials),
        child: Text(
          transaction.initials,
          style: textTheme.labelMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      title: Text(
        transaction.name,
        style: textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        transaction.date,
        style: textTheme.bodySmall?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
      ),
      trailing: Text(
        transaction.isIncoming ? '+Ksh ${transaction.amount.toStringAsFixed(2)}' : 'Ksh ${transaction.amount.toStringAsFixed(2)}',
        style: textTheme.titleSmall?.copyWith(
          color: transaction.isIncoming ? kStatusCompletedColor : Colors.black87,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: () {
        // Show transaction details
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
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 24),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.4),
                borderRadius: BorderRadius.circular(4),
              ),
            ),

            // Transaction info card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
                ),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: _getAvatarColor(transaction.initials),
                    child: Text(
                      transaction.initials,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    transaction.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    transaction.isIncoming ? '+Ksh. ${transaction.amount.toStringAsFixed(2)}' : 'Ksh. ${transaction.amount.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: transaction.isIncoming ? kStatusCompletedColor : Colors.black87,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    transaction.date,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Transaction details
            Card(
              color: kCardBgColor,
                child: Padding(
                    padding: EdgeInsets.all(Device.margin(context)),
                    child: Column(children: [
                      _buildDetailRow('Status', 'Completed', kStatusCompletedColor),
                      const Divider(),
                      _buildDetailRow('Transaction ID', 'TX${10000 + transaction.name.hashCode}'),
                      const Divider(),
                      _buildDetailRow('Payment Method', 'Mobile Money'),
                      const Divider(),
                      _buildDetailRow('Notes', transaction.isIncoming ? 'Payment received' : 'Payment sent')
                    ]))),

            const SizedBox(height: 24),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.receipt_long, size: 18),
                    label: const Text('RECEIPT'),
                    onPressed: () {
                      Navigator.pop(context);
                      // Show receipt
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: FilledButton.icon(
                    icon: const Icon(Icons.replay, size: 18),
                    label: const Text('REPEAT'),
                    onPressed: () {
                      Navigator.pop(context);
                      // Repeat transaction
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: kPrimaryLight,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, [Color? valueColor]) {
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
                  color: valueColor,
                ),
          ),
        ],
      ),
    );
  }

  // Helper to pick a color for the avatar based on initials
  Color _getAvatarColor(String initials) {
    if (initials.isEmpty) return Colors.grey.shade400;

    // Vibrant colors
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
}
