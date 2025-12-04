// import 'dart:async';
// import 'dart:io';
// import 'package:connectivity_plus/connectivity_plus.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
//
// import '../app_router.dart';
//
// class ConnectionStatusListener {
//   static final _singleton = ConnectionStatusListener._internal();
//
//   ConnectionStatusListener._internal();
//
//   bool hasShownNoInternet = false;
//
//   final Connectivity _connectivity = Connectivity();
//
//   static ConnectionStatusListener getInstance() => _singleton;
//
//   bool hasConnection = false;
//
//   StreamController connectionChangeController = StreamController.broadcast();
//
//   Stream get connectionChange => connectionChangeController.stream;
//
//   void _connectionChange(List<ConnectivityResult> result) {
//     checkConnection();
//   }
//
//   Future<bool> checkConnection() async {
//     bool previousConnection = hasConnection;
//
//     try {
//       final result = await InternetAddress.lookup('google.com');
//       if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
//         hasConnection = true;
//       } else {
//         hasConnection = false;
//       }
//     } on SocketException catch (_) {
//       hasConnection = false;
//     }
//
//     //The connection status changed send out an update to all listeners
//     if (previousConnection != hasConnection) {
//       connectionChangeController.add(hasConnection);
//     }
//
//     return hasConnection;
//   }
//
//   //Hook into connectivity_plus's Stream to listen for changes
//   //And check the connection status out of the gate
//   Future<void> initialize() async {
//     _connectivity.onConnectivityChanged.listen(_connectionChange);
//     await checkConnection();
//   }
//
//   //A clean up method to close our StreamController
//   //Because this is meant to exist through the entire application life cycle this isn't really an issue
//   void dispose() {
//     connectionChangeController.close();
//   }
// }
//
// updateConnectivity(
//     dynamic hasConnection,
//     ConnectionStatusListener connectionStatus,
//     ) {
//   if (!hasConnection) {
//     connectionStatus.hasShownNoInternet = true;
//     Get.toNamed(AppRouter.noInternetPageRoute);
//   } else {
//     if (connectionStatus.hasShownNoInternet) {
//       connectionStatus.hasShownNoInternet = false;
//       Get.back();
//     }
//   }
// }
//
// initNoInternetListener() async {
//   var connectionStatus = ConnectionStatusListener.getInstance();
//   await connectionStatus.initialize();
//   if (!connectionStatus.hasConnection) {
//     updateConnectivity(false, connectionStatus);
//   }
//   connectionStatus.connectionChange.listen((event) {
//     debugPrint("initNoInternetListener $event");
//     updateConnectivity(event, connectionStatus);
//   });
// }