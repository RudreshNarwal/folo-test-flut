import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:folomoney/config/colors.dart';
import 'package:folomoney/config/images.dart';
import 'package:folomoney/widgets/loader.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';

import '../../../config/keys.dart';
import '../../../layout/device.dart';
import '../../../models/user.dart';
import '../../../reactive/blocs/user/user_bloc.dart';
import '../../../utilities/get_folo.dart';
import '../../../utilities/helper.dart';

class PhotoUpload extends StatefulWidget {
  const PhotoUpload({super.key, this.pageController});

  final PageController? pageController;

  @override
  State<PhotoUpload> createState() => _PhotoUploadState();
}

class _PhotoUploadState extends State<PhotoUpload> {
  final _picker = ImagePicker();
  final _userDocs = <String, String>{};
  User? _user;
  late UserBloc _userBloc;

  @override
  void initState() {
    try {
      _userBloc = UserBloc();
      _user = GetFolo.user();
      final facialPhoto = _user?.documents.firstWhere((element) => element?.documentType == 'FACIAL_PHOTO');
      _userDocs.addAll({Keys.facialPhoto: _user != null && _user!.documents.isNotEmpty ? (facialPhoto?.signedS3Url ?? '') : ''});
    } catch (e) {}
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: BlocConsumer<UserBloc, UserState>(
            bloc: _userBloc,
            listener: (context, state) {
              if (state is UserDocumentUploadedState) {
                setState(() {
                  _userDocs.addAll({state.type: state.url});
                });
              }
              if (state is UploadingUserDocumentErrorState) {
                GetFolo.snackBar(context, content: state.message);
              }
              if (state is UserRetrievedState) {
                widget.pageController?.nextPage(duration: const Duration(milliseconds: 200), curve: Curves.easeIn);
              }
              if (state is RetrievingUserErrorState) {
                GetFolo.snackBar(context, content: state.message);
              }
            },
            builder: (context, state) => Scaffold(
                // resizeToAvoidBottomInset: false,
                body: _body(state: state),
                bottomNavigationBar: _userDocs.isNotEmpty && _userDocs.length == 1 && _userDocs.values.elementAt(0).isNotEmpty
                    ? Container(
                        padding: EdgeInsets.symmetric(horizontal: Device.margin(context), vertical: Device.margin(context)*0.5),
                        width: double.infinity,
                        child: FilledButton(
                            onPressed: () {
                              if (state is! RetrievingUserState) {
                                _userBloc.add(RetrieveUserEvent());
                              }
                            },
                            child: state is RetrievingUserState ? FoloLoader() : const Text('Next')))
                    : Container(
                        padding: EdgeInsets.all(Device.margin(context)),
                        width: double.infinity,
                        child: FilledButton(
                            onPressed: () {
                              try {
                                _camera(type: Keys.facialPhoto);
                                // _uploadSheet(type: Keys.facialPhoto);
                              } catch (e) {
                                print(e);
                              }
                            },
                            child: Text('Upload Selfie'))))));
  }

  Widget _body({required UserState state}) => SingleChildScrollView(
      padding: EdgeInsets.all(Device.margin(context)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          _buildUploadBox(state: state, label: Keys.facialPhoto),
        ]),
        SizedBox(height: Device.column(context)),
        Card(
            child: Column(children: [
          ListTile(
              leading: Icon(Icons.info_outline, color: Colors.black),
              title: RichText(
                  text: TextSpan(
                      style: TextStyle(color: Colors.black, fontSize: 16.0), // Default text style
                      children: <TextSpan>[
                    TextSpan(text: 'Photo must show your face and a '),
                    TextSpan(
                      text: 'thumbs-up',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(text: ' in front of a plain, light wall.')
                  ]))),
          Padding(
              padding: EdgeInsets.symmetric(vertical: Device.margin(context)),
              child: Image.asset(Images.selfieImageExample, height: 250, width: double.infinity))
        ]))
      ]));

  Widget _buildUploadBox({required String label, required UserState state}) {
    final img = _userDocs.containsKey(label) ? _userDocs[label] ?? '' : '';
    return GestureDetector(
        onTap: (state is UploadingUserDocumentState && (state.type == label))
            ? null
            : () {
                _camera(type: Keys.facialPhoto);
                // _uploadSheet(type: label);
              },
        child: SizedBox(
          width: 150,
          height: 150,
          child: Stack(children: [
            Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  border: Border.all(color: kPrimaryLight),
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: img.isNotEmpty
                    ? Image.network(img, fit: BoxFit.contain, loadingBuilder: (BuildContext context, Widget child, ImageChunkEvent? loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Center(
                            child: CircularProgressIndicator(
                                color: kPrimaryLight,
                                value: loadingProgress.expectedTotalBytes != null
                                    ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                                    : null));
                      }, errorBuilder: (BuildContext context, Object exception, StackTrace? stackTrace) {
                        return const Icon(Icons.error); // Or a more informative error widget
                      })
                    : (state is UploadingUserDocumentState && (state.type == label))
                        ? Center(child: CircularProgressIndicator())
                        : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                            const Icon(Icons.add_circle, size: 40, color: kPrimaryLight),
                            const SizedBox(height: 10),
                            Text("Take Selfie with Thumbs Up", textAlign: TextAlign.center, style: const TextStyle(fontSize: 16))
                          ])),
            if (img.isNotEmpty)
              Positioned(
                  top: 4, // Adjust position as needed
                  right: 4,
                  child: IconButton(
                      icon: Icon(Icons.delete_forever, color: Colors.red),
                      onPressed: () {
                        setState(() {
                          _userDocs.remove(label);
                        });
                      }))
          ]),
        ));
  }

  Future _uploadSheet({required String type}) => showModalBottomSheet<dynamic>(
      isScrollControlled: true,
      constraints: BoxConstraints(minWidth: Device.isMobile(context) ? Device.width(context) : 600),
      context: context,
      builder: (context) {
        return Wrap(spacing: Device.chipSpacing(context), runSpacing: Device.chipRunSpacing(context), alignment: WrapAlignment.spaceEvenly, children: <Widget>[
          _uploadOption(
              text: 'Gallery',
              icon: Icons.photo_sharp,
              onPressed: () {
                _gallery(type: type);
              }),
          _uploadOption(
              text: 'Camera',
              icon: Icons.camera,
              onPressed: () {
                _camera(type: type);
              })
        ]);
      });

  Widget _uploadOption({required String text, required IconData icon, Function()? onPressed}) => GestureDetector(
      child: Padding(
          padding: EdgeInsets.symmetric(vertical: Device.margin(context)),
          child: Column(children: [
            IconButton(
                icon: Icon(icon),
                onPressed: onPressed,
                style: IconButton.styleFrom(side: BorderSide(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.12)))),
            SizedBox(height: Device.margin(context) * 0.5),
            Text(text)
          ])));

  Future<void> _gallery({required String type}) async {
    final file =
        await _picker.pickImage(source: ImageSource.gallery, imageQuality: Helper.getPlatform() == Keys.android || Helper.getPlatform() == Keys.web ? 50 : 20);
    final bytes = kIsWeb ? await file!.readAsBytes() : await File(file!.path).readAsBytes();
    final mimeType = kIsWeb ? file.mimeType : lookupMimeType(file.path);
    final base64EncodedDocument = 'data:${mimeType};base64,${base64Encode(bytes)}';
    print(lookupMimeType(file.path));
    Get.back();
    _userBloc.add(UploadUserDocumentEvent(type: type, data: {
      "document_type": type == Keys.nationId ? "NATIONAL_IDENTITY" : "FACIAL_PHOTO",
      "media_type": mimeType,
      "base64_encoded_document": base64EncodedDocument,
    }));
  }

  Future<void> _camera({required String type}) async {
    final file =
        await _picker.pickImage(source: ImageSource.camera, preferredCameraDevice: CameraDevice.front, imageQuality: Helper.getPlatform() == Keys.android || Helper.getPlatform() == Keys.web ? 50 : 20);
    final bytes = kIsWeb ? await file!.readAsBytes() : await File(file!.path).readAsBytes();
    final mimeType = kIsWeb ? file.mimeType : lookupMimeType(file.path);
    final base64EncodedDocument = 'data:${mimeType};base64,${base64Encode(bytes)}';
    // Get.back();
    _userBloc.add(UploadUserDocumentEvent(type: type, data: {
      "document_type": type == Keys.nationId ? "NATIONAL_IDENTITY" : "FACIAL_PHOTO",
      "media_type": mimeType,
      "base64_encoded_document": base64EncodedDocument,
    }));
  }
}
