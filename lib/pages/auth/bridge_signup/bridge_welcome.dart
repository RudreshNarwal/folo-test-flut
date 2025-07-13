import 'package:flutter/material.dart';
import 'package:folomoney/config/colors.dart';
import 'package:folomoney/layout/device.dart';
import 'package:folomoney/widgets/platform_webview/platform_webview.dart';
import 'package:folomoney/services/bridge_service.dart';
import 'package:folomoney/utilities/get_folo.dart';
import 'package:folomoney/widgets/folo_button.dart';

class BridgeWelcome extends StatefulWidget {
  final PageController pageController;
  final String countryCode;

  const BridgeWelcome({
    super.key,
    required this.pageController,
    required this.countryCode,
  });

  @override
  State<BridgeWelcome> createState() => _BridgeWelcomeState();
}

class _BridgeWelcomeState extends State<BridgeWelcome> {
  bool _isLoading = false;
  bool _hasSignedAgreement = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkExistingCustomer();
    });
  }

  Future<void> _checkExistingCustomer() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final customer = await BridgeService.checkInternationalCustomer();

      if (customer != null) {
        final signedAgreementId = customer['signed_agreement_id'];
        if (signedAgreementId != null && signedAgreementId.toString().isNotEmpty) {
          // User has already signed agreement, proceed to journey
          setState(() {
            _hasSignedAgreement = true;
            _isLoading = false;
          });
          _showWelcomeModal();
        } else {
          // User exists but no signed agreement, need to sign TOS
          setState(() {
            _isLoading = false;
          });
          _showWelcomeModal();
        }
      } else {
        // New user, show welcome modal
        setState(() {
          _isLoading = false;
        });
        _showWelcomeModal();
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      GetFolo.errorSnackBar(context, content: 'Failed to check account status');
      _showWelcomeModal();
    }
  }

  Future<void> _requestTosAndNavigate() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final tosUrl = await BridgeService.requestTosLink();

      setState(() {
        _isLoading = false;
      });

      // Navigate to webview
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => TosWebViewPage(
            url: tosUrl,
            onAgreementSigned: () {
              setState(() {
                _hasSignedAgreement = true;
              });
              _proceedToNextStep();
            },
          ),
        ),
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      GetFolo.errorSnackBar(context, content: 'Failed to load Terms of Service');
    }
  }

  void _showWelcomeModal() {
    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: kPrimaryLight.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.account_balance_wallet,
                      color: kPrimaryLight,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'International Wallet Setup',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text(
                  'To enable international transactions, we need to verify your identity and collect some additional information.',
                  style: TextStyle(fontSize: 14, height: 1.5),
                ),
                const SizedBox(height: 16),
                const Text(
                  'This process includes:',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                ..._getStepsForCountry(),
                const SizedBox(height: 16),
                Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue.withOpacity(0.3)),
                    ),
                    child: Row(children: [
                      Icon(Icons.info_outline, color: Colors.blue, size: 20),
                      const SizedBox(width: 8),
                      const Expanded(child: Text('This is a one-time setup that takes about 2-3 minutes.', style: TextStyle(fontSize: 12, color: Colors.blue)))
                    ]))
              ]),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      if (_hasSignedAgreement) {
                        _proceedToNextStep();
                      } else {
                        _requestTosAndNavigate();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kPrimaryLight,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(_hasSignedAgreement ? 'Get Started' : 'Accept Agreement'))
              ]);
        });
  }

  List<Widget> _getStepsForCountry() {
    List<String> steps = [];

    if (widget.countryCode == '+1') {
      // US steps
      steps = [
        'Social Security Number verification',
        'Driver\'s License upload (front & back)',
        'Personal information completion',
        'Address verification',
      ];
    } else if (widget.countryCode == '+44') {
      // UK steps
      steps = [
        'Passport upload',
        'Proof of address document',
        'Personal information completion',
        'Address verification',
      ];
    } else {
      // Other countries steps
      steps = [
        'Passport upload (front & back)',
        'Employment and financial information',
        'Address verification',
      ];
    }

    return steps
        .map((step) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      color: kPrimaryLight,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      step,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ))
        .toList();
  }

  void _proceedToNextStep() {
    widget.pageController.nextPage(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(Device.margin(context)),
      child: Column(
        children: [
          Expanded(
            child: _isLoading
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(kPrimaryLight),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Checking account status...',
                          style: TextStyle(
                            fontSize: 16,
                            color: Color(0xff64748B),
                          ),
                        ),
                      ],
                    ),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          color: kPrimaryLight.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(60),
                          border: Border.all(
                            color: kPrimaryLight.withOpacity(0.3),
                            width: 2,
                          ),
                        ),
                        child: Icon(
                          Icons.language,
                          size: 60,
                          color: kPrimaryLight,
                        ),
                      ),
                      const SizedBox(height: 32),
                      const Text(
                        'Welcome to International Banking',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xff0F172A),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Send and receive money globally with secure, fast, and affordable international transfers.',
                        style: TextStyle(
                          fontSize: 16,
                          color: Color(0xff64748B),
                          height: 1.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 32),
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.green.withOpacity(0.3)),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Icon(Icons.security, color: Colors.green, size: 20),
                                const SizedBox(width: 8),
                                const Text(
                                  'Bank-level Security',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Your information is protected with advanced encryption and secure verification processes.',
                              style: TextStyle(fontSize: 12, color: Color(0xff64748B)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
          if (!_isLoading)
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: SizedBox(
                  width: double.infinity,
                  child: FoloButton(
                    child: Text(_hasSignedAgreement ? 'Start Setup Process' : 'Accept Agreement & Continue'),
                    onPressed: _hasSignedAgreement ? _proceedToNextStep : _requestTosAndNavigate,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
