import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:folomoney/config/colors.dart';
import 'package:folomoney/utilities/get_folo.dart';
import 'webview_stub.dart';

// Export the TosWebViewPage for web
class TosWebViewPage extends StatelessWidget {
  final String url;
  final VoidCallback onAgreementSigned;

  const TosWebViewPage({
    super.key,
    required this.url,
    required this.onAgreementSigned,
  });

  @override
  Widget build(BuildContext context) {
    return PlatformWebView.create(
      url: url,
      onAgreementSigned: onAgreementSigned,
      onClose: () => Navigator.of(context).pop(),
    );
  }
}

class PlatformWebView {
  static Widget create({
    required String url,
    required VoidCallback onAgreementSigned,
    required VoidCallback onClose,
  }) {
    return _WebPlatformView(
      url: url,
      onAgreementSigned: onAgreementSigned,
      onClose: onClose,
    );
  }
}

class _WebPlatformView extends StatefulWidget {
  final String url;
  final VoidCallback onAgreementSigned;
  final VoidCallback onClose;

  const _WebPlatformView({
    required this.url,
    required this.onAgreementSigned,
    required this.onClose,
  });

  @override
  State<_WebPlatformView> createState() => _WebPlatformViewState();
}

class _WebPlatformViewState extends State<_WebPlatformView> {
  Future<void> _openTosInNewTab() async {
    try {
      final uri = Uri.parse(widget.url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        _showCompletionDialog();
      } else {
        GetFolo.errorSnackBar(context, content: 'Unable to open Terms of Service');
      }
    } catch (e) {
      GetFolo.errorSnackBar(context, content: 'Failed to open Terms of Service');
    }
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Terms of Service'),
          content: const Text(
            'Please complete the Terms of Service agreement in the opened tab, then click "I have completed" to continue.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                widget.onClose();
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop();
                widget.onAgreementSigned();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: kPrimaryLight,
                foregroundColor: Colors.white,
              ),
              child: const Text('I have completed'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Terms of Service',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: kPrimaryLight,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: widget.onClose,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: kPrimaryLight.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: kPrimaryLight.withOpacity(0.3)),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.open_in_new,
                      size: 64,
                      color: kPrimaryLight,
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Bridge Terms of Service',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xff0F172A),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'You need to accept the Bridge Terms of Service to enable international transactions. This will open in a new tab.',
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
                        onPressed: _openTosInNewTab,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kPrimaryLight,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text(
                          'Open Terms of Service',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
} 