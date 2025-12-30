
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_contacts_service/flutter_contacts_service.dart';
import 'package:folomoney/config/colors.dart';
import 'package:folomoney/layout/device.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:folomoney/reactive/blocs/person/person_bloc.dart';
import 'package:get/get.dart';
import 'package:folomoney/app_router.dart';

// Define model classes at top
class RecentContact {
  final String name;
  final String? avatarUrl;
  final String initials;
  final String phoneNumber;

  RecentContact({required this.name, this.avatarUrl, required this.phoneNumber})
      : initials = name.isNotEmpty ? name.trim().split(' ').map((l) => l.isNotEmpty ? l[0] : '').take(2).join().toUpperCase() : '';
}

class AppContact {
  final String firstName;
  final String lastName;
  final String phone;
  final String initials;

  AppContact({required this.firstName, required this.lastName, required this.phone})
      : initials = '${firstName.isNotEmpty ? firstName[0] : ''}${lastName.isNotEmpty ? lastName[0] : ''}'.toUpperCase();

  String get fullName => '$firstName $lastName'.trim();
}

class PayByPhonePage extends StatefulWidget {
  const PayByPhonePage({super.key});

  @override
  State<PayByPhonePage> createState() => _PayByPhonePageState();
}

class _PayByPhonePageState extends State<PayByPhonePage> with SingleTickerProviderStateMixin {
  PermissionStatus _permissionStatus = PermissionStatus.denied;
  List<AppContact> _contacts = [];
  List<AppContact> _filteredContacts = [];
  bool _isLoading = false;
  bool _hasSearched = false;

  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  
  // Change to late final for local bloc instance
  late final PersonBloc _personBloc;

