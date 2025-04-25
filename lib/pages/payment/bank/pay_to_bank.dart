import 'package:flutter/material.dart';
import 'package:folomoney/config/colors.dart';
import 'package:folomoney/layout/device.dart';

// Model for bank account data
class BankAccount {
  final String holderName;
  final String accountNumber;
  final String bankName;
  final String initials;

  BankAccount({
    required this.holderName,
    required this.accountNumber,
    required this.bankName,
  }) : initials = holderName.isNotEmpty ? holderName.trim().split(' ').map((l) => l.isNotEmpty ? l[0] : '').take(1).join().toUpperCase() : '';
}

class PayToBankPage extends StatefulWidget {
  const PayToBankPage({super.key});

  @override
  State<PayToBankPage> createState() => _PayToBankPageState();
}

class _PayToBankPageState extends State<PayToBankPage> with SingleTickerProviderStateMixin {
  List<BankAccount> _bankAccounts = [];
  List<BankAccount> _filteredAccounts = [];
  bool _isLoading = false;
  bool _hasSearched = false;

  final TextEditingController _searchController = TextEditingController();
  late AnimationController _animationController;

  // Add these variables to the State class
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _accountNumberController = TextEditingController();
  final _bankCodeController = TextEditingController();
  final _branchCodeController = TextEditingController();

  @override
  void initState() {
    super.initState();

    // Setup animation controller
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    // Load bank accounts
    _loadBankAccounts();

    // Setup search listener
    _searchController.addListener(_filterAccounts);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _animationController.dispose();
    _nameController.dispose();
    _accountNumberController.dispose();
    _bankCodeController.dispose();
    _branchCodeController.dispose();
    super.dispose();
  }

