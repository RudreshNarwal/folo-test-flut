import 'package:flutter/material.dart';
import 'package:folomoney/config/colors.dart';

import '../../config/constants.dart';

class FoloButton extends StatelessWidget {
  const FoloButton({Key? key, this.child, required this.onPressed, this.width, this.height}) : super(key: key);
  final Widget? child;
  final double? width;
  final double? height;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
        width: width ?? double.infinity,
        height: height ?? 52,
        child: ElevatedButton(
            onPressed: onPressed,
            style: Theme.of(context).elevatedButtonTheme.style?.copyWith(
                shape: MaterialStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(kButtonRadius))),
                backgroundColor: MaterialStateProperty.all(kPrimaryLight),
                foregroundColor: MaterialStateProperty.all(Colors.white)),
            child: child));
  }
}
