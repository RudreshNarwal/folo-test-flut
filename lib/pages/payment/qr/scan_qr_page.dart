import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:folomoney/app_router.dart';
import 'package:folomoney/config/keys.dart';
import 'package:folomoney/utilities/get_folo.dart';
import 'package:get/get.dart';
import 'package:qr_code_scanner_plus/qr_code_scanner_plus.dart';
import 'package:image_picker/image_picker.dart';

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
  final ImagePicker _picker = ImagePicker();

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
            Get.offNamed(AppRouter.enterAmountPageRoute, parameters: {Keys.walletId: resultJson[Keys.walletId].toString()});
            // _showResultDialog(result!);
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

  // Future<void> _scanFromGallery() async {
  //   final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
  //   if (image != null && mounted) {
  //     try {
  //       // Pause the camera while processing gallery image
  //       controller?.pauseCamera();
  //       // Create a file from the selected image
  //       final File imageFile = File(image.path);
  //       // Use the QR scanner to process the image
  //       final scanData = await controller?.scanImage(imageFile);
  //       if (scanData != null && scanData.code != null && scanData.code!.isNotEmpty) {
  //         // Successfully scanned QR code from gallery image
  //         setState(() {
  //           result = scanData.code;
  //         });
  //         // Show the result dialog using the existing method
  //         _showResultDialog(result!);
  //       } else {
  //         // No QR code found in the image
  //         GetFolo.errorSnackBar(context, content: 'No QR code detected in the selected image');
  //         // Resume camera scanning
  //         controller?.resumeCamera();
  //       }
  //     } catch (e) {
  //       // Handle any errors that occur during scanning
  //       GetFolo.errorSnackBar(context, content: 'Error scanning image: ${e.toString()}');
  //       // Resume camera scanning
  //       controller?.resumeCamera();
  //     }
  //   } else {
  //     // User canceled image selection - resume camera
  //     controller?.resumeCamera();
  //   }
  // }

  void _showMyQR() {
    Get.toNamed(AppRouter.receiveMoneyPageRoute);
  }

  void _showResultDialog(String scanResult) {
    controller?.pauseCamera();
    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return AlertDialog(title: const Text('QR Code Result'), content: SelectableText('Scanned result: $scanResult'), actions: <Widget>[
            TextButton(
                child: const Text('Scan Again'),
                onPressed: () {
                  Navigator.of(context).pop();
                  result = null; // Clear result before resuming
                  controller?.resumeCamera();
                })
          ]);
        }).then((_) {
      // Ensure camera resumes if dialog is dismissed otherwise (e.g. back button)
      // Check if it wasn't already resumed by the button.
      if (controller?.getCameraInfo() == CameraFacing.unknown) {
        // Heuristic check if paused
        result = null;
        controller?.resumeCamera();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    var scanArea = MediaQuery.of(context).size.width * 0.8;

    return Scaffold(
      // No AppBar to maximize scanning area
      body: Stack(
        children: [
          // Camera view
          Positioned(
              child: QRView(
                  key: qrKey,
                  onQRViewCreated: _onQRViewCreated,
                  overlay: QrScannerOverlayShape(
                    borderColor: Colors.blue,
                    borderRadius: 10,
                    borderLength: 30,
                    borderWidth: 10,
                    cutOutSize: scanArea,
                    // cutOutBackgroundColor: Colors.black.withOpacity(0.1) // Slight dim outside cutout
                  ))),

          // Close button positioned like screenshot (optional, uncomment if needed)

          Positioned(
              top: MediaQuery.of(context).padding.top + 10, // Adjust for status bar
              right: 10,
              child: IconButton(
                  icon: Icon(Icons.close, size: 30, color: Colors.white),
                  onPressed: () {
                    Get.back();
                  })),

          // Bottom Panel styled like the screenshot
          Align(
            alignment: Alignment.bottomCenter,
            child: _buildBottomPanel(),
          ),
        ],
      ),
    );
  }

  // Builds the bottom control panel with styling from the screenshot
  Widget _buildBottomPanel() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 8),
      padding: EdgeInsets.only(
          top: 15,
          bottom: MediaQuery.of(context).padding.bottom + 15, // Adjust bottom padding for safe area
          left: 20,
          right: 20),
      decoration: BoxDecoration(
          color: Colors.grey.shade800, // Dark grey from screenshot
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24) // Rounded top corners
              )),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle indicator
          Container(
            width: 40,
            height: 5,
            decoration: BoxDecoration(
              color: Colors.grey.shade600, // Handle color from screenshot
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 16),

          // Action Buttons Row
          Card(
            color: Colors.grey.shade700,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, crossAxisAlignment: CrossAxisAlignment.start, children: [
                // _buildActionButton(
                //   icon: Icons.image_outlined, // Icon from screenshot
                //   label: 'Scan from\nGallery',
                //   onPressed: _scanFromGallery,
                // ),
                _buildActionButton(
                  icon: Icons.qr_code_scanner, // Icon from screenshot
                  label: 'My QR',
                  onPressed: _showMyQR,
                ),
                _buildActionButton(
                    // Choose icon based on flash state
                    icon: isFlashOn
                        ? Icons.flashlight_on_outlined // Icon from screenshot (flash on)
                        : Icons.flashlight_off_outlined, // Icon from screenshot (flash off)
                    label: 'Flash',
                    onPressed: _toggleFlash)
              ]),
            ),
          ),

          const SizedBox(height: 16),

          // Footer Text from screenshot
          const Text(
            'Free QR Payments',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          const Text(
            'Scan any Folo QR. Powered by DTB.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // Builds a single action button styled like the screenshot
  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FilledButton(
          style: FilledButton.styleFrom(
            shape: const CircleBorder(),
            backgroundColor: Colors.blue, // Blue color from screenshot
            foregroundColor: Colors.white, // White icon color
            padding: const EdgeInsets.all(16),
          ),
          onPressed: onPressed,
          child: Icon(icon, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            // Using white text for better readability on the dark panel
            color: Colors.white,
            fontSize: 12,
            height: 1.2,
          ),
        ),
      ],
    );
  }
}
