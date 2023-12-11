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

class FoloElevatedButtonWithGradient extends StatelessWidget {
  const FoloElevatedButtonWithGradient({Key? key, required this.onPressed, this.buttonPadding, required this.child})
      : super(key: key);
  final VoidCallback? onPressed;
  final EdgeInsetsGeometry? buttonPadding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(kButtonRadius),
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: kFoloYellowGradient)),
        child: ElevatedButton(
            onPressed: onPressed,
            style: Theme.of(context).elevatedButtonTheme.style?.copyWith(
                backgroundColor: MaterialStateProperty.all(Colors.transparent),
                foregroundColor: MaterialStateProperty.all(Colors.white),
                surfaceTintColor: MaterialStateProperty.all(Colors.transparent),
                shadowColor: MaterialStateProperty.all(Colors.transparent)),
            child: child));
  }
}

class FoloElevatedButtonWithIconAndGradient extends StatelessWidget {
  const FoloElevatedButtonWithIconAndGradient(
      {Key? key, this.label, this.textDirection, required this.onPressed, this.buttonPadding, required this.icon})
      : super(key: key);
  final Widget? label;
  final VoidCallback? onPressed;
  final EdgeInsetsGeometry? buttonPadding;
  final Widget icon;
  final TextDirection? textDirection;

  @override
  Widget build(BuildContext context) {
    return label == null
        ? FoloElevatedButtonWithGradient(
            onPressed: () {}, child: label ?? const Center(child: CircularProgressIndicator(color: Colors.white)))
        : Directionality(
            textDirection: textDirection ?? TextDirection.rtl,
            child: Container(
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(kButtonRadius),
                    color: onPressed != null ? null : Colors.grey,
                    gradient: onPressed != null
                        ? LinearGradient(begin: Alignment.centerLeft, end: Alignment.centerRight, colors: kFoloYellowGradient)
                        : null),
                child: ElevatedButton.icon(
                    onPressed: onPressed,
                    icon: icon,
                    style: Theme.of(context).elevatedButtonTheme.style?.copyWith(
                        backgroundColor: MaterialStateProperty.all(Colors.transparent),
                        foregroundColor: MaterialStateProperty.all(Colors.white),
                        surfaceTintColor: MaterialStateProperty.all(Colors.transparent),
                        shadowColor: MaterialStateProperty.all(Colors.transparent)),
                    label: FittedBox(child: label ?? const Center(child: CircularProgressIndicator(color: Colors.white))))));
  }
}
