import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:folomoney/config/colors.dart';
import 'package:folomoney/layout/device.dart';
import 'package:folomoney/reactive/blocs/user/user_bloc.dart';
import 'package:folomoney/utilities/get_folo.dart';
import 'package:folomoney/widgets/folo_button.dart';
import 'package:folomoney/widgets/loader.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';

class BridgeDocumentUpload extends StatefulWidget {
  final PageController pageController;
  final String documentType;
  final bool hasFrontBack;

  const BridgeDocumentUpload({
    super.key,
    required this.pageController,
    required this.documentType,
    this.hasFrontBack = false,
  });

  @override
  State<BridgeDocumentUpload> createState() => _BridgeDocumentUploadState();
}

class _BridgeDocumentUploadState extends State<BridgeDocumentUpload> {
  XFile? _frontImage;
  XFile? _backImage;
  String? _documentNumber; // Single document number for both front and back
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _prefillExistingDocuments();
  }

  void _prefillExistingDocuments() {
    try {
      final user = GetFolo.user();
      
      // Find front document
      final frontDocument = user.documents.firstWhere(
        (doc) => doc?.documentType == widget.documentType,
        orElse: () => null,
      );
      
      if (frontDocument != null) {
        setState(() {
          _documentNumber = frontDocument.documentNumber;
          // Create XFile from URL for display purposes
          if (frontDocument.signedS3Url != null) {
            _frontImage = XFile(frontDocument.signedS3Url!);
          }
        });
      }
      
      // Find back document if needed
      if (widget.hasFrontBack) {
        final backDocumentType = _getBackDocumentType();
        final backDocument = user.documents.firstWhere(
          (doc) => doc?.documentType == backDocumentType,
          orElse: () => null,
        );
        
        if (backDocument != null && backDocument.signedS3Url != null) {
          setState(() {
            _backImage = XFile(backDocument.signedS3Url!);
          });
        }
      }
    } catch (e) {
      // Documents not found, do nothing
    }
  }

  String get _documentDisplayName {
    switch (widget.documentType) {
      case 'SOCIAL_SECURITY_NUMBER':
        return 'Social Security Number';
      case 'DRIVERS_LICENSE':
        return 'Driver\'s License';
      case 'PASSPORT':
        return 'Passport';
      case 'BANK_STATEMENT':
        return 'Bank Statement';
      case 'UTILITY_BILL':
        return 'Utility Bill';
      case 'GOVERNMENT_ISSUED_LETTER':
        return 'Government Letter';
      case 'RESIDENTIAL_LEASE_AGREEMENT':
        return 'Lease Agreement';
      default:
        return 'Document';
    }
  }

  String get _documentDescription {
    switch (widget.documentType) {
      case 'SOCIAL_SECURITY_NUMBER':
        return 'Upload a clear photo of your Social Security card';
      case 'DRIVERS_LICENSE':
        return 'Upload clear photos of both sides of your driver\'s license';
      case 'PASSPORT':
        return widget.hasFrontBack 
            ? 'Upload clear photos of your passport (photo page and back)'
            : 'Upload a clear photo of your passport photo page';
      case 'BANK_STATEMENT':
        return 'Upload a recent bank statement or utility bill as proof of address';
      case 'UTILITY_BILL':
        return 'Upload a recent utility bill as proof of address';
      case 'GOVERNMENT_ISSUED_LETTER':
        return 'Upload a government-issued letter as proof of address';
      case 'RESIDENTIAL_LEASE_AGREEMENT':
        return 'Upload your lease agreement as proof of address';
      default:
        return 'Upload a clear photo of your document';
    }
  }

  IconData get _documentIcon {
    switch (widget.documentType) {
      case 'SOCIAL_SECURITY_NUMBER':
        return Icons.credit_card;
      case 'DRIVERS_LICENSE':
        return Icons.drive_eta;
      case 'PASSPORT':
        return Icons.flight_takeoff;
      case 'BANK_STATEMENT':
      case 'UTILITY_BILL':
      case 'GOVERNMENT_ISSUED_LETTER':
      case 'RESIDENTIAL_LEASE_AGREEMENT':
        return Icons.description;
      default:
        return Icons.document_scanner;
    }
  }

  Future<void> _pickImage({required bool isFront}) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
        maxWidth: 1024,
        maxHeight: 1024,
      );

      if (image != null) {
        setState(() {
          if (isFront) {
            _frontImage = image;
          } else {
            _backImage = image;
          }
        });

        // For front side or single documents, ask for document number
        if (isFront || !widget.hasFrontBack) {
          await _showDocumentNumberDialog(isFront: isFront, imageFile: image);
        } else {
          // For back side when we already have document number, upload directly
          await _uploadDocument(isFront: false, imageFile: image);
        }
      }
    } catch (e) {
      GetFolo.errorSnackBar(context, content: 'Failed to capture image');
    }
  }

  Future<void> _showDocumentNumberDialog({required bool isFront, required XFile imageFile}) async {
    final GlobalKey<FormBuilderState> formKey = GlobalKey<FormBuilderState>();
    
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 24,
            right: 24,
            top: 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Enter Document Number',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: kPrimaryLight,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      // Remove the captured image if user cancels
                      setState(() {
                        if (isFront) {
                          _frontImage = null;
                        } else {
                          _backImage = null;
                        }
                      });
                    },
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Please enter the document number from your ${_documentDisplayName.toLowerCase()}',
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xff64748B),
                ),
              ),
              const SizedBox(height: 20),
              FormBuilder(
                key: formKey,
                child: FormBuilderTextField(
                  name: 'documentNumber',
                  decoration: InputDecoration(
                    labelText: 'Document Number',
                    hintText: 'Enter document number',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: kPrimaryLight, width: 2),
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                  ),
                  validator: FormBuilderValidators.compose([
                    FormBuilderValidators.required(errorText: 'Document number is required'),
                    FormBuilderValidators.minLength(3, errorText: 'Document number must be at least 3 characters'),
                  ]),
                  textCapitalization: TextCapitalization.characters,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FoloButton(
                  onPressed: () async {
                    if (formKey.currentState!.saveAndValidate()) {
                      final documentNumber = formKey.currentState!.value['documentNumber'] as String;
                      setState(() {
                        _documentNumber = documentNumber;
                      });
                      Navigator.of(context).pop();
                      await _uploadDocument(isFront: isFront, imageFile: imageFile);
                    }
                  },
                  child: const Text('Continue'),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Future<void> _uploadDocument({required bool isFront, required XFile imageFile}) async {
    setState(() {
      _isUploading = true;
    });

    try {
      final bytes = kIsWeb ? await imageFile.readAsBytes() : await File(imageFile.path).readAsBytes();
      final mimeType = kIsWeb ? imageFile.mimeType : lookupMimeType(imageFile.path);
      final base64EncodedDocument = 'data:${mimeType ?? "image/jpeg"};base64,${base64Encode(bytes)}';

      final documentType = isFront ? widget.documentType : _getBackDocumentType();

      BlocProvider.of<UserBloc>(context).add(
        UploadUserDocumentEvent(
          data: {
            "document_type": documentType,
            "media_type": mimeType ?? "image/jpeg",
            "document_number": _documentNumber,
            "base64_encoded_document": base64EncodedDocument,
          },
          type: documentType,
        ),
      );
    } catch (e) {
      setState(() {
        _isUploading = false;
      });
      GetFolo.errorSnackBar(context, content: 'Failed to upload document');
    }
  }



  String _getBackDocumentType() {
    switch (widget.documentType) {
      case 'DRIVERS_LICENSE':
        return 'BACK_OF_DRIVERS_LICENSE';
      case 'PASSPORT':
        return 'BACK_OF_PASSPORT';
      default:
        return 'BACK_OF_${widget.documentType}';
    }
  }

  Widget _buildImageWidget(XFile image) {
    // Check if this is a URL (prefilled image) or local file
    if (image.path.startsWith('http')) {
      // This is a URL from backend
      return Image.network(
        image.path,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return const Center(child: CircularProgressIndicator());
        },
        errorBuilder: (context, error, stackTrace) {
          return const Center(
            child: Icon(Icons.error, color: Colors.red, size: 48),
          );
        },
      );
    } else {
      // This is a local file
      return kIsWeb
          ? FutureBuilder<Uint8List>(
              future: image.readAsBytes(),
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return Image.memory(
                    snapshot.data!,
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.cover,
                  );
                }
                return const Center(child: CircularProgressIndicator());
              },
            )
          : Image.file(
              File(image.path),
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
            );
    }
  }

  bool _canProceed() {
    if (widget.hasFrontBack) {
      return _frontImage != null && _backImage != null && _documentNumber != null;
    }
    return _frontImage != null && _documentNumber != null;
  }

  bool _hasNewImages() {
    // Check if we have new images that need to be uploaded
    final frontIsNew = _frontImage != null && !_frontImage!.path.startsWith('http');
    final backIsNew = _backImage != null && !_backImage!.path.startsWith('http');
    
    if (widget.hasFrontBack) {
      return frontIsNew || backIsNew;
    }
    return frontIsNew;
  }

  void _proceedToNext() {
    // If we have prefilled images and no new images to upload, proceed directly
    if (_canProceed() && !_hasNewImages()) {
      widget.pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else if (_canProceed() && _hasNewImages()) {
      // Upload new images first
      _uploadNewImages();
    }
  }

  Future<void> _uploadNewImages() async {
    setState(() {
      _isUploading = true;
    });

    try {
      // Upload front image if it's new
      if (_frontImage != null && !_frontImage!.path.startsWith('http')) {
        await _uploadDocument(isFront: true, imageFile: _frontImage!);
      }

      // Upload back image if it's new and exists
      if (widget.hasFrontBack && _backImage != null && !_backImage!.path.startsWith('http')) {
        await _uploadDocument(isFront: false, imageFile: _backImage!);
      }

      // If no new uploads needed, proceed directly
      if (!_hasNewImages()) {
        setState(() {
          _isUploading = false;
        });
        widget.pageController.nextPage(
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      }
    } catch (e) {
      setState(() {
        _isUploading = false;
      });
      GetFolo.errorSnackBar(context, content: 'Failed to upload documents');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<UserBloc, UserState>(
      listener: (context, state) {
        if (state is UserDocumentUploadedState) {
          setState(() {
            _isUploading = false;
          });
          
          // Check if we have all required documents uploaded
          if (!widget.hasFrontBack) {
            // Single document - proceed immediately
            _proceedToNext();
          } else {
            // Front/back documents - check if both are uploaded
            if (_frontImage != null && _backImage != null && _documentNumber != null) {
              _proceedToNext();
            }
          }
        } else if (state is UploadingUserDocumentErrorState) {
          setState(() {
            _isUploading = false;
          });
          GetFolo.errorSnackBar(context, content: state.message);
        }
      },
      child: Padding(
        padding: EdgeInsets.all(Device.margin(context)),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    SizedBox(height: Device.margin(context)),
                    _buildDocumentInfo(),
                    SizedBox(height: Device.margin(context) * 2),
                    if (widget.hasFrontBack) 
                      _buildFrontBackUpload()
                    else 
                      _buildSingleUpload(),
                    SizedBox(height: Device.margin(context) * 2),
                    _buildUploadTips(),
                  ],
                ),
              ),
            ),
            _buildBottomButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentInfo() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: kPrimaryLight.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kPrimaryLight.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: kPrimaryLight.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _documentIcon,
              size: 40,
              color: kPrimaryLight,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _documentDisplayName,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xff0F172A),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            _documentDescription,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xff64748B),
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSingleUpload() {
    return _buildUploadCard(
      title: 'Upload $_documentDisplayName',
      image: _frontImage,
      isFront: true,
      onTap: () => _pickImage(isFront: true),
    );
  }

  Widget _buildFrontBackUpload() {
    return Column(
      children: [
        _buildUploadCard(
          title: 'Front Side',
          image: _frontImage,
          isFront: true,
          onTap: () => _pickImage(isFront: true),
        ),
        const SizedBox(height: 16),
        _buildUploadCard(
          title: 'Back Side',
          image: _backImage,
          isFront: false,
          onTap: () => _pickImage(isFront: false),
        ),
      ],
    );
  }

  void _deleteImage({required bool isFront}) {
    final imageToDelete = isFront ? _frontImage : _backImage;
    
    // Show confirmation dialog for prefilled images
    if (imageToDelete != null && imageToDelete.path.startsWith('http')) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Replace Document'),
            content: const Text('This will replace your existing document. Are you sure?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  _clearImage(isFront: isFront);
                },
                child: const Text('Replace'),
              ),
            ],
          );
        },
      );
    } else {
      _clearImage(isFront: isFront);
    }
  }

  void _clearImage({required bool isFront}) {
    setState(() {
      if (isFront) {
        _frontImage = null;
      } else {
        _backImage = null;
      }
      
      // If deleting front image or single document, also clear document number
      if (isFront || !widget.hasFrontBack) {
        _documentNumber = null;
      }
    });
  }

  Widget _buildUploadCard({
    required String title,
    required XFile? image,
    required bool isFront,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        height: 200,
        decoration: BoxDecoration(
          border: Border.all(
            color: image != null ? Colors.green : Colors.grey.shade300,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(12),
          color: image != null ? Colors.green.withOpacity(0.1) : Colors.grey.shade50,
        ),
        child: image != null
            ? Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: _buildImageWidget(image),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: InkWell(
                            onTap: () => _deleteImage(isFront: isFront),
                            borderRadius: BorderRadius.circular(20),
                            child: const Icon(
                              Icons.delete_forever,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Icon(
                            Icons.check,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_documentNumber != null)
                    Positioned(
                      bottom: 8,
                      left: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Doc #: $_documentNumber',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.camera_alt,
                    size: 48,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap to capture',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildUploadTips() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb_outline, color: Colors.blue, size: 20),
              const SizedBox(width: 8),
              const Text(
                'Photo Tips',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            '• Ensure good lighting and avoid shadows\n'
            '• Keep the document flat and fully visible\n'
            '• Make sure all text is clear and readable\n'
            '• Avoid glare or reflections',
            style: TextStyle(fontSize: 12, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButton() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(top: 16),
        child: SizedBox(
          width: double.infinity,
          child: FoloButton(
            onPressed: _canProceed() && !_isUploading ? _proceedToNext : null,
            child: _isUploading
                ? const FoloLoader()
                : Text(_canProceed() 
                    ? (_hasNewImages() ? 'Upload & Continue' : 'Continue')
                    : 'Capture ${widget.hasFrontBack ? 'Both Sides' : 'Document'}'),
          ),
        ),
      ),
    );
  }
} 