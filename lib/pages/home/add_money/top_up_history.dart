import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:folomoney/config/colors.dart';
import 'package:folomoney/reactive/blocs/wallet/wallet_bloc.dart';
import 'package:get/get.dart';
import 'package:folomoney/app_router.dart';
import 'package:intl/intl.dart';

import '../../../models/transaction_response.dart';

class TopUpHistoryPage extends StatefulWidget {
  const TopUpHistoryPage({super.key});

  @override
  State<TopUpHistoryPage> createState() => _TopUpHistoryPageState();
}

class _TopUpHistoryPageState extends State<TopUpHistoryPage> {
  String _selectedFilter = 'All';
  final _walletBloc = WalletBloc();

  @override
  void initState() {
    super.initState();
    _walletBloc.add(RetrieveTopUpHistoryEvent());
  }

  List<TransactionResponse> _getFilteredTransactions(List<TransactionResponse> transactions) {
    if (_selectedFilter == 'All') {
      return transactions;
    }
    String statusFilter;
    switch (_selectedFilter) {
      case 'Completed':
        statusFilter = 'SUCCESSFUL';
        break;
      case 'Pending':
        statusFilter = 'PENDING';
        break;
      case 'Failed':
        statusFilter = 'ERROR_PERM';
        break;
      default:
        return transactions;
    }
    return transactions.where((transaction) => transaction.status == statusFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
        child: Scaffold(
            // backgroundColor: theme.colorScheme.surface,
            appBar: AppBar(
              backgroundColor: theme.colorScheme.surface,
              elevation: 0,
              title: Text('History'),
              centerTitle: true,
              leading: BackButton(color: theme.colorScheme.onSurface),
            ),
            body: BlocBuilder<WalletBloc, WalletState>(
              bloc: _walletBloc,
              builder: (context, state) {
                if (state is RetrievingTopUpHistoryState) {
                  return _buildLoadingState(context);
                } else if (state is RetrievingTopUpHistoryErrorState) {
                  return _buildErrorState(context, state.message);
                } else if (state is TopUpHistoryRetrievedState) {
                  final filteredTransactions = _getFilteredTransactions(state.response);
                  return _buildTransactionList(context, filteredTransactions);
                } else {
                  return _buildEmptyState(context);
                }
              },
            ),
            bottomNavigationBar: Container(
                padding: const EdgeInsets.all(16),
                child: FilledButton(
                    onPressed: () {},
                    child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [Icon(Icons.download_rounded, size: 20, color: Colors.white), SizedBox(width: 8), Text('Download Statement')])))));
  }

  Widget _buildLoadingState(BuildContext context) {
    return Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      // Using Lottie animation for a more engaging loading experience
      CircularProgressIndicator(),
      const SizedBox(height: 24),
      Text(
        'Loading your transactions...',
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w500,
            ),
      ),
      const SizedBox(height: 12),
      Text('Just a moment while we fetch your history',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant))
    ]));
  }

  Widget _buildErrorState(BuildContext context, String message) {
    return Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(
        Icons.signal_wifi_connected_no_internet_4_rounded,
        size: 64,
        color: Theme.of(context).colorScheme.error,
      ),
      const SizedBox(height: 24),
      Text(
        'Oops! Something went wrong.',
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
      ),
      const SizedBox(height: 8),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ),
      const SizedBox(height: 32),
      ElevatedButton.icon(
          onPressed: () {
            context.read<WalletBloc>().add(RetrieveTopUpHistoryEvent());
          },
          icon: Icon(Icons.refresh_rounded),
          label: Text('Try Again'),
          style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              )))
    ]));
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
        child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: kStatusPendingBgColor.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 60,
                  color: kStatusPendingColor,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'No top-up history',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'You haven\'t added money to your wallet yet. Top up your wallet to see transactions here.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              OutlinedButton(
                  onPressed: () {
                    Get.offNamed(AppRouter.addMoneyPageRoute);
                  },
                  child: const Text('Add Money Now'))
            ])));
  }

  Widget _buildTransactionList(context, List<TransactionResponse> transactions) {
    final theme = Theme.of(context);

    return Column(children: [
      // MD3 Filter Chips - Elevated with proper emphasis
      Container(
          child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(vertical: 8),
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(children: [
                _buildMd3FilterChip(context, 'All'),
                const SizedBox(width: 8),
                _buildMd3FilterChip(context, 'Completed'),
                const SizedBox(width: 8),
                _buildMd3FilterChip(context, 'Pending'),
                const SizedBox(width: 8),
                _buildMd3FilterChip(context, 'Failed')
              ]))),

      // Section header with counter in MD3 style
      Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(
              'Recent Transactions',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            ),
            if (transactions.isNotEmpty)
              Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text('${transactions.length}',
                      style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onPrimaryContainer, fontWeight: FontWeight.bold)))
          ])),

      // Transaction list with proper MD3 styling
      Expanded(
          child: transactions.isEmpty
              ? _buildEmptyState(context)
              : ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 8),
                  itemCount: transactions.length,
                  itemBuilder: (context, index) {
                    final transaction = transactions[index];
                    return _buildTransactionItem(context, transaction);
                  },
                ))
    ]);
  }

  Widget _buildMd3FilterChip(BuildContext context, String label) {
    final theme = Theme.of(context);
    final isSelected = _selectedFilter == label;

    // Define color mapping according to Material Design 3
    Color getChipColor(String status) {
      switch (status) {
        case 'Completed':
          return isSelected ? kStatusCompletedBgColor : Colors.transparent;
        case 'Pending':
          return isSelected ? kStatusPendingBgColor : Colors.transparent;
        case 'Failed':
          return isSelected ? kStatusFailedBgColor : Colors.transparent;
        default: // 'All'
          return isSelected ? theme.colorScheme.primaryContainer : Colors.transparent;
      }
    }

    Color getTextColor(String status) {
      switch (status) {
        case 'Completed':
          return isSelected ? kStatusCompletedColor : theme.colorScheme.onSurfaceVariant;
        case 'Pending':
          return isSelected ? kStatusPendingColor : theme.colorScheme.onSurfaceVariant;
        case 'Failed':
          return isSelected ? kStatusFailedColor : theme.colorScheme.onSurfaceVariant;
        default: // 'All'
          return isSelected ? Colors.white : theme.colorScheme.onSurfaceVariant;
      }
    }

    return ActionChip(
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isSelected) ...[
              Icon(
                Icons.check,
                size: 16,
                color: getTextColor(label),
              ),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                color: getTextColor(label),
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
        backgroundColor: getChipColor(label),
        side: BorderSide(
          color: isSelected ? Colors.transparent : theme.colorScheme.outline.withOpacity(0.3),
          width: 1,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        elevation: isSelected ? 0 : 0,
        pressElevation: 0,
        onPressed: () {
          setState(() {
            _selectedFilter = label;
          });
        });
  }

  Widget _buildTransactionItem(BuildContext context, TransactionResponse transaction) {
    final theme = Theme.of(context);

    // Format the date
    final createdAt = DateTime.parse(transaction.createdAt);
    final dateFormatter = DateFormat('MMM dd, yyyy • HH:mm');
    final formattedDate = dateFormatter.format(createdAt);

    // Determine status color and icon
    Color statusColor;
    IconData statusIcon;
    switch (transaction.status) {
      case 'SUCCESSFUL':
        statusColor = Colors.green;
        statusIcon = Icons.check_circle;
        break;
      case 'PENDING':
        statusColor = Colors.orange;
        statusIcon = Icons.pending;
        break;
      case 'ERROR_PERM':
      default:
        statusColor = Colors.red;
        statusIcon = Icons.error;
        break;
    }

    // Format amount with currency
    final amount = '${transaction.currency} ${transaction.amount}';

    return InkWell(
        onTap: () => _showTransactionDetailsDialog(context, transaction),
        borderRadius: BorderRadius.circular(12),
        child: Card(
            elevation: 0,
            margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: theme.colorScheme.outline.withOpacity(0.1)),
            ),
            child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          transaction.description,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        amount,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text('Payment ID: ${transaction.paymentId}', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                    Row(children: [
                      Icon(statusIcon, size: 16, color: statusColor),
                      const SizedBox(width: 4),
                      Text(transaction.status.toString().replaceAll('_', ' ').capitalize!,
                          style: theme.textTheme.bodySmall?.copyWith(color: statusColor, fontWeight: FontWeight.w500))
                    ])
                  ]),
                  const SizedBox(height: 4),
                  Text(formattedDate, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant))
                ]))));
  }

  void _showTransactionDetailsDialog(BuildContext context, TransactionResponse transaction) {
    // Get status color
    Color statusColor = _getStatusColor(transaction.status);
    Color statusBgColor = _getStatusBgColor(transaction.status);

    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (BuildContext context) {
          return Container(
              padding: EdgeInsets.only(
                top: 16,
                left: 16,
                right: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 16,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                // Handle indicator
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),

                // Title
                Text(
                  'Transaction Details',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),

                const SizedBox(height: 24),

                // Status indicator
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: statusBgColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    transaction.status,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),

                const SizedBox(height: 24),

                // Amount
                Text(
                  'Ksh ${transaction.amount}',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: kPrimaryLight,
                      ),
                ),

                const SizedBox(height: 4),

                Text(
                  'Top-up Amount',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                ),

                const SizedBox(height: 12),

                // Transaction details
                Card(
                    child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(children: [
                          _buildDetailRow('Payment ID', transaction.paymentId.toString()),
                          const Divider(height: 24),
                          _buildDetailRow('Date', DateFormat('MMM dd, yyyy').format(DateTime.parse(transaction.createdAt))),
                          const Divider(height: 24),
                          _buildDetailRow('Time', DateFormat('HH:mm:ss').format(DateTime.parse(transaction.createdAt)))
                        ]))),
                const SizedBox(height: 18),

                // Close button
                SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        child: const Text('Close')))
              ]));
        });
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'SUCCESSFUL':
        return kStatusCompletedColor;
      case 'PENDING':
        return kStatusPendingColor;
      case 'ERROR_PERM':
        return kStatusFailedColor;
      default:
        return Colors.grey;
    }
  }

  Color _getStatusBgColor(String status) {
    switch (status) {
      case 'SUCCESSFUL':
        return kStatusCompletedBgColor;
      case 'PENDING':
        return kStatusPendingBgColor;
      case 'ERROR_PERM':
        return kStatusFailedBgColor;
      default:
        return Colors.grey.shade100;
    }
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              letterSpacing: 0.1,
            ),
          ),
          Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurface, letterSpacing: 0.1))
        ]));
  }
}
