import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:folomoney/config/colors.dart';
import 'webview_stub.dart';

// Export the TosWebViewPage for mobile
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
    return _MobileWebView(
      url: url,
      onAgreementSigned: onAgreementSigned,
      onClose: onClose,
    );
  }
}

class _MobileWebView extends StatefulWidget {
  final String url;
  final VoidCallback onAgreementSigned;
  final VoidCallback onClose;

  const _MobileWebView({
    required this.url,
    required this.onAgreementSigned,
    required this.onClose,
  });

  @override
  State<_MobileWebView> createState() => _MobileWebViewState();
}

class _MobileWebViewState extends State<_MobileWebView> {
  late final WebViewController _controller;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeWebView();
  }

  void _initializeWebView() {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            if (progress == 100) {
              setState(() {
                _isLoading = false;
              });
            }
          },
          onPageStarted: (String url) {
            setState(() {
              _isLoading = true;
            });
          },
          onPageFinished: (String url) {
            setState(() {
              _isLoading = false;
            });
          },
          onNavigationRequest: (NavigationRequest request) {
            // Check if URL has changed indicating agreement was signed
            if (request.url != widget.url && request.url.contains('bridge.xyz')) {
              // Agreement was signed, close webview
              widget.onClose();
              widget.onAgreementSigned();
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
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
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _controller.reload(),
          ),
        ],
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading)
            Container(
              color: Colors.white,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(kPrimaryLight),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Loading Terms of Service...',
                      style: TextStyle(
                        fontSize: 16,
                        color: Color(0xff64748B),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
} 