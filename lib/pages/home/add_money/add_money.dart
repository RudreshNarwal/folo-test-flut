import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:folomoney/widgets/folo_button.dart';
import 'package:form_builder_validators/form_builder_validators.dart';

import '../../../config/keys.dart';
import '../../../layout/device.dart';

class AddMoneyPage extends StatefulWidget {
  const AddMoneyPage({super.key});

  @override
  State<AddMoneyPage> createState() => _AddMoneyPageState();
}

class _AddMoneyPageState extends State<AddMoneyPage> {
  GlobalKey<FormBuilderState> _formKey = GlobalKey<FormBuilderState>();
  final ValueNotifier<String?> _amountNotifier = ValueNotifier(null);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
            appBar: AppBar(leading: BackButton(), title: Text('Add Money'), actions: [IconButton(onPressed: () {}, icon: Icon(Icons.more_vert))]),
            body: SingleChildScrollView(
                padding: EdgeInsets.all(Device.margin(context)),
                child: Column(children: [
                  Card(
                      margin: EdgeInsets.symmetric(vertical: Device.margin(context)),
                      child: Padding(
                          padding: EdgeInsets.all(Device.margin(context)),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            SizedBox(width: double.infinity),
                            Text('Balance', style: Theme.of(context).textTheme.bodySmall),
                            Text('Ksh 12000', style: Theme.of(context).textTheme.titleMedium)
                          ]))),
                  SizedBox(height: Device.grid(context)),
                  FormBuilder(
                      key: _formKey,
                      child: Column(children: [
                        FormBuilderTextField(
                            name: Keys.amount,
                            // Changed name to 'amount' for clarity
                            decoration: InputDecoration(labelText: 'Enter Amount'),
                            keyboardType: TextInputType.number,
                            validator: FormBuilderValidators.compose([
                              FormBuilderValidators.required(),
                              FormBuilderValidators.numeric(),
                              FormBuilderValidators.min(10),
                              FormBuilderValidators.max(100000),
                            ]),
                            onChanged: (value) {
                              _amountNotifier.value = value; // Update the ValueNotifier with text field value
                            }),
                        SizedBox(height: Device.margin(context)), // Spacing between text field and chips
                        FormBuilderChoiceChip(
                            name: Keys.amountChips,
                            decoration: const InputDecoration(
                                border: OutlineInputBorder(borderSide: BorderSide.none),
                                enabledBorder: OutlineInputBorder(borderSide: BorderSide.none),
                                focusedBorder: OutlineInputBorder(borderSide: BorderSide.none),
                                errorBorder: OutlineInputBorder(borderSide: BorderSide.none)),
                            spacing: Device.chipSpacing(context),
                            runSpacing: Device.chipRunSpacing(context),
                            options: const [
                              FormBuilderChipOption(value: '5000', child: Text('Ksh 5000')),
                              FormBuilderChipOption(value: '10000', child: Text('Ksh 10000')),
                              FormBuilderChipOption(value: '20000', child: Text('Ksh 20000')),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                _formKey.currentState?.fields['amount']?.didChange(value.toString()); // Populate text field with chip value
                                _amountNotifier.value = value.toString(); // Update ValueNotifier when chip is selected
                              } else {
                                _formKey.currentState?.fields['amount']?.didChange(null);
                                _amountNotifier.value = null; // Reset ValueNotifier if chip selection is removed (if possible in your implementation)
                              }
                            }),
                      ]))
                ])),
            persistentFooterButtons: [
          ValueListenableBuilder<String?>(
              valueListenable: _amountNotifier,
              builder: (context, amountValue, child) {
                bool isButtonEnabled = amountValue != null && int.tryParse(amountValue!) != null && int.parse(amountValue!) >= 10;
                return SizedBox(
                  width: double.infinity,
                    child: FilledButton(
                        onPressed: isButtonEnabled ? () {} : null, // Disable button if not enabled
                        child: Text('Add Ksh ${amountValue ?? ''}') // Display amount in button text
                        ));
              })
        ]));
  }
}
