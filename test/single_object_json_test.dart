// // This is a basic Flutter widget test.
// //
// // To perform an interaction with a widget in your test, use the WidgetTester
// // utility that Flutter provides. For example, you can send tap and scroll
// // gestures. You can also use WidgetTester to find child widgets in the widget
// // tree, read text, and verify that the values of widget properties are correct.
//
// import 'dart:convert';
//
// import 'package:aio/models/gst_invoice.dart';
// import 'package:aio/models/sanjai_case.dart';
// import 'package:flutter_test/flutter_test.dart';
//
// void main() {
//   test('single object json parsing', () {
//     const str ='{"Name":"Abhishek Agarwal","agent_id":209487,"sales_case_id":62029,"zone":"North","Date of Visit":1725840000000,"visit_timestamp":1725911014162,"Case Id":"100053","Customer Id":"PRG1026861","Buyer Name":"M/S  Narayan Distributors","Seller Name":"Progcap TL","Anchor Name":"Progcap TL","City":"Bareilly","State":"Uttar Pradesh","Industry":"Progcap TL","Overdue Amount":0.0,"Outstanding":6249999.98,"Meeting outcome":"Successful","Meeting Date":"2024-09-09 00:00:00.000","Meeting Mode":"Physical","Primary Purpose":null,"Overall DB outlook":"Grow Aggressively"}';
//     final schemeJson = jsonDecode(str);
//     print(SanjAICase.fromJson(schemeJson));
//   });
// }
