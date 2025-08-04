// import 'dart:io';

// import 'package:device_info_plus/device_info_plus.dart';

// Future<Map<String, dynamic>> getDeviceDetails() async {
//   final deviceInfoPlugin = DeviceInfoPlugin();

//   if (Platform.isAndroid) {
//     AndroidDeviceInfo androidInfo = await deviceInfoPlugin.androidInfo;
//     return {
//       'device': 'Android',
//       'model': androidInfo.model,
//       'brand': androidInfo.brand,
//       'androidVersion': androidInfo.version.release,
//       'sdkInt': androidInfo.version.sdkInt.toString(),
//       'deviceId': androidInfo.id,
//     };
//   } else if (Platform.isIOS) {
//     IosDeviceInfo iosInfo = await deviceInfoPlugin.iosInfo;
//     return {
//       'device': 'iOS',
//       'model': iosInfo.utsname.machine,
//       'name': iosInfo.name,
//       'systemVersion': iosInfo.systemVersion,
//       'identifierForVendor': iosInfo.identifierForVendor,
//     };
//   }

//   return {'device': 'Unknown'};
// }
