import 'package:flutter/material.dart';

abstract class PlatformWebView {
  static Widget create({
    required String url,
    required VoidCallback onAgreementSigned,
    required VoidCallback onClose,
  }) {
    throw UnsupportedError('Platform webview not supported on this platform');
  }
}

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