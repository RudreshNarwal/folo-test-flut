import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:folomoney/config/keys.dart';
import 'package:folomoney/utilities/get_folo.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';

import '../../config/images.dart';
import '../../reactive/blocs/wallet/wallet_bloc.dart';

class ReceiveMoneyPage extends StatefulWidget {
  @override
  State<ReceiveMoneyPage> createState() => _ReceiveMoneyPageState();
}

class _ReceiveMoneyPageState extends State<ReceiveMoneyPage> {
  final String userName =
      GetFolo.user().firstName + " " + GetFolo.user().lastName;
  final String bankCode = '0052';
  final String branchCode = '118';
  final Map<String, dynamic> walletDetails = {};
  String? _qrData;
  final screenshotController = ScreenshotController();

  @override
  void initState() {
    super.initState();
    // Dispatch event to retrieve wallet information when the page loads
    context.read<WalletBloc>().add(RetrieveWalletEvent());
  }

  @override
  void didUpdateWidget(ReceiveMoneyPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateQrData();
  }

  void _updateQrData() {
    if (walletDetails.isNotEmpty && _qrData == null) {
      _qrData = base64Encode(utf8.encode(jsonEncode(walletDetails)));
    }
  }

  String generateQrData(Map<String, dynamic> data) {
    return base64Encode(utf8.encode(jsonEncode(data)));
  }

  Future<String> _generateQrDataAsync() async {
    return compute(generateQrData, walletDetails);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          leading: IconButton(
            icon: Icon(Icons.arrow_back_ios_rounded, size: 20),
            onPressed: Get.back,
          ),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
          title: Text("Receive Money",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          centerTitle: true,
        ),
        body: BlocBuilder<WalletBloc, WalletState>(builder: (context, state) {
          if (state is WalletRetrievedState) {
            walletDetails.addAll({
              Keys.walletId: state.wallet.walletId,
              Keys.accountNumber: state.wallet.accountNumber
            });
            _updateQrData();
            return _body();
          }
          return Center(child: CircularProgressIndicator());
        }));
  }

  Widget _body() {
    return Padding(
        padding: const EdgeInsets.all(24.0),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _buildQrCodeSection(context),
          Spacer(),
          _buildBottomButtons(context),
          SizedBox(height: 20),
        ]));
  }

  Widget _buildProfileSection() {
    return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(
        padding: EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
        child: CircleAvatar(
          radius: 24,
          backgroundImage: AssetImage(Images.profilePicture),
        ),
      ),
      SizedBox(width: 12),
      Text(userName,
          style: TextStyle(
              fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white))
    ]);
  }

  Widget _buildQrCodeSection(BuildContext context) {
    return Screenshot(
        controller: screenshotController,
        child: Container(
            decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF00B8D4), // Cyan
                    Color(0xFF00E5FF), // Brighter Cyan
                  ],
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Color(0xFF00B8D4).withOpacity(0.3),
                    blurRadius: 20,
                    offset: Offset(0, 10),
                  )
                ]),
            padding: EdgeInsets.all(24),
            child: Column(children: [
              _buildProfileSection(),
              SizedBox(height: 24),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: EdgeInsets.all(16),
                child: FutureBuilder<String>(
                  future: _generateQrDataAsync(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return SizedBox(
                        width: 200,
                        height: 200,
                        child: Center(child: CircularProgressIndicator()),
                      );
                    } else if (snapshot.connectionState ==
                            ConnectionState.active &&
                        snapshot.hasData) {
                      return QrImageView(
                          data: snapshot.data!,
                          version: QrVersions.auto,
                          size: 200,
                          gapless: true,
                          eyeStyle: QrEyeStyle(
                              eyeShape: QrEyeShape.square, color: Colors.black),
                          dataModuleStyle: QrDataModuleStyle(
                              dataModuleShape: QrDataModuleShape.square,
                              color: Colors.black),
                          embeddedImage: AssetImage(Images.qrFolo),
                          embeddedImageStyle:
                              QrEmbeddedImageStyle(size: Size(50, 50)));
                    } else {
                      return QrImageView(
                          data: base64Encode(
                              utf8.encode(jsonEncode(walletDetails))),
                          version: QrVersions.auto,
                          size: 200,
                          gapless: true,
                          eyeStyle: QrEyeStyle(
                              eyeShape: QrEyeShape.square, color: Colors.black),
                          dataModuleStyle: QrDataModuleStyle(
                              dataModuleShape: QrDataModuleShape.square,
                              color: Colors.black),
                          embeddedImage: AssetImage(Images.qrFolo),
                          embeddedImageStyle:
                              QrEmbeddedImageStyle(size: Size(50, 50)));
                    }
                  },
                ),
              ),
              SizedBox(height: 24),
              Text('Folo Account',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.0)),
              SizedBox(height: 12),

              // Account Details Container
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withOpacity(0.2)),
                ),
                child: Column(
                  children: [
                    _buildDetailRow('Account Number',
                        walletDetails[Keys.accountNumber] ?? '--'),
                    Divider(color: Colors.white.withOpacity(0.2), height: 16),
                    _buildDetailRow('Bank Code', '$bankCode | $branchCode'),
                  ],
                ),
              )
            ])));
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style:
                TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 13)),
        Text(value,
            style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildBottomButtons(BuildContext context) {
    return Row(children: [
      Expanded(
        child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: Color(0xFFE0F7FA), // Light Cyan Tonal
              foregroundColor: Color(0xFF006064), // Dark Cyan text
              elevation: 0,
              padding: EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              _captureAndShareQrCode();
            },
            icon: Icon(Icons.share_rounded, size: 20),
            label: Text('Share QR',
                style: TextStyle(fontWeight: FontWeight.bold))),
      ),
      SizedBox(width: 16),
      Expanded(
          child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: Color(0xFF2962FF), // Primary Blue
                elevation: 0,
                padding: EdgeInsets.symmetric(vertical: 16),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                _shareBankDetails();
              },
              icon: Icon(Icons.copy_rounded, size: 20),
              label: Text('Share Details',
                  style: TextStyle(fontWeight: FontWeight.bold))))
    ]);
  }

  void _shareBankDetails() {
    // Format the bank details in a readable way
    final String accountNumber =
        walletDetails[Keys.accountNumber] ?? 'Not available';
    final String formattedDetails = '''
      FOLO MONEY BANK DETAILS
      
      Account Holder: $userName
      Account Number: $accountNumber
      Bank Code: $bankCode
      Branch Code: $branchCode
      
      Thank you for choosing Folo Money!
      ''';

    // Share the text
    Share.share(formattedDetails, subject: 'Folo Money Bank Details');
  }

  Future<void> _captureAndShareQrCode() async {
    try {
      // Capture the QR code section
      final Uint8List? imageBytes = await screenshotController.capture(
        delay: Duration(milliseconds: 10),
        pixelRatio: 3.0,
      );

      if (imageBytes != null) {
        // Create a temporary file to store the image
        final directory = await getTemporaryDirectory();
        final filePath = '${directory.path}/folo_qr_code.png';
        final file = File(filePath);
        await file.writeAsBytes(imageBytes);

        // Share the image
        await Share.shareXFiles(
          [XFile(filePath)],
          text: 'Folo Money QR Code for ${userName}',
        );
      } else {
        GetFolo.errorSnackBar(context, content: 'Failed to capture QR code');
      }
    } catch (e) {
      print('Error sharing QR code: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to share QR code: ${e.toString()}')),
      );
    }
  }
}
