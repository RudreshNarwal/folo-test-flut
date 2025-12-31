import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:folomoney/app_router.dart';
import 'package:folomoney/config/keys.dart';
import 'package:get/get.dart';
import 'package:qr_code_scanner_plus/qr_code_scanner_plus.dart';

class ScanQrPage extends StatefulWidget {
  const ScanQrPage({Key? key}) : super(key: key);

  @override
  State<ScanQrPage> createState() => _ScanQrPageState();
}

class _ScanQrPageState extends State<ScanQrPage> {
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  QRViewController? controller;
  String? result;
  bool isFlashOn = false;

  @override
  void reassemble() {
    super.reassemble();
    if (Platform.isAndroid) {
      controller?.pauseCamera();
    }
    controller?.resumeCamera();
  }

  @override
  void dispose() {
    controller?.stopCamera();
    super.dispose();
  }

  void _onQRViewCreated(QRViewController controller) {
    this.controller = controller;
    controller.scannedDataStream.listen((scanData) {
      if (mounted) {
        // Avoid showing dialog repeatedly for the same scan result quickly
        if (result != scanData.code) {
          setState(() {
            result = scanData.code;
          });
          if (result != null && result!.isNotEmpty) {
            final jsonString = utf8.decode(base64Decode(result!));
            final resultJson = jsonDecode(jsonString);
            controller.stopCamera();
            Get.offNamed(AppRouter.enterAmountPageRoute, parameters: {
              Keys.walletId: resultJson[Keys.walletId].toString()
            });
          }
        }
      }
    });
  }

  Future<void> _toggleFlash() async {
    if (controller != null) {
      await controller!.toggleFlash();
      bool? flashStatus = await controller!.getFlashStatus();
      if (mounted) {
        setState(() {
          isFlashOn = flashStatus ?? false;
        });
      }
    }
  }

  void _showMyQR() {
    Get.toNamed(AppRouter.receiveMoneyPageRoute);
  }

  @override
  Widget build(BuildContext context) {
    var scanArea = MediaQuery.of(context).size.width *
        0.7; // Slightly smaller scan area for balance

    return Scaffold(
      body: Stack(
        children: [
          // Camera view
          Positioned.fill(
              child: QRView(
                  key: qrKey,
                  onQRViewCreated: _onQRViewCreated,
                  overlay: QrScannerOverlayShape(
                    borderColor: const Color(0xFF6200EA), // Deep Purple
                    borderRadius: 20,
                    borderLength: 40,
                    borderWidth: 10,
                    cutOutSize: scanArea,
                    overlayColor: Colors.black
                        .withOpacity(0.6), // Darker overlay for focus
                  ))),

          // Close button
          Positioned(
              top: MediaQuery.of(context).padding.top + 16,
              right: 20,
              child: GestureDetector(
                onTap: () {
                  Get.back();
                },
                child: Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child:
                      Icon(Icons.close_rounded, size: 24, color: Colors.white),
                ),
              )),

          // Header Text
          Positioned(
            top: MediaQuery.of(context).padding.top + 80,
            left: 0,
            right: 0,
            child: Text(
              'Scan to Pay',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ),

          // Bottom Panel
          Align(
            alignment: Alignment.bottomCenter,
            child: _buildBottomPanel(),
          ),
        ],
      ),
    );
  }

  // Builds the bottom control panel with updated styling
  Widget _buildBottomPanel() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
          top: 24,
          bottom: MediaQuery.of(context).padding.bottom +
              24, // Adjust bottom padding for safe area
          left: 24,
          right: 24),
      decoration: BoxDecoration(
          color: Colors.white, // Clean white background
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: Offset(0, -5),
            )
          ]),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Action Buttons Row
          Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildActionButton(
                  icon: Icons.qr_code_scanner_rounded,
                  label: 'My QR',
                  onPressed: _showMyQR,
                  color: const Color(0xFF2962FF), // Blue
                ),
                _buildActionButton(
                  // Choose icon based on flash state
                  icon: isFlashOn
                      ? Icons.flashlight_on_rounded
                      : Icons.flashlight_off_rounded,
                  label: 'Flash',
                  onPressed: _toggleFlash,
                  color: const Color(0xFFFFD600), // Amber/Yellow
                )
              ]),

          const SizedBox(height: 32),

          // Footer Text
          const Text(
            'Powered by DTB',
            style: TextStyle(
              color: Color(0xFF94A3B8),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // Builds a single action button styled with Tonal Circular design
  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    required Color color,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1), // Tonal background
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF0F172A), // Dark text
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
