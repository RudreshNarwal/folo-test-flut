import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:folomoney/app_router.dart';
import 'package:folomoney/config/colors.dart';
import 'package:folomoney/config/keys.dart';
import 'package:folomoney/constants/countries.dart';
import 'package:folomoney/layout/device.dart';
import 'package:folomoney/reactive/blocs/auth/auth_bloc.dart';
import 'package:folomoney/utilities/get_folo.dart';
import 'package:folomoney/utilities/helper.dart';
import 'package:folomoney/utilities/preferences.dart';
import 'package:folomoney/widgets/loader.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';

class SignIn extends StatefulWidget {
  const SignIn({super.key});

  @override
  State<SignIn> createState() => _SignInState();
}

class _SignInState extends State<SignIn> with TickerProviderStateMixin {
  final GlobalKey<FormBuilderState> _formKey = GlobalKey<FormBuilderState>();
  CountryWithDialCode _selectedCountry = countriesWithDialCodes.first;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  final TextEditingController _searchController = TextEditingController();
  List<CountryWithDialCode> _filteredCountries = countriesWithDialCodes;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _loadSavedCountryCode();
    _filteredCountries = countriesWithDialCodes;
  }

  @override
  void dispose() {
    _animationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _initializeAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));
    _animationController.forward();
  }

  void _loadSavedCountryCode() async {
    await Preferences.instance;
    final savedCountryCode = Preferences.getString(Keys.countryCode);
    if (savedCountryCode.isNotEmpty) {
      final country = countriesWithDialCodes.firstWhere(
        (country) => country.dialCode == savedCountryCode,
        orElse: () => countriesWithDialCodes.first,
      );
      setState(() {
        _selectedCountry = country;
      });
    }
  }

  void _handleContinue() {
    if (_formKey.currentState!.saveAndValidate()) {
      HapticFeedback.selectionClick();
      BlocProvider.of<AuthBloc>(context).add(
        SendOtpEvent(
          mobile: _formKey.currentState!.value[Keys.mobile],
          countryCode: _selectedCountry.dialCode,
        ),
      );
    }
  }

  void _onAuthStateChanged(BuildContext context, AuthState state) {
    if (state is OtpSentState) {
      HapticFeedback.lightImpact();
      GetFolo.successSnackBar(context, content: 'OTP sent successfully! 📱');
      Get.toNamed(AppRouter.verifyPageRoute);
    } else if (state is SendingOtpErrorState) {
      HapticFeedback.heavyImpact();
      GetFolo.errorSnackBar(context, content: 'Failed to send OTP. Please try again. ❌');
    }
  }

  void _filterCountries(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredCountries = countriesWithDialCodes;
      } else {
        _filteredCountries = countriesWithDialCodes.where((country) {
          return country.name.toLowerCase().contains(query.toLowerCase()) || country.dialCode.contains(query);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(Device.margin(context)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: Device.column(context)),
                _buildHeroSection(),
                SizedBox(height: Device.grid(context) * 1.5),
                _buildFormSection(),
                SizedBox(height: Device.grid(context) * 2),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomSection(),
    );
  }

  Widget _buildHeroSection() {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            kPrimaryLight.withOpacity(0.1),
            theme.colorScheme.secondary.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: theme.colorScheme.outline.withOpacity(0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('👋', style: TextStyle(fontSize: 32)),
          const SizedBox(height: 12),
          Text(
            'Welcome to Folo',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Enter your phone number to get started with secure and fast transactions',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.7),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormSection() {
    final theme = Theme.of(context);

    return FormBuilder(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Phone Number',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          _buildPhoneInputRow(),
          if (_selectedCountry.dialCode == '+254') ...[
            const SizedBox(height: 12),
            _buildHelpText(),
          ],
        ],
      ),
    );
  }

  Widget _buildPhoneInputRow() {
    return Row(
        crossAxisAlignment: CrossAxisAlignment.start, // Changed from start to stretch
        children: [
          _buildCountrySelector(), 
          const SizedBox(width: 12), 
          _buildPhoneNumberField()
        ]
      
    );
  }

  Widget _buildCountrySelector() {
    final theme = Theme.of(context);
    
    return InkWell(
      onTap: _showCountryPicker,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: Device.column(context)*0.84, // Fixed height to match phone input field
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          border: Border.all(color: theme.colorScheme.outline),
          borderRadius: BorderRadius.circular(12),
          color: theme.colorScheme.surfaceVariant.withOpacity(0.3),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_selectedCountry.flag, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 8),
            Text(
              _selectedCountry.dialCode,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.keyboard_arrow_down,
              size: 20,
              color: theme.colorScheme.onSurface.withOpacity(0.6),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhoneNumberField() {
    final theme = Theme.of(context);

    return Expanded(
      child: SizedBox(
        height: 56, // Fixed height to match country selector
        child: FormBuilderTextField(
          name: Keys.mobile,
          decoration: InputDecoration(
            labelText: 'Phone Number',
            hintText: 'Enter your phone number',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: theme.colorScheme.outline),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: kPrimaryLight,
                width: 2,
              ),
            ),
            fillColor: theme.colorScheme.surfaceVariant.withOpacity(0.3),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
          keyboardType: TextInputType.phone,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: FormBuilderValidators.compose([
          FormBuilderValidators.required(errorText: 'Phone number is required'),
          FormBuilderValidators.numeric(errorText: 'Please enter a valid phone number'),
          FormBuilderValidators.minLength(7, errorText: 'Phone number must be at least 7 digits'),
          FormBuilderValidators.maxLength(15, errorText: 'Phone number cannot exceed 15 digits'),
        ]),
        ),
      ),
    );
  }

  Widget _buildHelpText() {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kPrimaryLight.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: kPrimaryLight.withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline,
            size: 20,
            color: kPrimaryLight,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Make sure this number is linked with M-Pesa or any mobile wallet',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomSection() {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(Device.margin(context)),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: theme.colorScheme.outline.withOpacity(0.1),
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildTermsAndConditions(),
          SizedBox(height: Device.margin(context) * 0.5),
          _buildContinueButton(),
        ],
      ),
    );
  }

  Widget _buildTermsAndConditions() {
    final theme = Theme.of(context);

    return FittedBox(
      child: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.7),
            height: 1.5,
          ),
          children: [
            const TextSpan(text: 'By continuing, you agree to our '),
            TextSpan(
              text: 'Terms & Conditions',
              style: TextStyle(
                color: kPrimaryLight,
                fontWeight: FontWeight.w500,
                decoration: TextDecoration.underline,
              ),
              recognizer: TapGestureRecognizer()..onTap = () => Helper.openUrl(url: 'https://folomoney.com/privacy-policy.html'),
            ),
            const TextSpan(text: ' and '),
            TextSpan(
              text: 'Privacy Policy',
              style: TextStyle(
                color: kPrimaryLight,
                fontWeight: FontWeight.w500,
                decoration: TextDecoration.underline,
              ),
              recognizer: TapGestureRecognizer()..onTap = () => Helper.openUrl(url: 'https://folomoney.com/privacy-policy.html'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContinueButton() {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: _onAuthStateChanged,
      builder: (context, state) => SizedBox(
        width: double.infinity,
        height: 44,
        child: FilledButton(
          onPressed: state is SendingOtpState ? null : _handleContinue,
          style: FilledButton.styleFrom(
            elevation: state is SendingOtpState ? 0 : 2,
          ),
          child: state is SendingOtpState ? const FoloLoader() : _buildButtonContent(),
        ),
      ),
    );
  }

  Widget _buildButtonContent() {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('Continue', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        SizedBox(width: 8),
        Icon(Icons.arrow_forward, size: 18),
      ],
    );
  }

  void _showCountryPicker() {
    _searchController.clear();
    _filteredCountries = countriesWithDialCodes;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildCountryPickerModal(),
    );
  }

  Widget _buildCountryPickerModal() {
    final theme = Theme.of(context);

    return StatefulBuilder(
      builder: (BuildContext context, StateSetter setModalState) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              _buildModalHandle(),
              _buildModalHeader(),
              _buildSearchField(setModalState),
              _buildCountryList(setModalState),
            ],
          ),
        );
      },
    );
  }

  Widget _buildModalHandle() {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.only(top: 12),
      width: 40,
      height: 4,
      decoration: BoxDecoration(
        color: theme.colorScheme.onSurfaceVariant.withOpacity(0.4),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildModalHeader() {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Select Country',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close),
            style: IconButton.styleFrom(
              backgroundColor: theme.colorScheme.surfaceVariant.withOpacity(0.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField(StateSetter setModalState) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          _filterCountries(value);
          setModalState(() {});
        },
        decoration: InputDecoration(
          hintText: 'Search countries...',
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: theme.colorScheme.outline),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: kPrimaryLight, width: 2),
          ),
          filled: true,
          fillColor: theme.colorScheme.surfaceVariant.withOpacity(0.3),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildCountryList(StateSetter setModalState) {
    return Expanded(
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _filteredCountries.length,
        itemBuilder: (context, index) => _buildCountryListItem(_filteredCountries[index], setModalState),
      ),
    );
  }

  Widget _buildCountryListItem(CountryWithDialCode country, StateSetter setModalState) {
    final theme = Theme.of(context);
    final isSelected = _selectedCountry.dialCode == country.dialCode;

    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: isSelected ? kPrimaryLight.withOpacity(0.1) : null,
        border: isSelected ? Border.all(color: kPrimaryLight.withOpacity(0.3)) : null,
      ),
      child: ListTile(
        leading: Text(country.flag, style: const TextStyle(fontSize: 24)),
        title: Text(
          country.name,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              country.dialCode,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: kPrimaryLight,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (isSelected) ...[
              const SizedBox(width: 8),
              Icon(
                Icons.check_circle,
                color: kPrimaryLight,
                size: 20,
              ),
            ],
          ],
        ),
        onTap: () {
          setState(() {
            _selectedCountry = country;
          });
          setModalState(() {
            _selectedCountry = country;
          });
          Preferences.setString(Keys.countryCode, country.dialCode);
          Navigator.pop(context);
        },
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