  @override
  void initState() {
    super.initState();

    // Setup animations for interactive UI elements
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeInOut));

    // Check permission immediately on page load
    _checkPermissionAndShowDialog();

    // Setup search listener
    _searchController.addListener(_filterContacts);

    // Create local PersonBloc instance instead of getting from provider
    _personBloc = PersonBloc();
    _personBloc.add(FetchRecentPersonsEvent());
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _searchController.dispose();
    _animationController.dispose();
    _personBloc.close(); // Close the bloc when the page is disposed
    super.dispose();
  }

  // Permission handling
  Future<void> _checkPermissionAndShowDialog() async {
    final status = await Permission.contacts.status;

    // Important: Check if widget is still mounted after async call
    if (!mounted) return;

    setState(() {
      _permissionStatus = status;
    });

    if (status.isGranted) {
      _fetchContacts();
    } else if (status.isPermanentlyDenied) {
      // Permanently denied - show settings dialog directly
      _showSettingsDialog();
    } else {
      // Handle denied, restricted, limited, or not determined states
      // On iOS, initial state is 'notDetermined', on Android it's 'denied'
      _showPermissionDialog();
    }
  }

  Future<void> _showPermissionDialog() async {
    if (!mounted) return;

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.people_alt_rounded, color: kPrimaryLight),
            const SizedBox(width: 12),
            Text('We Need Your Contacts', style: Theme.of(context).textTheme.titleMedium)
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 80,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.5),
                borderRadius: BorderRadius.circular(16),
              ),
              margin: const EdgeInsets.only(bottom: 16),
              child: Center(
                child: Icon(
                  Icons.contacts_rounded,
                  size: 40,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
            Text(
              'To help you send money to your friends faster, we need access to your contacts.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('NOT NOW', style: Theme.of(context).textTheme.labelMedium),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.of(context).pop(true);
              await _requestPermission();
            },
            child: Text('ALLOW ACCESS', style: Theme.of(context).textTheme.labelMedium),
          ),
        ],
      ),
    );
  }

  Future<void> _requestPermission() async {
    final status = await Permission.contacts.request();

    if (!mounted) return;

    setState(() {
      _permissionStatus = status;
    });

    if (status.isGranted) {
      await _fetchContacts();
    } else if (status.isPermanentlyDenied) {
      _showSettingsDialog();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Contact access denied', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white)),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        action: SnackBarAction(
          label: 'TRY AGAIN',
          onPressed: _requestPermission,
        ),
      ));
    }
  }

  void _showSettingsDialog() {
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [Icon(Icons.settings, color: Theme.of(context).colorScheme.error), const SizedBox(width: 12), const Text('Permission Required')],
        ),
        content: const Text(
          'Contact permission was permanently denied. Please go to app settings to enable it.',
          style: TextStyle(fontSize: 14, height: 1.5),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('CANCEL'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              openAppSettings();
            },
            child: const Text('OPEN SETTINGS'),
          ),
        ],
      ),
    );
  }

  // Contact fetching and filtering
  Future<void> _fetchContacts() async {
    if (!_permissionStatus.isGranted) return;

    if (!mounted) return;
    setState(() {
      _isLoading = true;
    });

    try {
      List<ContactInfo> deviceContacts = await FlutterContactsService.getContacts(withThumbnails: false);

      List<AppContact> formattedContacts = [];
      for (var contact in deviceContacts) {
        if ((contact.givenName != null || contact.familyName != null) && contact.phones != null && contact.phones!.isNotEmpty) {
          String phoneNumber = contact.phones?.first.value ?? '';
          formattedContacts.add(AppContact(
            firstName: contact.givenName ?? "",
            lastName: contact.familyName ?? "",
            phone: phoneNumber,
          ));
        }
      }

      // Sort alphabetically
      formattedContacts.sort((a, b) {
        int cmp = a.firstName.toLowerCase().compareTo(b.firstName.toLowerCase());
        if (cmp != 0) return cmp;
        return a.lastName.toLowerCase().compareTo(b.lastName.toLowerCase());
      });

      if (!mounted) return;
      setState(() {
        _contacts = formattedContacts;
        _filteredContacts = formattedContacts;
        _isLoading = false;
      });
    } catch (e) {
      print("Error fetching contacts: $e");
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Error loading contacts: ${e.toString()}'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Theme.of(context).colorScheme.error,
      ));
    }
  }

  void _filterContacts() {
    final query = _searchController.text.toLowerCase();

    setState(() {
      _hasSearched = query.isNotEmpty;

      if (query.isEmpty) {
        _filteredContacts = _contacts;
      } else {
        // Filter by name or phone number
        _filteredContacts = _contacts.where((contact) {
          return contact.fullName.toLowerCase().contains(query) || contact.phone.replaceAll(RegExp(r'[^0-9+]'), '').contains(query);
        }).toList();
      }
    });
  }

  // Contact creation
  void _showAddContactDialog(String phoneNumber) {
    final firstNameController = TextEditingController();
    final lastNameController = TextEditingController();
    final phoneController = TextEditingController(text: phoneNumber);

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
                'Add New Contact',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'Create a contact for this number',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: firstNameController,
                decoration: const InputDecoration(
                  labelText: 'First Name',
                  hintText: 'Enter first name',
                ),
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: lastNameController,
                decoration: const InputDecoration(
                  labelText: 'Last Name',
                  hintText: 'Enter last name',
                ),
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: phoneController,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  hintText: 'Enter phone number',
                ),
                keyboardType: TextInputType.phone,
                readOnly: true,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('CANCEL'),
                  ),
                  const SizedBox(width: 16),
                  FilledButton(
                    onPressed: () async {
                      // Basic validation
                      if (firstNameController.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('First name is required'))
                        );
                        return;
                      }

                      // Create the contact with flutter_contacts_service
                      final newContact = ContactInfo(
                        givenName: firstNameController.text,
                        familyName: lastNameController.text,
                        phones: [ValueItem(label: "mobile", value: phoneController.text)]
                      );

                      try {
                        await FlutterContactsService.addContact(newContact);

                        // Add to our local list
                        final appContact = AppContact(
                          firstName: firstNameController.text,
                          lastName: lastNameController.text,
                          phone: phoneController.text,
                        );

                        setState(() {
                          _contacts.add(appContact);
                          _contacts.sort((a, b) {
                            int cmp = a.firstName.toLowerCase().compareTo(b.firstName.toLowerCase());
                            if (cmp != 0) return cmp;
                            return a.lastName.toLowerCase().compareTo(b.lastName.toLowerCase());
                          });

                          _filteredContacts = _contacts;
                        });

                        _phoneController.text = phoneController.text;

                        if (mounted) {
                          Navigator.pop(context);
                          
                          // Navigate to person history page with the new contact
                          final fullName = '${firstNameController.text} ${lastNameController.text}'.trim();
                          final phone = phoneController.text.replaceAll(RegExp(r'[^0-9+]'), '');
                          
                          Get.toNamed(AppRouter.personHistoryRoute, parameters: {
                            'personName': fullName,
                            'phoneNumber': phone
                          });
                        }
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Error saving contact: ${e.toString()}'),
                                behavior: SnackBarBehavior.floating,
                                backgroundColor: Theme.of(context).colorScheme.error,
                              )
                          );
                        }
                      }
                    },
                    child: const Text('SAVE CONTACT'),
                  ),
                ],
              ),
            ],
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

    return BlocProvider.value(
      value: _personBloc, // Provide the local bloc to the widget tree
      child: Scaffold(
        appBar: AppBar(
          title: Text('Pay Contact or Number', style: textTheme.titleMedium),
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
        body: RefreshIndicator(
          onRefresh: _fetchContacts,
          color: kPrimaryLight,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // Header with search - UPDATED
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: Device.margin(context)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),
                      // Text(
                      //   'Pay to any user',
                      //   style: textTheme.bodyMedium?.copyWith(
                      //     color: colorScheme.onSurfaceVariant
                      //   ),
                      // ),
                      // const SizedBox(height: 8),

                      // Updated search field - more rounded, no prefix, no icon
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(28), // Increased roundness
                          color: colorScheme.surfaceVariant.withOpacity(0.2),
                          border: Border.all(color: colorScheme.outline.withOpacity(0.3), width: 1),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: 'Pay by name or phone number',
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

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),

              // Recents section - UPDATED
              SliverToBoxAdapter(
                child: _hasSearched
                    ? Container()
                    : Padding(
                        padding: EdgeInsets.symmetric(horizontal: Device.margin(context)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Recents',
                              style: textTheme.titleSmall,
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              height: 90, // Reduced height
                              child: BlocBuilder<PersonBloc, PersonState>(
                                bloc: _personBloc,
                                builder: (context, state) {
                                  if (state is FetchingRecentPersonsState) {
                                    return Center(
                                      child: SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(strokeWidth: 2, color: colorScheme.primary),
                                      ),
                                    );
                                  } else if (state is RecentPersonsFetchedState) {
                                    final persons = state.persons;

                                    if (persons.isEmpty) {
                                      return Center(
                                        child: Text(
                                          'People you pay will appear here',
                                          style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                                        ),
                                      );
                                    }

                                    return ListView.separated(
                                      scrollDirection: Axis.horizontal,
                                      itemCount: persons.length,
                                      separatorBuilder: (context, index) => const SizedBox(width: 12),
                                      itemBuilder: (context, index) {
                                        // Convert Person model to RecentContact model
                                        final recentContact = RecentContact(
                                          name: persons[index].name,
                                            phoneNumber: persons[index].phoneNumber
                                          // We could also use avatarUrl from API if available
                                        );
                                        return _buildAnimatedContactItem(recentContact, theme);
                                      },
                                    );
                                  } else if (state is FetchingRecentPersonsErrorState) {
                                    return Center(
                                      child: Text(
                                        'Could not load recent contacts',
                                        style: textTheme.bodySmall?.copyWith(color: colorScheme.error),
                                      ),
                                    );
                                  } else {
                                    // Initial or other states
                                    return Center(
                                      child: Text(
                                        'People you pay will appear here',
                                        style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                                      ),
                                    );
                                  }
                                },
                              ),
                            ),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
              ),

              // Contacts section title - UPDATED
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: Device.margin(context)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _hasSearched ? 'Search Results' : 'Contacts',
                        style: textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),

              // Contacts list
              _buildContactsList(theme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedContactItem(RecentContact recent, ThemeData theme) {
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return GestureDetector(
      onTap: () {
        // Navigate to enter amount page with contact details
        Get.toNamed(AppRouter.personHistoryRoute, parameters: {'personName': recent.name, 'phoneNumber': recent.phoneNumber});
      },
      onTapDown: (_) => _animationController.forward(),
      onTapUp: (_) => _animationController.reverse(),
      onTapCancel: () => _animationController.reverse(),
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: child,
          );
        },
        child: SizedBox(
          width: 65, // Reduced width
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: colorScheme.primary.withOpacity(0.15),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: CircleAvatar(
                  radius: 25, // Reduced size
                  backgroundColor: _getAvatarColor(recent.initials),
                  backgroundImage: recent.avatarUrl != null ? NetworkImage(recent.avatarUrl!) : null,
                  child: recent.avatarUrl == null
                      ? Text(
                          recent.initials,
                          style: textTheme.labelLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                recent.name,
                style: textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContactsList(ThemeData theme) {
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    // Handle permission not granted
    if (!_permissionStatus.isGranted) {
      return SliverFillRemaining(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(Device.margin(context)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 100, // Reduced size
                  height: 100, // Reduced size
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer.withOpacity(0.4),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.contacts_rounded,
                    size: 44, // Reduced size
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Contact Access Needed',
                  style: textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  'Enable contact access to easily pay your friends and family',
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                FilledButton.icon(icon: const Icon(Icons.check_circle_outline, size: 16), onPressed: _requestPermission, label: Text('ENABLE ACCESS')),
                if (_permissionStatus.isPermanentlyDenied) ...[
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _showSettingsDialog,
                    child: Text('OPEN SETTINGS', style: textTheme.labelMedium),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    // Handle loading state
    if (_isLoading) {
      return const SliverFillRemaining(
        child: Center(
          child: CircularProgressIndicator(strokeWidth: 2.5),
        ),
      );
    }

    // Handle empty search results
    final contactsToShow = _filteredContacts;

    if (contactsToShow.isEmpty) {
      // No contacts found - could be empty list or search with no results
      if (_hasSearched) {
        // Search yielded no results - show option to create contact
        final searchQuery = _searchController.text.trim();
        bool isPhone = RegExp(r'^\+?[0-9]{8,}$').hasMatch(searchQuery);

        return SliverFillRemaining(
            child: Center(
                child: Padding(
                    padding: EdgeInsets.all(Device.margin(context)),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Icon(
                        Icons.search_off_rounded,
                        size: 44, // Reduced size
                        color: colorScheme.onSurfaceVariant.withOpacity(0.4),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No contacts found',
                        style: textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isPhone ? 'No contact found with this number' : 'Try a different search term',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      if (isPhone)
                        FilledButton.icon(
                            icon: const Icon(Icons.person_add, size: 16), onPressed: () => _showAddContactDialog(searchQuery), label: Text('ADD NEW CONTACT'))
                    ]))));
      } else {
        // Empty contacts list
        return SliverFillRemaining(
          child: Center(
              child: Padding(
                  padding: EdgeInsets.all(Device.margin(context)),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(
                      Icons.people_outline_rounded,
                      size: 44, // Reduced size
                      color: colorScheme.onSurfaceVariant.withOpacity(0.4),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No contacts available',
                      style: textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 8),
                    Text('Add contacts to your phone to see them here',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center)
                  ]))),
        );
      }
    }

    // Show contacts list
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final contact = contactsToShow[index];
          return _buildContactListItem(contact, theme);
        },
        childCount: contactsToShow.length,
      ),
    );
  }

  Widget _buildContactListItem(AppContact contact, ThemeData theme) {
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return ListTile(
      contentPadding: EdgeInsets.symmetric(
        horizontal: Device.margin(context),
        vertical: 2, // Reduced padding
      ),
      leading: Hero(
        tag: 'contact_${contact.phone}',
        child: CircleAvatar(
          radius: 20, // Reduced size
          backgroundColor: _getAvatarColor(contact.initials),
          child: Text(
            contact.initials,
            style: textTheme.labelMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
      title: Text(
        contact.fullName,
        style: textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        contact.phone,
        style: textTheme.bodySmall?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
      ),
      onTap: () {
        final cleanedPhone = contact.phone.replaceAll(RegExp(r'[^0-9+]'), '');
        _phoneController.text = cleanedPhone;
        _searchController.text = contact.fullName;
        
        // Navigate to person history
        Get.toNamed(AppRouter.personHistoryRoute, parameters: {
          'personName': contact.fullName,
          'phoneNumber': cleanedPhone
        });
      },
      trailing: Icon(
        Icons.arrow_forward_ios_rounded,
        size: 14,
        color: colorScheme.primary,
      ),
      dense: true, // Makes the ListTile more compact
    );
  }

  // Helper to pick a color for the avatar based on initials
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

  Future<void> _showContactPicker() async {
    // Ensure contacts are loaded
    if (_contacts.isEmpty && !_isLoading) {
      await _fetchContacts();
    }

    if (!mounted) return;

    // Modern, Gen Z-friendly contact picker with search
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: Column(
          children: [
            // Handle and title
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(top: 12, bottom: 12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.4),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Text(
                    'Select Contact',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            // Search box
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search contacts',
                  prefixIcon: const Icon(Icons.search, size: 18),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  hintStyle: Theme.of(context).textTheme.bodySmall,
                ),
                style: Theme.of(context).textTheme.bodyMedium,
                onChanged: (value) {
                  // Filter contacts based on search
                  if (value.isEmpty) {
                    setState(() {
                      _filteredContacts = _contacts;
                    });
                  } else {
                    setState(() {
                      _filteredContacts = _contacts.where((contact) {
                        return contact.fullName.toLowerCase().contains(value.toLowerCase()) || contact.phone.contains(value);
                      }).toList();
                    });
                  }
                },
              ),
            ),

            // Contacts list
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(strokeWidth: 2.5))
                  : _contacts.isEmpty
                      ? Center(
                          child: Text(
                            'No contacts found',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        )
                      : ListView.builder(
                          itemCount: _filteredContacts.length,
                          itemBuilder: (context, index) {
                            final contact = _filteredContacts[index];
                            return ListTile(
                              dense: true,
                              leading: CircleAvatar(
                                radius: 18,
                                backgroundColor: _getAvatarColor(contact.initials),
                                child: Text(
                                  contact.initials,
                                  style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Colors.white),
                                ),
                              ),
                              title: Text(contact.fullName, style: Theme.of(context).textTheme.bodyMedium),
                              subtitle: Text(contact.phone, style: Theme.of(context).textTheme.bodySmall),
                              onTap: () {
                                _phoneController.text = contact.phone.replaceAll(RegExp(r'[^0-9+]'), '');
                                _searchController.text = contact.fullName;
                                Navigator.pop(context);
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
}
