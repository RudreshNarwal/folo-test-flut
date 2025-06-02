// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility that Flutter provides. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:folomoney/models/beneficiary_response.dart';

void main() {
  test('list json parsing', () {

    final listJson =[
      {
        "id": 2,
        "account_holder_name": "DTB Test",
        "account_number": "0010100000660",
        "bank_code": "0026",
        "branch_code": "0026",
        "bank_name": "Equity Bank",
        "branch_name": "",
        "nickname": "Test Account",
        "is_active": true,
        "created_at": "2025-05-30T17:50:23.173939Z",
        "updated_at": "2025-05-30T17:50:23.173954Z",
        "last_used": null
      }
    ];
    print(listJson.map((e) => BeneficiaryResponse.fromJson(e as Map<String, dynamic>)).toList());
  });
}
