import 'package:flutter/material.dart';
import 'package:folomoney/utilities/get_folo.dart';
import 'package:get/get.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../config/colors.dart';
import '../../config/images.dart';

class ReceiveMoneyPage extends StatelessWidget {
  final String userName = GetFolo.user().firstName + " " + GetFolo.user().lastName;
  final String accountNumber = '8001'+GetFolo.user().mobile;
  final String bankCode = '031';
  final String branchCode = '019';
  final String qrData = GetFolo.user().mobile; // Replace with actual QR data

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
        body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              SizedBox(height: 20),
              _buildQrCodeSection(context),
              Spacer(), // Push bottom buttons to the bottom
              _buildBottomButtons(context)
            ])));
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
    return Container(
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
              child: QrImageView(
                  data: qrData,
                  version: QrVersions.auto,
                  size: 260,
                  gapless: true,
                  eyeStyle: QrEyeStyle(
                      eyeShape: QrEyeShape.square, // Customize eye shape (e.g., square, circle)
                      color: kSecondaryLight),
                  dataModuleStyle: QrDataModuleStyle(
                      dataModuleShape: QrDataModuleShape.square, // Customize data module shape
                      color: Colors.black),
                  embeddedImage: AssetImage(Images.logo),
                  embeddedImageStyle: QrEmbeddedImageStyle(size: Size(100, 40)))),
          SizedBox(height: 15),
          Text('Folo Account', style: TextStyle(color: Colors.white, fontSize: 16)),
          SizedBox(height: 8),
          _buildRichText('Account Number: ', accountNumber),
          SizedBox(height: 8),
          _buildRichText('Bank Code: ', bankCode, branchCode: branchCode)
        ]));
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
      OutlinedButton.icon(onPressed: () {}, icon: Icon(Icons.share, size: 18), label: Text('QR Code')),
      SizedBox(width: 10),
      Expanded(child: FilledButton.icon(onPressed: () {}, icon: Icon(Icons.share, size: 18), label: Text('Share Bank Details')))
    ]);
  }
}
