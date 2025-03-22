import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:folomoney/config/colors.dart';
import 'package:folomoney/widgets/folo_button.dart';
import 'package:folomoney/config/constants.dart';
import 'package:get/get.dart';
import 'package:folomoney/app_router.dart';

class TransactionHistoryPage extends StatefulWidget {
  const TransactionHistoryPage({super.key});

  @override
  State<TransactionHistoryPage> createState() => _TransactionHistoryPageState();
}

class _TransactionHistoryPageState extends State<TransactionHistoryPage> {
  String _selectedFilter = 'All';

  // Sample add money transaction data
  final List<Map<String, dynamic>> transactions = [
    {
      'id': 'TRX12345',
      'amount': '500.00',
      'date': '12 Jun 2023',
      'status': 'Completed',
      'method': 'M-Pesa',
      'time': '10:45 AM',
    },
    {
      'id': 'TRX12346',
      'amount': '1000.00',
      'date': '10 Jun 2023',
      'status': 'Completed',
      'method': 'M-Pesa',
      'time': '2:30 PM',
    },
    {
      'id': 'TRX12347',
      'amount': '250.00',
      'date': '5 Jun 2023',
      'status': 'Pending',
      'method': 'M-Pesa',
      'time': '11:15 AM',
    },
    {
      'id': 'TRX12348',
      'amount': '750.00',
      'date': '2 Jun 2023',
      'status': 'Failed',
      'method': 'M-Pesa',
      'time': '4:20 PM',
    },
    {
      'id': 'TRX12346',
      'amount': '1000.00',
      'date': '10 Jun 2023',
      'status': 'Completed',
      'method': 'M-Pesa',
      'time': '2:30 PM',
    },
    {
      'id': 'TRX12347',
      'amount': '250.00',
      'date': '5 Jun 2023',
      'status': 'Pending',
      'method': 'M-Pesa',
      'time': '11:15 AM',
    },
    {
      'id': 'TRX12348',
      'amount': '750.00',
      'date': '2 Jun 2023',
      'status': 'Failed',
      'method': 'M-Pesa',
      'time': '4:20 PM',
    },
  ];

  List<Map<String, dynamic>> get filteredTransactions {
    if (_selectedFilter == 'All') {
      return transactions;
    }
    return transactions.where((transaction) => transaction['status'] == _selectedFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
        child: Scaffold(
            backgroundColor: theme.colorScheme.surface,
            appBar: AppBar(
              backgroundColor: theme.colorScheme.surface,
              elevation: 0,
              title: Text('Add Money History'),
              centerTitle: true,
              leading: BackButton(color: theme.colorScheme.onSurface),
            ),
            body: Column(
              children: [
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
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recent Transactions',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      if (filteredTransactions.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            '${filteredTransactions.length}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onPrimaryContainer,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                // Transaction list with proper MD3 styling
                Expanded(
                  child: filteredTransactions.isEmpty
                      ? _buildEmptyState(context)
                      : ListView.builder(
                          padding: const EdgeInsets.only(top: 8, bottom: 8),
                          itemCount: filteredTransactions.length,
                          itemBuilder: (context, index) {
                            final transaction = filteredTransactions[index];
                            return _buildTransactionItem(context, transaction);
                          },
                        ),
                ),
              ],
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
      },
    );
  }

  Widget _buildTransactionItem(BuildContext context, Map<String, dynamic> transaction) {
    final theme = Theme.of(context);

    // Get status properties
    final status = transaction['status'];
    final (statusColor, statusBgColor, statusIcon) = _getStatusProperties(status);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: theme.colorScheme.outlineVariant.withOpacity(0.5),
          width: 0.5,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          _showTransactionDetailsDialog(context, transaction);
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Left: Transaction icon with status badge
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: statusBgColor.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Stack(
                  children: [
                    Center(
                      child: Icon(
                        Icons.account_balance_wallet_rounded,
                        color: statusColor,
                        size: 24,
                      ),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: statusColor,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: theme.colorScheme.surface,
                            width: 2,
                          ),
                        ),
                        child: Center(
                          child: Icon(
                            statusIcon,
                            color: Colors.white,
                            size: 10,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 16),

              // Middle: Transaction details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'via ${transaction['method']}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${transaction['date']} • ${transaction['time']}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'ID: ${transaction['id']}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant.withOpacity(0.7),
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),

              // Right: Amount and status badge
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Ksh ${transaction['amount']}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusBgColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      status,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  (Color, Color, IconData) _getStatusProperties(String status) {
    switch (status) {
      case 'Completed':
        return (kStatusCompletedColor, kStatusCompletedBgColor, Icons.check);
      case 'Pending':
        return (kStatusPendingColor, kStatusPendingBgColor, Icons.schedule);
      case 'Failed':
        return (kStatusFailedColor, kStatusFailedBgColor, Icons.close);
      default:
        return (Colors.grey, Colors.grey.shade100, Icons.info_outline);
    }
  }

  void _showTransactionDetailsDialog(BuildContext context, Map<String, dynamic> transaction) {
    // Get status color
    Color statusColor = _getStatusColor(transaction['status']);
    Color statusBgColor = _getStatusBgColor(transaction['status']);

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
                    transaction['status'],
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),

                const SizedBox(height: 24),

                // Amount
                Text(
                  'Ksh ${transaction['amount']}',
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
                    child: Column(
                      children: [
                        _buildDetailRow('Transaction ID', transaction['id']),
                        const Divider(height: 24),
                        _buildDetailRow('Method', transaction['method']),
                        const Divider(height: 24),
                        _buildDetailRow('Date', transaction['date']),
                        const Divider(height: 24),
                        _buildDetailRow('Time', transaction['time']),
                      ],
                    ),
                  ),
                ),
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
      case 'Completed':
        return kStatusCompletedColor;
      case 'Pending':
        return kStatusPendingColor;
      case 'Failed':
        return kStatusFailedColor;
      default:
        return Colors.grey;
    }
  }

  Color _getStatusBgColor(String status) {
    switch (status) {
      case 'Completed':
        return kStatusCompletedBgColor;
      case 'Pending':
        return kStatusPendingBgColor;
      case 'Failed':
        return kStatusFailedBgColor;
      default:
        return Colors.grey.shade100;
    }
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              letterSpacing: 0.1,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurface,
              letterSpacing: 0.1
            )
          )
        ]
      )
    );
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
}
