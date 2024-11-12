import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:folomoney/app_router.dart';
import 'package:folomoney/layout/device.dart';
import 'package:folomoney/reactive/blocs/user/user_bloc.dart';
import 'package:folomoney/utilities/preferences.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../config/color_schemes.g.dart';
import '../../config/keys.dart';
import '../../utilities/get_folo.dart';
import '../../utilities/helper.dart';
import '../../widgets/custom_fields/country_field.dart';
import '../../widgets/folo_button.dart';

class SignUp extends StatefulWidget {
  const SignUp({super.key});

  @override
  State<SignUp> createState() => _SignUpState();
}

class _SignUpState extends State<SignUp> {
  GlobalKey<FormBuilderState> _formKey = GlobalKey<FormBuilderState>();
  PageController? _pageController;
  int _currentPageIndex = 0;
  late List<Widget> _pages = [_page1(), _page2(), _page3(), _page4()];
  final Map<String, dynamic> _formData = {};
  final _picker = ImagePicker();

  @override
  void initState() {
    _pageController = PageController(initialPage: 0);
    // _handlePrefill();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
        onWillPop: _onWillPopScope,
        child: SafeArea(
            child: Scaffold(
                appBar: AppBar(
                    leading: BackButton(),
                    bottom: PreferredSize(
                        preferredSize: const Size(double.infinity, 2),
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: Device.margin(context)),
                          child: LinearProgressIndicator(value: (_currentPageIndex + .5) / (_pages.length)),
                        ))),
                body: _pageView(),
                bottomNavigationBar: Container(
                    padding: EdgeInsets.all(Device.margin(context)),
                    width: double.infinity,
                    child: BlocConsumer<UserBloc, UserState>(
                        listener: (context, state) async {
                          if (state is UserRegisteredState) {
                            await Preferences.setBool(Keys.isRegistered, true);
                            Get.offAllNamed(AppRouter.homePageRoute);
                          }
                        },
                        builder: (context, state) => FoloButton(
                            onPressed: () {
                              if (state is! UpdatingUserState && _formKey.currentState!.saveAndValidate()) {
                                final data = {
                                  ..._formKey.currentState!.value,
                                  Keys.dob: DateFormat('yyyy-MM-dd').format(_formKey.currentState!.value[Keys.dob])
                                };
                                BlocProvider.of<UserBloc>(context).add(RegisterUserEvent(data: data));
                              }
                              _pageController?.nextPage(duration: const Duration(milliseconds: 600), curve: Curves.easeOut);
                            },
                            child: state is RegisteringUserState ? CircularProgressIndicator(color: Colors.white) : Text('Next')))))));
  }

  Widget _pageView() => PageView.builder(
      controller: _pageController,
      onPageChanged: (pageIndex) {
        setState(() {
          _currentPageIndex = pageIndex;
        });
      },
      pageSnapping: false,
      allowImplicitScrolling: false,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _pages.length,
      itemBuilder: (context, pageIndex) {
        return _pages[pageIndex];
      });

  Widget _page1() => SingleChildScrollView(
      padding: EdgeInsets.all(Device.margin(context)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(height: Device.margin(context)),
        _headingAndSubHeading(heading: 'Create account', subHeading: 'Moving toward to boost wallet'),
        SizedBox(height: 38),
        FormBuilder(
            key: _formKey,
            initialValue: {
              Keys.firstName: GetFolo.user().firstName,
              Keys.middleName: GetFolo.user().middleName,
              Keys.lastName: GetFolo.user().lastName,
              Keys.dob: DateFormat('yyyy-MM-dd').format(GetFolo.user().dob),
              Keys.nationId: GetFolo.user().nationId,
              Keys.email: GetFolo.user().email,
              Keys.gender: GetFolo.user().gender,
              Keys.maritalStatus: GetFolo.user().maritalStatus,
              Keys.country: GetFolo.user().country,
              Keys.city: GetFolo.user().city,
              Keys.addressType: GetFolo.user().address?.addressType, // Accessing nested AddressResponse
              Keys.line1: GetFolo.user().address?.line1,
              Keys.line2: GetFolo.user().address?.line2,
              Keys.state: GetFolo.user().address?.state,
              Keys.code: GetFolo.user().address?.code,
            },
            child: Column(children: [
              FormBuilderTextField(
                  name: Keys.firstName,
                  decoration: InputDecoration(labelText: 'First Name'),
                  keyboardType: TextInputType.name,
                  validator: FormBuilderValidators.compose([FormBuilderValidators.required()])),
              SizedBox(height: 16),
              // FormBuilderTextField(name: Keys.middleName, decoration: InputDecoration(labelText: 'Middle Name'), keyboardType: TextInputType.name),
              // SizedBox(height: 16),
              FormBuilderTextField(
                  name: Keys.lastName,
                  decoration: InputDecoration(labelText: 'Last Name'),
                  keyboardType: TextInputType.name,
                  validator: FormBuilderValidators.compose([FormBuilderValidators.required()])),
              SizedBox(height: 16),
              FormBuilderDateTimePicker(
                  name: Keys.dob,
                  inputType: InputType.date,
                  format: DateFormat('yyyy-MM-dd'),
                  decoration:
                      InputDecoration(labelText: 'Date of Birth', hintText: 'yyyy-MM-dd', suffixIcon: const Icon(Icons.calendar_month, color: Colors.grey)),
                  valueTransformer: (value) {
                    if (value is DateTime) {
                      return DateFormat('yyyy-MM-dd').format(value);
                    }
                    return value;
                  }),
              // FormBuilderDateTimePicker(
              //     name: Keys.dob,
              //     inputType: InputType.date,
              //     format: DateFormat('yyyy-MM-dd'),
              //     decoration:
              //         InputDecoration(labelText: 'Date of Birth', hintText: 'yyyy-MM-dd', suffixIcon: const Icon(Icons.calendar_month, color: Colors.grey))),
              SizedBox(height: 16),
              FormBuilderTextField(
                  name: Keys.nationId,
                  decoration: InputDecoration(labelText: 'National ID'),
                  validator: FormBuilderValidators.compose([FormBuilderValidators.required()])),
              SizedBox(height: 16),
              FormBuilderTextField(
                  name: Keys.email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(labelText: 'Email ID'),
                  validator: FormBuilderValidators.compose([FormBuilderValidators.required(), FormBuilderValidators.email()]))
            ]))
      ]));

  Widget _page2() => SingleChildScrollView(
      padding: EdgeInsets.all(Device.margin(context)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(height: Device.margin(context)),
        _headingAndSubHeading(heading: 'More About You', subHeading: 'Help us get to know you better'),
        SizedBox(height: 38),
        FormBuilder(
            key: _formKey,
            child: Column(children: [
              Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                      padding: EdgeInsets.all(Device.margin(context)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Gender', style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: lightColorScheme.onSurface)),
                        SizedBox(height: Device.margin(context) * 0.5),
                        FormBuilderChoiceChip(
                            name: Keys.gender,
                            spacing: Device.chipSpacing(context),
                            validator: FormBuilderValidators.compose([FormBuilderValidators.required()]),
                            runSpacing: Device.chipRunSpacing(context),
                            decoration: const InputDecoration(
                                border: OutlineInputBorder(borderSide: BorderSide.none),
                                enabledBorder: OutlineInputBorder(borderSide: BorderSide.none),
                                focusedBorder: OutlineInputBorder(borderSide: BorderSide.none),
                                errorBorder: OutlineInputBorder(borderSide: BorderSide.none),
                                contentPadding: EdgeInsets.fromLTRB(0, 8, 8, 8)),
                            options: const [
                              FormBuilderChipOption(value: 'Male'),
                              FormBuilderChipOption(value: 'Female'),
                            ])
                      ]))),
              SizedBox(height: 16),
              Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                      padding: EdgeInsets.all(Device.margin(context)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Marital Status', style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: lightColorScheme.onSurface)),
                        SizedBox(height: Device.margin(context) * 0.5),
                        FormBuilderChoiceChip(
                            name: Keys.gender,
                            spacing: Device.chipSpacing(context),
                            validator: FormBuilderValidators.compose([FormBuilderValidators.required()]),
                            runSpacing: Device.chipRunSpacing(context),
                            decoration: const InputDecoration(
                                border: OutlineInputBorder(borderSide: BorderSide.none),
                                enabledBorder: OutlineInputBorder(borderSide: BorderSide.none),
                                focusedBorder: OutlineInputBorder(borderSide: BorderSide.none),
                                errorBorder: OutlineInputBorder(borderSide: BorderSide.none),
                                contentPadding: EdgeInsets.fromLTRB(0, 8, 8, 8)),
                            options: const [
                              FormBuilderChipOption(value: 'Single'),
                              FormBuilderChipOption(value: 'Married'),
                              FormBuilderChipOption(value: 'Divorced'),
                              FormBuilderChipOption(value: 'Widowed'),
                            ])
                      ]))),
              SizedBox(height: 16),
              CountryField(
                  fbKey: _formKey,
                  name: Keys.country,
                  labelText: 'Birth Country',
                  validator: FormBuilderValidators.compose([FormBuilderValidators.required()])),
              SizedBox(height: 16),
              FormBuilderTextField(
                  name: Keys.city,
                  decoration: InputDecoration(labelText: 'Birth City'),
                  keyboardType: TextInputType.name,
                  validator: FormBuilderValidators.compose([FormBuilderValidators.required()])),
              SizedBox(height: 16),
            ]))
      ]));

  Widget _page3() => SingleChildScrollView(
      padding: EdgeInsets.all(Device.margin(context)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(height: Device.margin(context)),
        _headingAndSubHeading(heading: 'Verification', subHeading: 'Securely Upload Your Documents'),
        SizedBox(height: 38),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [_buildUploadBox('Upload Nation Id'), _buildUploadBox('Upload Photo')],
        )
      ]));

  Widget _page4() => SingleChildScrollView(
      padding: EdgeInsets.all(Device.margin(context)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(height: Device.margin(context)),
        _headingAndSubHeading(heading: 'More About You', subHeading: 'Help us get to know you better'),
        SizedBox(height: 38),
        FormBuilder(
            key: _formKey,
            child: Column(children: [
              Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                      padding: EdgeInsets.all(Device.margin(context)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Address Type', style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: lightColorScheme.onSurface)),
                        SizedBox(height: Device.margin(context) * 0.5),
                        FormBuilderChoiceChip(
                            name: Keys.addressType,
                            spacing: Device.chipSpacing(context),
                            validator: FormBuilderValidators.compose([FormBuilderValidators.required()]),
                            runSpacing: Device.chipRunSpacing(context),
                            decoration: const InputDecoration(
                                border: OutlineInputBorder(borderSide: BorderSide.none),
                                enabledBorder: OutlineInputBorder(borderSide: BorderSide.none),
                                focusedBorder: OutlineInputBorder(borderSide: BorderSide.none),
                                errorBorder: OutlineInputBorder(borderSide: BorderSide.none),
                                contentPadding: EdgeInsets.fromLTRB(0, 8, 8, 8)),
                            options: const [
                              FormBuilderChipOption(value: 'PRIMARY', child: Text('Primary')),
                              FormBuilderChipOption(value: 'PHYSICAL', child: Text('Physical')),
                              FormBuilderChipOption(value: 'POSTAL', child: Text('Postal')),
                              FormBuilderChipOption(value: 'HEADQUARTERS', child: Text('Headquarters')),
                              FormBuilderChipOption(value: 'OPERATING', child: Text('Operating')),
                              FormBuilderChipOption(value: 'BRANCH', child: Text('Branch')),
                              FormBuilderChipOption(value: 'REGISTERED', child: Text('Registered')),
                            ])
                      ]))),
              SizedBox(height: 16),
              FormBuilderTextField(
                  name: Keys.line1,
                  decoration: InputDecoration(labelText: 'Address Line 1'),
                  keyboardType: TextInputType.name,
                  validator: FormBuilderValidators.compose([FormBuilderValidators.required()])),
              SizedBox(height: 16),
              FormBuilderTextField(name: Keys.line2, decoration: InputDecoration(labelText: 'Address Line 2'), keyboardType: TextInputType.name),
              SizedBox(height: 16),
              CountryField(
                  fbKey: _formKey, name: Keys.country, labelText: 'Country', validator: FormBuilderValidators.compose([FormBuilderValidators.required()])),
              SizedBox(height: 16),
              FormBuilderTextField(
                  name: Keys.state,
                  decoration: InputDecoration(labelText: 'State'),
                  keyboardType: TextInputType.name,
                  validator: FormBuilderValidators.compose([FormBuilderValidators.required()])),
              SizedBox(height: 16),
              FormBuilderTextField(
                  name: Keys.city,
                  decoration: InputDecoration(labelText: 'City'),
                  keyboardType: TextInputType.name,
                  validator: FormBuilderValidators.compose([FormBuilderValidators.required()])),
              SizedBox(height: 16),
              FormBuilderTextField(
                  name: Keys.code,
                  decoration: InputDecoration(labelText: 'Code'),
                  keyboardType: TextInputType.numberWithOptions(),
                  validator: FormBuilderValidators.compose([FormBuilderValidators.required()])),
              SizedBox(height: 16),
            ]))
      ]));

  Widget _buildUploadBox(String label) {
    return GestureDetector(
      onTap: () {
        _uploadSheet(type: label);
      },
      child: Container(
          width: 150,
          height: 150,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.teal),
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.add_circle, size: 40, color: Colors.teal),
            const SizedBox(height: 10),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16))
          ])),
    );
  }

  Widget _addImage({required int index}) => GestureDetector(
        onTap:
            // _selectedFiles.containsKey(index) || (state is UploadingProfilePicState && (state.index == index))
            //     ? null
            //     :
            () {
          // _uploadSheet(index: index);
        },
        child: Container(
            height: 180,
            width: 100,
            decoration:
                BoxDecoration(border: Border.all(color: const Color(0xff504349)), borderRadius: BorderRadius.circular(12), color: const Color(0xff2E2A38)),
            child: Center(
                child:
                    // state is UploadingProfilePicState && (state.index == index)
                    //     ? const MingalamLoader()
                    //     : _selectedFiles.containsKey(index)
                    //     ? Image.network(_selectedFiles[index]!['image'], height: 180)
                    //     :
                    const Icon(Icons.add, color: Colors.black, size: 30))),
      );

  Widget _headingAndSubHeading({required String heading, required String subHeading}) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(heading, style: TextStyle(height: 1.45, fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xff0F172A))),
        Text(subHeading, style: TextStyle(height: 1.83, fontWeight: FontWeight.normal, fontSize: 12, color: Color(0xff94A3B8)))
      ]);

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
        await _picker.pickImage(source: ImageSource.gallery, imageQuality: Helper.getPlatform() == Keys.android || Helper.getPlatform() == Keys.web ? 50 : 10);
    final bytes = await file!.readAsBytes();
    // _userBloc.add(UploadUserPicEvent(data: {Keys.user: GetMingalam.user().id, Keys.image: base64.encode(bytes)}, index: index));
  }

  Future<void> _camera({required String type}) async {
    final file =
        await _picker.pickImage(source: ImageSource.camera, imageQuality: Helper.getPlatform() == Keys.android || Helper.getPlatform() == Keys.web ? 50 : 10);
    final bytes = await file!.readAsBytes();
    // _userBloc.add(UploadUserPicEvent(data: {Keys.user: GetMingalam.user().id, Keys.image: base64.encode(bytes)}, index: index));
  }

  Future<bool> _onWillPopScope() async {
    if (_currentPageIndex != 0) {
      _pageController?.previousPage(duration: const Duration(milliseconds: 600), curve: Curves.easeOut);
    } else if (_currentPageIndex == 0) {
      Get.back();
    }
    return false;
  }
}
