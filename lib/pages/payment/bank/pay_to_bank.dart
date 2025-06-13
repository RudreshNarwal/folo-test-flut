import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:folomoney/config/colors.dart';
import 'package:folomoney/config/utils.dart';
import 'package:folomoney/layout/device.dart';
import 'package:folomoney/models/beneficiary_response.dart';
import 'package:folomoney/reactive/blocs/bank/bank_bloc.dart';
import 'package:folomoney/utilities/get_folo.dart';
import 'package:get/get.dart';
import 'package:folomoney/app_router.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

class PayToBankPage extends StatefulWidget {
  const PayToBankPage({super.key});

  @override
  State<PayToBankPage> createState() => _PayToBankPageState();
}

class _PayToBankPageState extends State<PayToBankPage> with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  late AnimationController _animationController;

  // Add BankBloc instance
  late final BankBloc _bankBloc;
  bool _isUpdatingBankFields = false;

  // Form controllers
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _accountNumberController = TextEditingController();
  final _bankCodeController = TextEditingController();
  final _branchCodeController = TextEditingController();
  final _bankNameController = TextEditingController();
  final _nicknameController = TextEditingController();

  @override
  void initState() {
    super.initState();

    // Setup animation controller
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    // Initialize BankBloc
    _bankBloc = BankBloc();
    _bankBloc.add(FetchBeneficiariesEvent());
    _bankCodeController.addListener(_onBankCodeChanged);
    _bankNameController.addListener(_onBankNameChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _animationController.dispose();
    _nameController.dispose();
    _accountNumberController.dispose();
    _bankCodeController.removeListener(_onBankCodeChanged);
    _bankCodeController.dispose();
    _branchCodeController.dispose();
    _bankNameController.removeListener(_onBankNameChanged);
    _bankNameController.dispose();
    _nicknameController.dispose();
    _bankBloc.close();
    super.dispose();
  }

  void _onBankCodeChanged() {
    if (_isUpdatingBankFields) return;
    _isUpdatingBankFields = true;

    final code = _bankCodeController.text;
    String? bankName;
    if (code.isNotEmpty) {
      bankCodes.forEach((key, value) {
        if (value == code) {
          bankName = key;
        }
      });
    }

    if (bankName != null) {
      if (_bankNameController.text != bankName) {
        _bankNameController.text = bankName!;
      }
    } else {
      _bankNameController.clear();
    }
    _isUpdatingBankFields = false;
  }

  void _onBankNameChanged() {
    if (_isUpdatingBankFields) return;
    _isUpdatingBankFields = true;

    final name = _bankNameController.text;
    if (name.isEmpty) {
      _bankCodeController.clear();
    } else {
      final code = bankCodes[name];
      if (code != null) {
        if (_bankCodeController.text != code) {
          _bankCodeController.text = code;
        }
      }
    }
    _isUpdatingBankFields = false;
  }

  // Filter beneficiaries based on search query
  List<BeneficiaryResponse> _getFilteredBeneficiaries(List<BeneficiaryResponse> beneficiaries) {
    final query = _searchController.text.toLowerCase();

      if (query.isEmpty) {
      return beneficiaries;
    }
    
    return beneficiaries.where((beneficiary) {
      return beneficiary.accountHolderName.toLowerCase().contains(query) || 
             beneficiary.accountNumber.contains(query) || 
             beneficiary.bankName.toLowerCase().contains(query) ||
             beneficiary.nickname.toLowerCase().contains(query);
        }).toList();
  }

  void _showBankPicker(StateSetter setState) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        String searchQuery = "";
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter sheetSetState) {
            final filteredBanks = bankCodes.keys.where((bankName) {
              return bankName.toLowerCase().contains(searchQuery.toLowerCase());
            }).toList();

            return Container(
              height: MediaQuery.of(context).size.height * 0.85,
              padding: const EdgeInsets.only(top: 16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Text('Select Bank', style: Theme.of(context).textTheme.titleLarge),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: TextField(
                      autofocus: true,
                      onChanged: (value) {
                        sheetSetState(() {
                          searchQuery = value;
                        });
                      },
                      decoration: InputDecoration(
                        hintText: 'Search for a bank by name',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView.builder(
                      itemCount: filteredBanks.length,
                      itemBuilder: (context, index) {
                        final bankName = filteredBanks[index];
                        final bankCode = bankCodes[bankName];
                        return ListTile(
                          title: Text(bankName),
                          subtitle: Text('Code: $bankCode'),
                          onTap: () {
                            setState(() {
                              _bankNameController.text = bankName;
                            });
                            Navigator.pop(context);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showAddBankAccountBottomSheet() {
    // Reset form controllers when opening the form
    _nameController.clear();
    _accountNumberController.clear();
    _bankCodeController.clear();
    _branchCodeController.clear();
    _bankNameController.clear();
    _nicknameController.clear();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => BlocListener<BankBloc, BankState>(
        bloc: _bankBloc,
        listener: (context, state) {
          if (state is BeneficiaryAddedState) {
            Navigator.pop(context);
            GetFolo.successSnackBar(context, content: 'Bank account added successfully');
          } else if (state is AddingBeneficiaryErrorState) {
            GetFolo.errorSnackBar(context, content: state.message);
          }
        },
        child: StatefulBuilder(builder: (context, setState) {
          return Container(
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
            child: SingleChildScrollView(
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
                      prefixIcon: Icon(
                        Icons.person_outline,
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
                      prefixIcon: Icon(
                        Icons.credit_card_outlined,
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
                        controller: _bankNameController,
                        readOnly: true,
                        onTap: () => _showBankPicker(setState),
                    decoration: InputDecoration(
                          labelText: 'Bank Name',
                          hintText: 'Select bank name',
                      prefixIcon: Icon(
                            Icons.account_balance,
                        color: Theme.of(context).colorScheme.primary.withOpacity(0.8),
                      ),
                          suffixIcon: const Icon(Icons.arrow_drop_down),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                            return 'Bank name is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                        controller: _bankCodeController,
                    decoration: InputDecoration(
                          labelText: 'Bank Code',
                          hintText: 'Enter bank code',
                      prefixIcon: Icon(
                            Icons.account_balance_outlined,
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
                          hintText: 'Enter branch code',
                        prefixIcon: Icon(
                            Icons.business_outlined,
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
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _nicknameController,
                      decoration: InputDecoration(
                        labelText: 'Nickname (Optional)',
                        hintText: 'Enter a nickname for this account',
                        prefixIcon: Icon(
                          Icons.label_outline,
                          color: Theme.of(context).colorScheme.primary.withOpacity(0.8),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      textCapitalization: TextCapitalization.words,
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
                        BlocBuilder<BankBloc, BankState>(
                          bloc: _bankBloc,
                          builder: (context, state) {
                            final isLoading = state is AddingBeneficiaryState;
                            return FilledButton.icon(
                              icon: isLoading 
                                    ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(Icons.check, size: 18),
                                onPressed: isLoading
                                    ? null
                                    : () {
                          // Validate form before proceeding
                          if (_formKey.currentState!.validate()) {
                            // Save form data
                            _formKey.currentState!.save();
              
                                  // Add beneficiary via bloc
                                  _bankBloc.add(AddBeneficiaryEvent(
                                    accountHolderName: _nameController.text.trim(),
                                    accountNumber: _accountNumberController.text.trim(),
                                    bankCode: _bankCodeController.text.trim(),
                                    branchCode: _branchCodeController.text.trim(),
                                    bankName: _bankNameController.text.trim(),
                                    branchName: '', // Default value since branch name is removed from form
                                            nickname: _nicknameController.text.trim().isEmpty ? _nameController.text.trim() : _nicknameController.text.trim(),
                                  ));
                                }
                              },
                              label: Text(isLoading ? 'Adding...' : 'Add Account'),
                              style: FilledButton.styleFrom(
                                backgroundColor: kPrimaryLight,
                                minimumSize: const Size(120, 45),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
            ),
            ),
          ),
          );
        }),
      ),
    );
  }

  void _showEditBankAccountBottomSheet(BeneficiaryResponse beneficiary) {
    // Pre-fill form controllers with existing data
    _nameController.text = beneficiary.accountHolderName;
    _accountNumberController.text = beneficiary.accountNumber;
    _bankCodeController.text = beneficiary.bankCode;
    _branchCodeController.text = beneficiary.branchCode;
    _bankNameController.text = beneficiary.bankName;
    _nicknameController.text = beneficiary.nickname;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => BlocListener<BankBloc, BankState>(
        bloc: _bankBloc,
        listener: (context, state) {
          if (state is BeneficiaryUpdatedState) {
                          Navigator.pop(context);
            GetFolo.successSnackBar(context, content: 'Bank account updated successfully');
          } else if (state is UpdatingBeneficiaryErrorState) {
            GetFolo.errorSnackBar(context, content: state.message);
          }
        },
        child: StatefulBuilder(builder: (context, setState) {
          return Container(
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
                    'Edit Bank Account',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Update account details',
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
                      prefixIcon: Icon(
                        Icons.person_outline,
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
                      prefixIcon: Icon(
                        Icons.credit_card_outlined,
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
                      controller: _bankNameController,
                      readOnly: true,
                      onTap: () => _showBankPicker(setState),
                    decoration: InputDecoration(
                        labelText: 'Bank Name',
                        hintText: 'Select bank name',
                      prefixIcon: Icon(
                          Icons.account_balance,
                        color: Theme.of(context).colorScheme.primary.withOpacity(0.8),
                      ),
                        suffixIcon: const Icon(Icons.arrow_drop_down),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                          return 'Bank name is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                      controller: _bankCodeController,
                    decoration: InputDecoration(
                        labelText: 'Bank Code',
                        hintText: 'Enter bank code',
                      prefixIcon: Icon(
                          Icons.account_balance_outlined,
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
                        hintText: 'Enter branch code',
                      prefixIcon: Icon(
                          Icons.business_outlined,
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
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _nicknameController,
                    decoration: InputDecoration(
                      labelText: 'Nickname (Optional)',
                      hintText: 'Enter a nickname for this account',
                      prefixIcon: Icon(
                        Icons.label_outline,
                        color: Theme.of(context).colorScheme.primary.withOpacity(0.8),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    textCapitalization: TextCapitalization.words,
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
                      BlocBuilder<BankBloc, BankState>(
                        bloc: _bankBloc,
                        builder: (context, state) {
                          final isLoading = state is UpdatingBeneficiaryState;
                          return FilledButton.icon(
                            icon: isLoading 
                                  ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.check, size: 18),
                              onPressed: isLoading
                                  ? null
                                  : () {
                              // Validate form before proceeding
                              if (_formKey.currentState!.validate()) {
                                // Save form data
                                _formKey.currentState!.save();

                                // Update beneficiary via bloc
                                _bankBloc.add(UpdateBeneficiaryEvent(
                                  beneficiaryId: beneficiary.id!,
                                  accountHolderName: _nameController.text.trim(),
                                  accountNumber: _accountNumberController.text.trim(),
                                  bankCode: _bankCodeController.text.trim(),
                                  branchCode: _branchCodeController.text.trim(),
                                  bankName: _bankNameController.text.trim(),
                                  branchName: beneficiary.branchName, // Keep existing branch name
                                          nickname: _nicknameController.text.trim().isEmpty ? _nameController.text.trim() : _nicknameController.text.trim(),
                          ));
                        }
                      },
                            label: Text(isLoading ? 'Updating...' : 'Update Account'),
                      style: FilledButton.styleFrom(
                        backgroundColor: kPrimaryLight,
                        minimumSize: const Size(120, 45),
                      ),
                          );
                        },
                    ),
                  ],
                ),
              ],
              ),
            ),
          ),
          );
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return BlocProvider.value(
      value: _bankBloc,
      child: Scaffold(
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
                child: Row(children: [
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
                      child: Text('Bank transfer make easy instant, Secure & Reliable',
                          style: textTheme.bodyMedium?.copyWith(color: kPrimaryLight.withOpacity(0.8), fontWeight: FontWeight.w500))),
                  const SizedBox(width: 8),
                  Icon(Icons.email_outlined, size: 18, color: kPrimaryLight)
                ])),

            Expanded(
                child: BlocBuilder<BankBloc, BankState>(
                  bloc: _bankBloc,
                  builder: (context, state) {
                    if (state is FetchingBeneficiariesState) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: kPrimaryLight,
                            ),
                            const SizedBox(height: 24),
                            Text(
                              'Loading bank accounts...',
                              style: textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      );
                    } else if (state is FetchingBeneficiariesErrorState) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 64,
                              color: colorScheme.error,
                            ),
                            const SizedBox(height: 24),
                            Text(
                              'Error loading accounts',
                              style: textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 32),
                              child: Text(
                                state.message,
                                textAlign: TextAlign.center,
                                style: textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                            const SizedBox(height: 32),
                            FilledButton.icon(
                              onPressed: () {
                                _bankBloc.add(FetchBeneficiariesEvent());
                              },
                              icon: Icon(Icons.refresh_rounded),
                              label: Text('Try Again'),
                            ),
                          ],
                        ),
                      );
                    } else if (state is BeneficiariesFetchedState) {
                      final filteredBeneficiaries = _getFilteredBeneficiaries(state.beneficiaries);
                      
                      return CustomScrollView(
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
                                  onChanged: (value) {
                                    setState(() {});
                                  },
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
                          filteredBeneficiaries.isEmpty
                          ? SliverFillRemaining(
                              child: _buildEmptyState(theme),
                            )
                          : SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                      final beneficiary = filteredBeneficiaries[index];
                                      return _buildBeneficiaryListItem(beneficiary, theme);
                                },
                                    childCount: filteredBeneficiaries.length,
                              ),
                            ),
                ],
                      );
                    } else {
                      return _buildEmptyState(theme);
                    }
                  },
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
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    final isSearching = _searchController.text.isNotEmpty;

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

  Widget _buildBeneficiaryListItem(BeneficiaryResponse beneficiary, ThemeData theme) {
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    // Generate initials from account holder name
    final initials = beneficiary.accountHolderName.isNotEmpty 
        ? beneficiary.accountHolderName.trim().split(' ').map((l) => l.isNotEmpty ? l[0] : '').take(2).join().toUpperCase() 
        : '';

    return Padding(
      padding: EdgeInsets.only(left: 8.0),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(
          horizontal: Device.margin(context),
          vertical: 2,
        ),
        leading: CircleAvatar(
          radius: 20,
          backgroundColor: _getAvatarColor(initials),
          child: Text(
            initials,
            style: textTheme.labelMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        title: Text(
          beneficiary.nickname.isNotEmpty ? beneficiary.nickname : beneficiary.accountHolderName,
          style: textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text(
          '${_maskAccountNumber(beneficiary.accountNumber)} | ${beneficiary.bankName}',
          style: textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.more_vert, size: 18),
          onPressed: () {
            _showBeneficiaryOptionsMenu(beneficiary);
          },
        ),
        onTap: () {
          // Navigate to payment amount screen after a short delay
            Get.toNamed(AppRouter.enterAmountPageRoute, parameters: {
              'name': beneficiary.accountHolderName,
              'phoneNumber': beneficiary.accountNumber, // Using account number as identifier
              'beneficiaryId': beneficiary.id.toString(),
              'bankName': beneficiary.bankName,
              'paymentType': 'bank', // Indicate this is a bank transfer
            });
        },
        dense: true,
      ),
    );
  }

  String _maskAccountNumber(String accountNumber) {
    if (accountNumber.length <= 4) {
      return accountNumber;
    }
    
    final lastFour = accountNumber.substring(accountNumber.length - 4);
    final maskedPart = '*' * (accountNumber.length - 4);
    return '$maskedPart$lastFour';
  }

  void _showBeneficiaryOptionsMenu(BeneficiaryResponse beneficiary) {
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
                  _showEditBankAccountBottomSheet(beneficiary);
                },
              ),
              ListTile(
                leading: const Icon(Icons.share_outlined),
                title: const Text('Share Account Details'),
                onTap: () {
                  Navigator.pop(context);
                  _shareAccountDetails(beneficiary);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: const Text('Delete Account'),
                onTap: () {
                  Navigator.pop(context);
                  _showDeleteConfirmationDialog(beneficiary);
                },
              ),
              if (beneficiary.lastUsed != null) ...[
              ListTile(
                leading: const Icon(Icons.history),
                  title: const Text('Last Used'),
                  subtitle: Text(
                    DateFormat('MMM dd, yyyy').format(DateTime.parse(beneficiary.lastUsed!)),
                  ),
                  enabled: false,
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  void _shareAccountDetails(BeneficiaryResponse beneficiary) {
    // Format the bank details in a readable way
    final String shareText = '''
BANK ACCOUNT DETAILS

Account Holder: ${beneficiary.accountHolderName}
Account Number: ${beneficiary.accountNumber}
Bank Name: ${beneficiary.bankName}
Bank Code: ${beneficiary.bankCode}
Branch Code: ${beneficiary.branchCode}
${beneficiary.nickname.isNotEmpty && beneficiary.nickname != beneficiary.accountHolderName ? 'Nickname: ${beneficiary.nickname}\n' : ''}
Sent via Folo Money
    ''';

    // Share the text using share_plus
    Share.share(
      shareText.trim(),
      subject: 'Bank Account Details - ${beneficiary.accountHolderName}',
    );
  }

  void _showDeleteConfirmationDialog(BeneficiaryResponse beneficiary) {
    showDialog(
      context: context,
      builder: (dialogContext) => BlocListener<BankBloc, BankState>(
        bloc: _bankBloc,
        listener: (context, state) {
          if (state is BeneficiaryRemovedState) {
            Navigator.of(dialogContext).pop();
            GetFolo.successSnackBar(context, content: 'Account deleted successfully');
          } else if (state is RemovingBeneficiaryErrorState) {
            Navigator.of(dialogContext).pop();
            GetFolo.errorSnackBar(context, content: state.message);
          }
        },
        child: AlertDialog(
        title: const Text('Delete Bank Account'),
        content: Text(
            'Are you sure you want to delete ${beneficiary.accountHolderName}\'s account?',
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('CANCEL'),
          ),
            BlocBuilder<BankBloc, BankState>(
              bloc: _bankBloc,
              builder: (context, state) {
                final isDeleting = state is RemovingBeneficiaryState;
                return FilledButton(
                  onPressed: isDeleting ? null : () {
                    if (beneficiary.id != null) {
                      _bankBloc.add(RemoveBeneficiaryEvent(beneficiary.id!));
                    }
            },
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
                  child: isDeleting 
                      ? SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('DELETE'),
                );
              },
            ),
          ],
        ),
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
