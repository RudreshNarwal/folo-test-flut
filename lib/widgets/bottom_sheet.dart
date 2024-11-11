import 'package:flutter/material.dart';

import '../layout/device.dart';

Future<void> foloBottomSheet(context,
    {required Widget child,
      bool isDismissible = false,
      bool isDraggableSheet = false,
      double? initialChildSize,
      double? minChildSize,
      double? maxChildSize,
      bool isStateful = false,
      Color barrierColor = const Color(0xED000000),
      BoxConstraints? constraints,
      EdgeInsetsGeometry? padding}) {
  Widget childView(context) => Padding(
      padding: MediaQuery.of(context).viewInsets,
      child: Container(padding: padding ?? EdgeInsets.all(Device.margin(context)), child: child));

  Widget renderView(context) => isStateful
      ? StatefulBuilder(builder: (context, setState) {
    return childView(context);
  })
      : childView(context);

  return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      constraints: constraints ?? BoxConstraints(maxWidth: Device.isMobile(context) ? Device.width(context) : 600),
      barrierColor: barrierColor,
      isDismissible: isDismissible,
      builder: (BuildContext context) {
        if (isDraggableSheet) {
          return DraggableScrollableSheet(
              initialChildSize: initialChildSize ?? 0.5,
              minChildSize: minChildSize ?? 0.25,
              maxChildSize: 0.9,
              builder: (context, scrollController) =>
                  SingleChildScrollView(controller: scrollController, child: renderView(context)));
        }
        return renderView(context);
      });
}