  // Load saved bank accounts
  Future<void> _loadBankAccounts() async {
    setState(() {
      _isLoading = true;
    });

    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 800));

    // Placeholder data - in a real app, fetch from API or local storage
    final accounts = [
      BankAccount(
        holderName: "Anamika Dangi",
        accountNumber: "*******396",
        bankName: "Yes Bank1",
      ),
      BankAccount(
        holderName: "Kevin",
        accountNumber: "*******396",
        bankName: "Yes Bank",
      ),
      BankAccount(
        holderName: "Bunny",
        accountNumber: "*******396",
        bankName: "Yes Bank",
      ),
      BankAccount(
        holderName: "Joe",
        accountNumber: "*******396",
        bankName: "Yes Bank",
      ),
    ];

    setState(() {
      _bankAccounts = accounts;
      _filteredAccounts = accounts;
      _isLoading = false;
    });
  }

  // Filter accounts based on search query
  void _filterAccounts() {
    final query = _searchController.text.toLowerCase();

    setState(() {
      _hasSearched = query.isNotEmpty;

      if (query.isEmpty) {
        _filteredAccounts = _bankAccounts;
      } else {
        _filteredAccounts = _bankAccounts.where((account) {
          return account.holderName.toLowerCase().contains(query) || account.accountNumber.contains(query) || account.bankName.toLowerCase().contains(query);
        }).toList();
      }
    });
  }

  void _showAddBankAccountBottomSheet() {
    // Reset form controllers when opening the form
    _nameController.clear();
    _accountNumberController.clear();
    _bankCodeController.clear();
    _branchCodeController.clear();
    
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
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Add Bank Account',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'Enter account details to add a new beneficiary',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'Account Holder Name',
                    hintText: 'Enter full name as per bank records',
                    prefixIcon: Icon(Icons.person_outline, 
                      color: Theme.of(context).colorScheme.primary.withOpacity(0.8),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  textCapitalization: TextCapitalization.words,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Account holder name is required';
                    }
                    if (value.trim().length < 3) {
                      return 'Name must be at least 3 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _accountNumberController,
                  decoration: InputDecoration(
                    labelText: 'Account Number',
                    hintText: 'Enter account number',
                    prefixIcon: Icon(Icons.credit_card_outlined, 
                      color: Theme.of(context).colorScheme.primary.withOpacity(0.8),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Account number is required';
                    }
                    if (!RegExp(r'^\d{4,}$').hasMatch(value.trim())) {
                      return 'Enter a valid account number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _bankCodeController,
                  decoration: InputDecoration(
                    labelText: 'Bank Code',
                    hintText: 'Enter Bank code',
                    prefixIcon: Icon(Icons.account_balance_outlined, 
                      color: Theme.of(context).colorScheme.primary.withOpacity(0.8),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  textCapitalization: TextCapitalization.characters,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Bank code is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _branchCodeController,
                  decoration: InputDecoration(
                    labelText: 'Branch Code',
                    hintText: 'Enter Branch Code',
                    prefixIcon: Icon(Icons.business_outlined, 
                      color: Theme.of(context).colorScheme.primary.withOpacity(0.8),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  textCapitalization: TextCapitalization.characters,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Branch code is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 16),
                    FilledButton.icon(
                      icon: const Icon(Icons.check, size: 18),
                      onPressed: () {
                        // Validate form before proceeding
                        if (_formKey.currentState!.validate()) {
                          // Save form data
                          _formKey.currentState!.save();
                          
                          // Create new account
                          final newAccount = BankAccount(
                            holderName: _nameController.text.trim(),
                            accountNumber: "*******${_accountNumberController.text.substring(
                              _accountNumberController.text.length > 3 ? 
                              _accountNumberController.text.length - 3 : 0
                            )}",
                            bankName: "Bank Name", // In a real app, use bank name from code
                          );
                          
                          // Add account to list
                          setState(() {
                            _bankAccounts.add(newAccount);
                            _filteredAccounts = _bankAccounts;
                          });
                          
                          // Close bottom sheet
                          Navigator.pop(context);
                          
                          // Show success message
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Bank account added successfully'),
                              behavior: SnackBarBehavior.floating,
                              backgroundColor: Theme.of(context).colorScheme.primary,
                              action: SnackBarAction(
                                label: 'VIEW',
                                textColor: Colors.white,
                                onPressed: () {
                                  // Scroll to new account
                                },
                              ),
                            )
                          );
                        }
                      },
                      label: const Text('Add Account'),
                      style: FilledButton.styleFrom(
                        backgroundColor: kPrimaryLight,
                        minimumSize: const Size(120, 45),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('To Bank Account', style: textTheme.titleMedium),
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
            // Info message
            Container(
              width: double.infinity,
              margin: EdgeInsets.symmetric(
                horizontal: Device.margin(context),
                vertical: 12,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              decoration: BoxDecoration(
                color: kPrimaryLight.withOpacity(0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: kPrimaryLight.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: kPrimaryLight.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.account_balance_outlined,
                      size: 20,
                      color: kPrimaryLight,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Bank transfer make easy instant, Secure & Reliable',
                      style: textTheme.bodyMedium?.copyWith(
                        color: kPrimaryLight.withOpacity(0.8),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.email_outlined,
                    size: 18,
                    color: kPrimaryLight,
                  ),
                ],
              ),
            ),

            Expanded(
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  // Search box
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(Device.margin(context)),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(28),
                          color: colorScheme.surfaceVariant.withOpacity(0.2),
                          border: Border.all(color: colorScheme.outline.withOpacity(0.3), width: 1),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: 'Search Bank Account',
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(vertical: 12),
                            hintStyle: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant.withOpacity(0.7)),
                            prefixIcon: const Icon(Icons.search, size: 18),
                          ),
                          style: textTheme.bodyMedium,
                          textInputAction: TextInputAction.search,
                          keyboardType: TextInputType.text,
                        ),
                      ),
                    ),
                  ),

                  // Bank Accounts Section
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: Device.margin(context)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Bank Accounts',
                            style: textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                        ],
                      ),
                    ),
                  ),

                  // Bank Accounts List
                  _isLoading
                      ? SliverFillRemaining(
                          child: Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: kPrimaryLight,
                            ),
                          ),
                        )
                      : _filteredAccounts.isEmpty
                          ? SliverFillRemaining(
                              child: _buildEmptyState(theme),
                            )
                          : SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  final account = _filteredAccounts[index];
                                  return _buildAccountListItem(account, theme);
                                },
                                childCount: _filteredAccounts.length,
                              ),
                            ),
                ],
              ),
            ),

            // Add Beneficiary Button
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(Device.margin(context)),
              child: FilledButton(
                onPressed: _showAddBankAccountBottomSheet,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  backgroundColor: kPrimaryLight,
                ),
                child: Text(
                  'Add Beneficiary Account',
                  style: textTheme.labelLarge?.copyWith(
                    color: Colors.white,
                  ),
                ),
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
              isSearching ? Icons.search_off_rounded : Icons.account_balance_outlined,
              size: 44,
              color: colorScheme.onSurfaceVariant.withOpacity(0.4),
            ),
            const SizedBox(height: 16),
            Text(
              isSearching ? 'No account found' : 'No bank accounts added yet',
              style: textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              isSearching ? 'Try different search terms' : 'Add a beneficiary account to make a transfer',
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            if (!isSearching) ...[
              const SizedBox(height: 24),
              FilledButton.icon(
                icon: const Icon(Icons.add, size: 18),
                onPressed: _showAddBankAccountBottomSheet,
                label: Text(
                  'ADD NEW ACCOUNT',
                  style: textTheme.labelMedium?.copyWith(
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAccountListItem(BankAccount account, ThemeData theme) {
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Padding(
      padding: EdgeInsets.only(left: 8.0),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(
          horizontal: Device.margin(context),
          vertical: 2,
        ),
        leading: CircleAvatar(
          radius: 20,
          backgroundColor: _getAvatarColor(account.initials),
          child: Text(
            account.initials,
            style: textTheme.labelMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        title: Text(
          account.holderName,
          style: textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text(
          '${account.accountNumber} | ${account.bankName}',
          style: textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.more_vert, size: 18),
          onPressed: () {
            _showAccountOptionsMenu(account);
          },
        ),
        onTap: () {
          // Handle bank account selection
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(
              'Selected account: ${account.holderName}',
              style: textTheme.bodySmall?.copyWith(color: Colors.white),
            ),
            behavior: SnackBarBehavior.floating,
            action: SnackBarAction(
              label: 'PROCEED',
              onPressed: () {
                // Navigate to payment amount screen
              },
            ),
          ));
        },
        dense: true,
      ),
    );
  }

  void _showAccountOptionsMenu(BankAccount account) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: const Text('Edit Account'),
                onTap: () {
                  Navigator.pop(context);
                  // Navigate to edit account screen
                },
              ),
              ListTile(
                leading: const Icon(Icons.share_outlined),
                title: const Text('Share Account Details'),
                onTap: () {
                  Navigator.pop(context);
                  _shareAccountDetails(account);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: const Text('Delete Account'),
                onTap: () {
                  Navigator.pop(context);
                  _showDeleteConfirmationDialog(account);
                },
              ),
              ListTile(
                leading: const Icon(Icons.history),
                title: const Text('Transaction History'),
                onTap: () {
                  Navigator.pop(context);
                  // Navigate to transaction history screen
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // Add this new method for sharing account details
  void _shareAccountDetails(BankAccount account) {
    // In a real app, you would use a package like share_plus to share the text
    // For now, show a snackbar as placeholder
    final shareText = "Bank Account Details:\n"
        "Name: ${account.holderName}\n"
        "Account: ${account.accountNumber}\n"
        "Bank: ${account.bankName}";

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sharing: $shareText'),
        action: SnackBarAction(
          label: 'CLOSE',
          onPressed: () {},
        ),
      ),
    );

    // Implement actual sharing functionality
    // In production, you would use:
    // Share.share(shareText);
  }

  void _showDeleteConfirmationDialog(BankAccount account) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Bank Account'),
        content: Text(
          'Are you sure you want to delete ${account.holderName}\'s account?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('CANCEL'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              // Delete account logic here
              setState(() {
                _bankAccounts.removeWhere((a) => a.holderName == account.holderName && a.accountNumber == account.accountNumber);
                _filteredAccounts = _bankAccounts;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Account deleted')),
              );
            },
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('DELETE'),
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
