import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:folomoney/config/colors.dart';
import 'package:folomoney/layout/device.dart';
import 'package:folomoney/models/country_response.dart';
import 'package:folomoney/models/state_response.dart';
import 'package:folomoney/reactive/blocs/master/master_bloc.dart';
import 'package:folomoney/reactive/blocs/user/user_bloc.dart';
import 'package:folomoney/utilities/get_folo.dart';
import 'package:folomoney/widgets/folo_button.dart';
import 'package:folomoney/widgets/loader.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';
import 'package:folomoney/app_router.dart';
import 'package:animate_do/animate_do.dart';
import 'package:folomoney/utilities/helper.dart';

class BridgeAddress extends StatefulWidget {
  final PageController pageController;

  const BridgeAddress({
    super.key,
    required this.pageController,
  });

  @override
  State<BridgeAddress> createState() => _BridgeAddressState();
}

class _BridgeAddressState extends State<BridgeAddress> {
  final GlobalKey<FormBuilderState> _formKey = GlobalKey<FormBuilderState>();
  bool _isSubmitting = false;

  List<CountryResponse> _countries = [];
  List<StateResponse> _states = [];
  CountryResponse? _selectedCountry;
  StateResponse? _selectedState;
  final TextEditingController _countrySearchController = TextEditingController();
  final TextEditingController _stateSearchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _prefillAddressData();
  }

  void _prefillAddressData() {
    final address = GetFolo.user().address;
    if (address != null && address.countryMaster != null) {
      // We'll set the selected country after countries are loaded
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _findAndSetCountryById(address.countryMaster!);
        }
      });
    }
  }

  void _findAndSetCountryById(int countryId) {
    try {
      final country = _countries.firstWhere(
        (c) => c.id == countryId,
      );
      setState(() {
        _selectedCountry = country;
      });
      // Load states for this country
      context.read<MasterBloc>().add(FetchStatesEvent(countryId: country.id));
    } catch (e) {
      // Country not found, do nothing
    }
  }

  void _findAndSetCountryByName(String countryName) {
    try {
      final country = _countries.firstWhere(
        (c) => c.name.toLowerCase().trim() == countryName.toLowerCase().trim(),
        orElse: () => _countries.firstWhere(
          (c) => c.code.toLowerCase().trim() == countryName.toLowerCase().trim(),
        ),
      );
      setState(() {
        _selectedCountry = country;
      });
      // Load states for this country
      context.read<MasterBloc>().add(FetchStatesEvent(countryId: country.id));
    } catch (e) {
      // Country not found, do nothing
    }
  }

  void _findAndSetStateByName(String stateName) {
    try {
      final address = GetFolo.user().address;
      if (address != null && address.stateMaster != null) {
        final state = _states.firstWhere(
          (s) => s.id == address.stateMaster,
        );
        setState(() {
          _selectedState = state;
        });
      }
    } catch (e) {
      // State not found, do nothing
    }
  }

  void _showCountryPicker() {
    final parentContext = context; // Store parent context to access MasterBloc
    
    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (bottomSheetContext) {
          return StatefulBuilder(builder: (statefulContext, setModalState) {
            final filteredCountries = _countries.where((country) {
              return country.name.toLowerCase().contains(_countrySearchController.text.toLowerCase());
            }).toList();

            return Container(
                height: MediaQuery.of(bottomSheetContext).size.height * 0.7,
                padding: const EdgeInsets.all(16),
                child: Column(children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Select Country',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        onPressed: () => Get.back(),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _countrySearchController,
                    decoration: InputDecoration(
                      hintText: 'Search countries...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onChanged: (value) => setModalState(() {}),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                      child: ListView.builder(
                          itemCount: filteredCountries.length,
                          itemBuilder: (listContext, index) {
                            final country = filteredCountries[index];
                            return ListTile(
                                title: Text(country.name),
                                trailing: _selectedCountry?.id == country.id ? Icon(Icons.check, color: kPrimaryLight) : null,
                                onTap: () {
                                  setState(() {
                                    _selectedCountry = country;
                                    _selectedState = null; // Reset state when country changes
                                    _states.clear();
                                  });
                                  // Use parent context to access MasterBloc
                                  parentContext.read<MasterBloc>().add(FetchStatesEvent(countryId: country.id));
                                  Get.back();
                                });
                          }))
                ]));
          });
        });
  }

  void _showStatePicker() {
    if (_states.isEmpty) return;

    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (bottomSheetContext) {
          return StatefulBuilder(builder: (statefulContext, setModalState) {
            final filteredStates = _states.where((state) {
              return state.name.toLowerCase().contains(_stateSearchController.text.toLowerCase());
            }).toList();

            return Container(
                height: MediaQuery.of(bottomSheetContext).size.height * 0.7,
                padding: const EdgeInsets.all(16),
                child: Column(children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Select State/Province',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        onPressed: () => Get.back(),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _stateSearchController,
                    decoration: InputDecoration(
                      hintText: 'Search states...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onChanged: (value) => setModalState(() {}),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                      child: ListView.builder(
                          itemCount: filteredStates.length,
                          itemBuilder: (listContext, index) {
                            final state = filteredStates[index];
                            return ListTile(
                                title: Text(state.name),
                                trailing: _selectedState?.id == state.id ? Icon(Icons.check, color: kPrimaryLight) : null,
                                onTap: () {
                                  setState(() {
                                    _selectedState = state;
                                  });
                                  Get.back();
                                });
                          }))
                ]));
          });
        });
  }

  void _submitAddress() async {
    if (_formKey.currentState!.saveAndValidate() && _selectedCountry != null) {
      setState(() {
        _isSubmitting = true;
      });

      final formData = _formKey.currentState!.value;

      try {
        // Update user with address data - backend expects address as separate object
        BlocProvider.of<UserBloc>(context).add(
          UpdateUserEvent(data: {
            'address': {
              'address_type': 'PRIMARY',
              'line1': formData['line1'],
              'line2': formData['line2'],
              'city': formData['city'],
              'state': _selectedState?.name ?? formData['state'],
              'code': formData['code'],
              'country': _selectedCountry!.name,
              'country_master': _selectedCountry!.id,
              'state_master': _selectedState?.id,
            }
          }),
        );
      } catch (e) {
        setState(() {
          _isSubmitting = false;
        });
        _showErrorDialog('Failed to update address: ${e.toString()}');
      }
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return FadeInUp(
          duration: const Duration(milliseconds: 500),
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            contentPadding: const EdgeInsets.all(24),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.check_circle_outline_rounded,
                    color: Colors.green.shade400,
                    size: 80,
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    "You're All Set! 🚀",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Your international wallet is ready. Time to conquer the world!',
                    style: TextStyle(
                      fontSize: 16,
                      color: Color(0xff64748B),
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  _buildFeatureHighlight(
                    icon: Icons.flash_on,
                    text: 'Global transfers at lightning speed',
                  ),
                  const SizedBox(height: 8),
                  _buildFeatureHighlight(
                    icon: Icons.shield_moon,
                    text: 'Bank-level security to keep your funds safe',
                  ),
                  const SizedBox(height: 8),
                  _buildFeatureHighlight(
                    icon: Icons.local_offer,
                    text: 'The lowest fees in the universe (probably)',
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Get.offAllNamed(AppRouter.homePageRoute),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPrimaryLight,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text("Let's Go!", style: TextStyle(fontSize: 16)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFeatureHighlight({required IconData icon, required String text}) {
    return Row(
      children: [
        Icon(icon, color: kPrimaryLight, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 14),
          ),
        ),
      ],
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return FadeInUp(
          duration: const Duration(milliseconds: 500),
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            contentPadding: const EdgeInsets.all(24),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    color: Colors.red.shade400,
                    size: 80,
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Oops! Something Went Wrong',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    "We couldn't complete your setup at this time. Please check your connection and try again.",
                    style: TextStyle(
                      fontSize: 16,
                      color: Color(0xff64748B),
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        _submitAddress();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPrimaryLight,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Try Again', style: TextStyle(fontSize: 16)),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () {
                        // Open WhatsApp support chat
                        Helper.launchWhatsapp(); // Replace with your support number
                      },
                      child: const Text('Contact Support'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final address = GetFolo.user().address;

    return MultiBlocListener(
      listeners: [
        BlocListener<UserBloc, UserState>(
          listener: (context, state) {
            if (state is UserUpdatedState) {
              // Address updated, now create Bridge customer
              context.read<UserBloc>().add(CreateBridgeCustomerEvent());
            } else if (state is BridgeCustomerCreatedState) {
              setState(() {
                _isSubmitting = false;
              });
              _showSuccessDialog();
            } else if (state is UpdatingUserErrorState || state is CreatingBridgeCustomerErrorState) {
              setState(() {
                _isSubmitting = false;
              });
              final message = state is UpdatingUserErrorState ? state.message : (state as CreatingBridgeCustomerErrorState).message;
              _showErrorDialog(message);
            }
          },
        ),
        BlocListener<MasterBloc, MasterState>(
          listener: (context, state) {
            if (state is CountriesLoaded) {
              setState(() {
                _countries = state.countries;
              });
              _prefillAddressData();
            } else if (state is StatesLoaded) {
              setState(() {
                _states = state.states;
              });
              // Prefill state if user has address
              final address = GetFolo.user().address;
              if (address != null && address.state != null) {
                _findAndSetStateByName(address.state!);
              }
            } else if (state is CountriesError) {
              GetFolo.errorSnackBar(context, content: 'Failed to load countries: ${state.message}');
            } else if (state is StatesError) {
              GetFolo.errorSnackBar(context, content: 'Failed to load states: ${state.message}');
            }
          },
        ),
      ],
      child: Padding(
        padding: EdgeInsets.all(Device.margin(context)),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: FormBuilder(
                  key: _formKey,
                  initialValue: {
                    if (address != null) ...{
                      'line1': address.line1,
                      'line2': address.line2,
                      'city': address.city,
                      'state': address.state,
                      'code': address.code,
                      'country': address.country,
                    }
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: Device.margin(context)),
                      // _buildAddressInfo(),
                      // SizedBox(height: Device.margin(context) * 2),
                      _buildAddressForm(),
                    ],
                  ),
                ),
              ),
            ),
            _buildBottomButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressInfo() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: kPrimaryLight.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kPrimaryLight.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: kPrimaryLight.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.home,
              size: 40,
              color: kPrimaryLight,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Residential Address',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xff0F172A),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'Enter your current residential address for verification.',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xff64748B),
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildAddressForm() {
    return Column(children: [
      FormBuilderTextField(
        name: 'line1',
        decoration: _inputDecoration('Street Address Line 1'),
        validator: FormBuilderValidators.required(),
      ),
      const SizedBox(height: 16),
      FormBuilderTextField(
        name: 'line2',
        decoration: _inputDecoration('Street Address Line 2 (Optional)'),
      ),
      const SizedBox(height: 16),
      _buildCountrySelector(),
      const SizedBox(height: 16),
      Row(children: [
        Expanded(
          child: _buildStateSelector(),
        ),
        const SizedBox(width: 16),
        Expanded(child: FormBuilderTextField(name: 'code', decoration: _inputDecoration('Postal Code'), validator: FormBuilderValidators.required()))
      ]),
      const SizedBox(height: 16),
      FormBuilderTextField(
        name: 'city',
        decoration: _inputDecoration('City'),
        validator: FormBuilderValidators.required(),
      )
    ]);
  }

  Widget _buildCountrySelector() {
    return InkWell(
      onTap: () => _showCountryPicker(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(12),
          color: Colors.grey.shade50,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _selectedCountry?.name ?? 'Select Country',
              style: TextStyle(
                fontSize: 16,
                color: _selectedCountry != null ? Colors.black : Colors.grey.shade600,
              ),
            ),
            Icon(
              Icons.arrow_drop_down,
              color: Colors.grey.shade600,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStateSelector() {
    return InkWell(
      onTap: _selectedCountry != null ? () => _showStatePicker() : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(12),
          color: _selectedCountry != null ? Colors.grey.shade50 : Colors.grey.shade200,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _selectedState?.name ?? 'State/Province',
              style: TextStyle(
                fontSize: 16,
                color: _selectedState != null ? Colors.black : Colors.grey.shade600,
              ),
            ),
            Icon(
              Icons.arrow_drop_down,
              color: _selectedCountry != null ? Colors.grey.shade600 : Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: kPrimaryLight, width: 2),
      ),
      filled: true,
      fillColor: Colors.grey.shade50,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }

  Widget _buildBottomButton() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(top: 16),
        child: SizedBox(
          width: double.infinity,
          child: FoloButton(
            onPressed: !_isSubmitting && _selectedCountry != null ? _submitAddress : () {},
            child: _isSubmitting ? const FoloLoader() : const Text('Complete Setup'),
          ),
        ),
      ),
    );
  }
}
