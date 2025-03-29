import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';

import '../config/keys.dart';

class FoloSearchField extends StatelessWidget {
  const FoloSearchField({Key? key, this.onChanged, this.suffixOnPressed, this.suffix, this.hintText}) : super(key: key);
  final ValueChanged? onChanged;
  final VoidCallback? suffixOnPressed;
  final Widget? suffix;
  final String? hintText;

  @override
  Widget build(BuildContext context) {
    return FormBuilderTextField(
        name: Keys.search,
        onChanged: onChanged,
        style: Theme.of(context).textTheme.bodyMedium,
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search, size: 20, color: Colors.grey),
          suffixIcon: _suffixIcon(),
          hintStyle: const TextStyle(color: Colors.blueGrey, fontSize: 20, height: 1.35, fontWeight: FontWeight.normal),
          hintText: hintText ?? 'Search',
          isDense: true,
          filled: true,
          // fillColor:
        ));
  }

  Widget _suffixIcon() {
    if (suffix != null) {
      return suffix!;
    } else if (suffixOnPressed != null) {
      return IconButton(onPressed: suffixOnPressed, icon: const Icon(Icons.tune, size: 24, color: Colors.grey));
    } else {
      return const SizedBox();
    }
  }
}
