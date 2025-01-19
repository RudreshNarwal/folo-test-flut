import 'package:flutter/material.dart';

class HeadingSubHeading extends StatelessWidget {
  const HeadingSubHeading({super.key, this.subHeading = '', this.heading = '', this.txtColor = Colors.white});

  final String heading;
  final String subHeading;
  final Color txtColor;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(heading, style: TextStyle(height: 1.45, fontWeight: FontWeight.bold, fontSize: 16, color: txtColor)),
      Text(subHeading, style: TextStyle(height: 1.83, fontWeight: FontWeight.normal, fontSize: 12, color: txtColor))
    ]);
  }
}
