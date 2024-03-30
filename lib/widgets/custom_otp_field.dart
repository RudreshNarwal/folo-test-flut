import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:folomoney/config/colors.dart';
import 'package:folomoney/config/constants.dart';
import 'package:pin_code_fields/pin_code_fields.dart';


class CustomOtpField extends StatefulWidget {
  const CustomOtpField(
      {Key? key,
      required this.name,
      required this.fbKey,
      this.length,
      this.textEditingController,
      this.onSubmitted,
      this.fieldHeight = 58,
      this.fieldWidth = 51})
      : super(key: key);
  final GlobalKey<FormBuilderState> fbKey;
  final String name;
  final int? length;
  final TextEditingController? textEditingController;
  final VoidCallback? onSubmitted;
  final double fieldHeight;
  final double fieldWidth;

  @override
  _CustomOtpFieldState createState() => _CustomOtpFieldState();
}

class _CustomOtpFieldState extends State<CustomOtpField> {
  String? _val;
  StreamController<ErrorAnimationType>? errorController;
  late TextEditingController textEditingController;

  @override
  void initState() {
    super.initState();
    if (widget.textEditingController == null) {
      textEditingController = TextEditingController(text: widget.fbKey.currentState?.initialValue[widget.name]);
    } else {
      textEditingController = widget.textEditingController!;
    }
    _val = widget.fbKey.currentState?.initialValue[widget.name];
  }

  @override
  Widget build(BuildContext context) {
    return FormBuilderField(
      initialValue: widget.fbKey.currentState?.initialValue[widget.name],
      name: widget.name,
      builder: (field) {
        return InputDecorator(
            decoration: InputDecoration(
                labelText: '',
                contentPadding: const EdgeInsets.only(top: 10.0, bottom: 0.0),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                errorText: field.errorText),
            child: PinCodeTextField(
              autoDisposeControllers: false,
              appContext: context,
              length: widget.length ?? 4,
              animationType: AnimationType.fade,
              autoDismissKeyboard: true,
              onSubmitted: (value) {
                if (widget.onSubmitted != null) {
                  widget.onSubmitted!();
                }
              },
              pinTheme: PinTheme(
                errorBorderColor: Colors.transparent,
                shape: PinCodeFieldShape.box,
                borderRadius: BorderRadius.circular(kBorderRadius),
                fieldHeight: widget.fieldHeight,
                fieldWidth: widget.fieldWidth,
                activeFillColor: Colors.grey,
                activeColor: Colors.grey,
                inactiveColor: Colors.grey,
                inactiveFillColor: Colors.grey,
                selectedColor: kPrimaryLight,
                borderWidth: 1
              ),
              textStyle: Theme.of(context).textTheme.titleSmall,
              errorTextSpace: 23.5,
              enableActiveFill: false,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              enablePinAutofill: true,
              errorAnimationController: errorController,
              controller: textEditingController,
              keyboardType: TextInputType.number,
              onCompleted: (v) {
                updateValue(value: v, field: field);
              },
              onChanged: (v) {},
              beforeTextPaste: (text) {
                return true;
              },
            ));
      },
    );
  }

  void updateValue({required String value, required FormFieldState field}) {
    setState(() {
      _val = value;
    });
    field.didChange(_val);
  }
}
