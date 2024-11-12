import 'package:flutter/material.dart';

class HeadingSubHeading extends StatelessWidget {
  const HeadingSubHeading({super.key, this.subHeading = '', this.heading = ''});

  final String heading;
  final String subHeading;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(heading, style: TextStyle(height: 1.45, fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xff0F172A))),
      Text(subHeading, style: TextStyle(height: 1.83, fontWeight: FontWeight.normal, fontSize: 12, color: Color(0xff94A3B8)))
    ]);
  }
}
