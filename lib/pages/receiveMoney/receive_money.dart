import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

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

import '../../config/colors.dart';
import '../../config/images.dart';
import '../../reactive/blocs/wallet/wallet_bloc.dart';

class ReceiveMoneyPage extends StatefulWidget {
  @override
  State<ReceiveMoneyPage> createState() => _ReceiveMoneyPageState();
}

class _ReceiveMoneyPageState extends State<ReceiveMoneyPage> {
  final String userName = GetFolo.user().firstName + " " + GetFolo.user().lastName;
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
        appBar: AppBar(
          leading: IconButton(
            icon: Icon(Icons.arrow_back_ios),
            onPressed: Get.back,
          ),
          actions: [IconButton(icon: Icon(Icons.more_vert), onPressed: () {})],
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
        ),
        body: BlocBuilder<WalletBloc, WalletState>(builder: (context, state) {
          if (state is WalletRetrievedState) {
            walletDetails.addAll({Keys.walletId: state.wallet.walletId, Keys.accountNumber: state.wallet.accountNumber});
            _updateQrData();
            return _body();
          }
          return Center(child: CircularProgressIndicator());
        }));
  }

  Widget _body() {
    return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SizedBox(height: 20),
          _buildQrCodeSection(context),
          Spacer(), // Push bottom buttons to the bottom
          _buildBottomButtons(context)
        ]));
  }

  Widget _buildProfileSection() {
    return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      CircleAvatar(
        radius: 22,
        backgroundImage: AssetImage(Images.profilePicture),
      ),
      SizedBox(width: 12),
      Text(userName, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500, color: lightBgColor))
    ]);
  }

  Widget _buildQrCodeSection(BuildContext context) {
    return Screenshot(
        controller: screenshotController,
        child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: kFoloBlueGradient,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            padding: EdgeInsets.all(20),
            child: Column(children: [
              _buildProfileSection(),
              SizedBox(height: 16),
              Container(
                color: Colors.white,
                padding: EdgeInsets.all(10),
                child: FutureBuilder<String>(
                  future: _generateQrDataAsync(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return SizedBox(
                        width: 260,
                        height: 260,
                        child: Center(child: CircularProgressIndicator()),
                      );
                    } else if (snapshot.connectionState == ConnectionState.active && snapshot.hasData) {
                      return QrImageView(
                          data: snapshot.data!,
                          version: QrVersions.auto,
                          size: 260,
                          gapless: true,
                          eyeStyle: QrEyeStyle(
                              eyeShape: QrEyeShape.square,
                              color: Colors.black
                          ),
                          dataModuleStyle: QrDataModuleStyle(
                              dataModuleShape: QrDataModuleShape.square,
                              color: Colors.black
                          ),
                          embeddedImage: AssetImage(Images.qrFolo),
                          embeddedImageStyle: QrEmbeddedImageStyle(size: Size(70, 70))
                      );
                    } else {
                      return QrImageView(
                          data: base64Encode(utf8.encode(jsonEncode(walletDetails))),
                          version: QrVersions.auto,
                          size: 260,
                          gapless: true,
                          eyeStyle: QrEyeStyle(
                              eyeShape: QrEyeShape.square,
                              color: Colors.black
                          ),
                          dataModuleStyle: QrDataModuleStyle(
                              dataModuleShape: QrDataModuleShape.square,
                              color: Colors.black
                          ),
                          embeddedImage: AssetImage(Images.qrFolo),
                          embeddedImageStyle: QrEmbeddedImageStyle(size: Size(70, 70))
                      );
                    }
                  },
                ),
              ),
              SizedBox(height: 15),
              Text('Folo Account', style: TextStyle(color: Colors.white, fontSize: 16)),
              SizedBox(height: 8),
              _buildRichText('Account Number: ', walletDetails[Keys.accountNumber]),
              SizedBox(height: 8),
              _buildRichText('Bank Code: ', bankCode, branchCode: branchCode)
            ])));
  }

  Widget _buildRichText(String label, String value, {String? branchCode}) {
    return RichText(
        textAlign: TextAlign.center,
        text: TextSpan(style: TextStyle(color: lightBgColor, fontSize: 16), children: <TextSpan>[
          TextSpan(text: label),
          TextSpan(text: value, style: TextStyle(fontWeight: FontWeight.bold)),
          if (branchCode != null) ...[TextSpan(text: ' |  Branch Code: '), TextSpan(text: branchCode, style: TextStyle(fontWeight: FontWeight.bold))]
        ]));
  }

  Widget _buildBottomButtons(BuildContext context) {
    return Row(children: [
      OutlinedButton.icon(
          onPressed: () {
            _captureAndShareQrCode();
          },
          icon: Icon(Icons.share, size: 18),
          label: Text('QR Code')),
      SizedBox(width: 10),
      Expanded(child: FilledButton.icon(onPressed: () {
        _shareBankDetails();
      }, icon: Icon(Icons.share, size: 18), label: Text('Share Bank Details')))
    ]);
  }

  void _shareBankDetails() {
    // Format the bank details in a readable way
    final String accountNumber = walletDetails[Keys.accountNumber] ?? 'Not available';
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

  // Add this method to your class:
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
