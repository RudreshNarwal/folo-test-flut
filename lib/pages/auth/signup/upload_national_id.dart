import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:folomoney/config/colors.dart';
import 'package:folomoney/widgets/heading_subHeading.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';

import '../../../config/keys.dart';
import '../../../layout/device.dart';
import '../../../models/user.dart';
import '../../../reactive/blocs/user/user_bloc.dart';
import '../../../utilities/get_folo.dart';
import '../../../utilities/helper.dart';
import '../../../widgets/folo_button.dart';
import '../../../widgets/loader.dart';

class UploadNationalId extends StatefulWidget {
  const UploadNationalId({super.key, this.pageController});

  final PageController? pageController;

  @override
  State<UploadNationalId> createState() => _UploadNationalIdState();
}

class _UploadNationalIdState extends State<UploadNationalId> {
  final _picker = ImagePicker();
  final _userDocs = <String, String>{};
  User? _user;
  late final UserBloc _userBloc;

  @override
  void initState() {
    try {
      _user = GetFolo.user();
      final nationId = _user?.documents.firstWhere((element) => element?.documentType == 'NATIONAL_IDENTITY');
      _userDocs.addAll({Keys.nationId: _user != null && _user!.documents.isNotEmpty ? (nationId?.signedS3Url ?? '') : ''});
    } catch (e) {}
    try {
      final nationIdBack = _user?.documents.firstWhere((element) => element?.documentType == 'BACK_OF_NATIONAL_IDENTITY');
      _userDocs.addAll({Keys.nationIdBack: _user != null && _user!.documents.isNotEmpty ? (nationIdBack?.signedS3Url ?? '') : ''});
    } catch (e) {}
    _userBloc = UserBloc();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child:BlocConsumer<UserBloc, UserState>(
            bloc: _userBloc,
            listener: (context, state) {
              if (state is AnalyzedIdState) {
                widget.pageController?.nextPage(duration: const Duration(milliseconds: 200), curve: Curves.easeIn);
              }
              if (state is AnalyzingIdErrorState) {
                GetFolo.snackBar(context, content: state.message);
              }
              if (state is UserDocumentUploadedState) {
                setState(() {
                  _userDocs.addAll({state.type: state.url});
                });
              }
              if (state is UploadingUserDocumentErrorState) {
                GetFolo.snackBar(context, content: state.message);
              }
            },
            builder: (context, state) => Scaffold(
            resizeToAvoidBottomInset: false,
            body: _body(state: state),
            bottomNavigationBar:  Container(
                    padding: EdgeInsets.all(Device.margin(context)),
                    width: double.infinity,
                    child: FilledButton(
                        onPressed: () {
                          if (state is! AnalyzingIdState && _userDocs.isNotEmpty && _userDocs.length == 2) {
                            _userBloc.add(AnalyzeIdEvent());
                          }
                        },
                        child: state is AnalyzingIdState ? FoloLoader() : const Text('Next'))))));
  }

  Widget _body({required UserState state}) =>Padding(
          padding: EdgeInsets.all(Device.margin(context)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [_buildUploadBox(state: state, label: Keys.nationId), _buildUploadBox(state: state, label: Keys.nationIdBack)],
            )
          ]));

  Widget _buildUploadBox({required String label, required UserState state}) {
    final img = _userDocs.containsKey(label) ? _userDocs[label] ?? '' : '';
    print(_userDocs);
    print('$label $img');
    return GestureDetector(
        onTap: (state is UploadingUserDocumentState && (state.type == label))
            ? null
            : () {
          _uploadSheet(type: label);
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
                  Text(label == Keys.nationId ? "National ID Front" : "National ID Back", textAlign: TextAlign.center, style: const TextStyle(fontSize: 16))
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
      "document_type": type == Keys.nationId ? "NATIONAL_IDENTITY" : "BACK_OF_NATIONAL_IDENTITY",
      "media_type": mimeType,
      "base64_encoded_document": base64EncodedDocument,
    }));
  }

  Future<void> _camera({required String type}) async {
    final file =
    await _picker.pickImage(source: ImageSource.camera, imageQuality: Helper.getPlatform() == Keys.android || Helper.getPlatform() == Keys.web ? 50 : 20);
    final bytes = kIsWeb ? await file!.readAsBytes() : await File(file!.path).readAsBytes();
    final mimeType = kIsWeb ? file.mimeType : lookupMimeType(file.path);
    final base64EncodedDocument = 'data:${mimeType};base64,${base64Encode(bytes)}';
    Get.back();
    _userBloc.add(UploadUserDocumentEvent(type: type, data: {
      "document_type": type == Keys.nationId ? "NATIONAL_IDENTITY" : "BACK_OF_NATIONAL_IDENTITY",
      "media_type": mimeType,
      "base64_encoded_document": base64EncodedDocument,
    }));
  }
}
