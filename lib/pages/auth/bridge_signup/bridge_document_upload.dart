import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:folomoney/config/colors.dart';
import 'package:folomoney/layout/device.dart';
import 'package:folomoney/reactive/blocs/user/user_bloc.dart';
import 'package:folomoney/utilities/get_folo.dart';
import 'package:folomoney/widgets/folo_button.dart';
import 'package:folomoney/widgets/loader.dart';
import 'package:image_picker/image_picker.dart';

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
  File? _frontImage;
  File? _backImage;
  bool _isUploading = false;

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
            _frontImage = File(image.path);
          } else {
            _backImage = File(image.path);
          }
        });
      }
    } catch (e) {
      GetFolo.errorSnackBar(context, content: 'Failed to capture image');
    }
  }

  Future<void> _uploadDocuments() async {
    if (!_canProceed()) return;

    setState(() {
      _isUploading = true;
    });

    try {
      // Upload front image
      if (_frontImage != null) {
        BlocProvider.of<UserBloc>(context).add(
          UploadUserDocumentEvent(
            data: {'file': _frontImage!.path},
            type: widget.documentType,
          ),
        );
      }

      // Upload back image if required
      if (widget.hasFrontBack && _backImage != null) {
        final backDocumentType = _getBackDocumentType();
        BlocProvider.of<UserBloc>(context).add(
          UploadUserDocumentEvent(
            data: {'file': _backImage!.path},
            type: backDocumentType,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isUploading = false;
      });
      GetFolo.errorSnackBar(context, content: 'Failed to upload documents');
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

  bool _canProceed() {
    if (widget.hasFrontBack) {
      return _frontImage != null && _backImage != null;
    }
    return _frontImage != null;
  }

  void _proceedToNext() {
    widget.pageController.nextPage(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<UserBloc, UserState>(
      listener: (context, state) {
        if (state is UserDocumentUploadedState) {
          setState(() {
            _isUploading = false;
          });
          _proceedToNext();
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
      onTap: () => _pickImage(isFront: true),
    );
  }

  Widget _buildFrontBackUpload() {
    return Column(
      children: [
        _buildUploadCard(
          title: 'Front Side',
          image: _frontImage,
          onTap: () => _pickImage(isFront: true),
        ),
        const SizedBox(height: 16),
        _buildUploadCard(
          title: 'Back Side',
          image: _backImage,
          onTap: () => _pickImage(isFront: false),
        ),
      ],
    );
  }

  Widget _buildUploadCard({
    required String title,
    required File? image,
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
                    child: Image.file(
                      image,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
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
            onPressed: _canProceed() && !_isUploading ? _uploadDocuments : null,
            child: _isUploading
                ? const FoloLoader()
                : Text(_canProceed() ? 'Continue' : 'Capture ${widget.hasFrontBack ? 'Both Sides' : 'Document'}'),
          ),
        ),
      ),
    );
  }
} 