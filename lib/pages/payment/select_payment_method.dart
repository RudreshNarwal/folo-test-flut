import 'package:flutter/material.dart';
import 'package:folomoney/app_router.dart';
import 'package:folomoney/widgets/folo_button.dart';
import 'package:get/get.dart';

class SelectPaymentMethod extends StatefulWidget {
  const SelectPaymentMethod({super.key});

  @override
  State<SelectPaymentMethod> createState() => _SelectPaymentMethodState();
}

class _SelectPaymentMethodState extends State<SelectPaymentMethod> {
  late int _selectedOption;
  static final _options = ['Add Credit/Debit Card', 'Folo Money', 'M-Pesa', 'Airtel money'];

  @override
  void initState() {
    _selectedOption = 1;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
      appBar: AppBar(leading: BackButton()),
      body: _body,
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(10),
        child: FoloButton(onPressed: () {
          Get.toNamed(AppRouter.paymentStatusPageRoute);
        }, child: Text('Update Method')),
      ),
    ));
  }

  Widget get _body => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(height: 20),
        Padding(
          padding: EdgeInsets.only(left: 20.0),
          child: Text('Select Payment Method',
              style: TextStyle(fontSize: 16, color: Color(0xff0F172A), height: 1.85, fontWeight: FontWeight.bold)),
        ),
        SizedBox(height: 32),
        ...List.generate(
            _options.length,
            (index) => GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedOption = index + 1;
                  });
                },
                child: Row(children: [
                  Radio(
                      value: index + 1,
                      groupValue: _selectedOption,
                      onChanged: (value) {
                        setState(() {
                          _selectedOption = value!;
                        });
                      }),
                  Text(_options.elementAt(index), style: TextStyle(fontSize: 12, height: 1.85, color: Color(0xff0F172A)))
                ])))
      ]);
}
