import 'dart:ui';

import 'package:complain_management/widgets/custom_errorMsg_overlay_container.dart';
import 'package:complain_management/constants/constant.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

class UiUtils {
  UiUtils._();

  static Future<void> showCustomSnackBar({required BuildContext context, required String errorMessage, Color? backgroundColor, Duration delayDuration = errorMessageDisplayDuration}) async {
    final overlayState = Overlay.of(context);
    final overlayEntry = OverlayEntry(
      builder: (context) => ErrorMessageOverlayContainer(
        backgroundColor: backgroundColor ?? Theme.of(context).colorScheme.primary,
        errorMessage: errorMessage,
        //context.tr(errorMessage)
      ),
    );

    overlayState.insert(overlayEntry);
    await Future.delayed(delayDuration, overlayEntry.remove);
  }

  static Future<String> getFcmToken() async {
    try {
      await FirebaseMessaging.instance.requestPermission();

      // if (Platform.isIOS) {
      //   var apnsToken = await FirebaseMessaging.instance.getAPNSToken();

      //   var retry = 0;
      //   while (apnsToken == null && retry < 3) {
      //     await Future.delayed(const Duration(seconds: 1));
      //     apnsToken = await FirebaseMessaging.instance.getAPNSToken();
      //     retry++;
      //   }
      // }

      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) return token;
    } catch (e) {
      print('FCM Token error: $e');
    }

    return 'no_token_available';
  }

  static Future<bool> forceUpdate(String updatedVersion) async {
    if (updatedVersion.isEmpty) {
      return false;
    }

    final packageInfo = await PackageInfo.fromPlatform();
    final currentVersion = '${packageInfo.version}+${packageInfo.buildNumber}';
    print('updatedVersion : $updatedVersion  ,currentVersion : $currentVersion packageInfo: $packageInfo');
    final updateBasedOnVersion = _shouldUpdateBasedOnVersion(
      currentVersion.split('+').first,
      updatedVersion.split('+').first,
    );

    if (updatedVersion.split('+').length == 1 || currentVersion.split('+').length == 1) {
      return updateBasedOnVersion;
    }
    final updateBasedOnBuildNumber = _shouldUpdateBasedOnBuildNumber(
      currentVersion.split('+').last,
      updatedVersion.split('+').last,
    );

    return updateBasedOnVersion || updateBasedOnBuildNumber;
  }

  static bool _shouldUpdateBasedOnVersion(
    String currentVersion,
    String updatedVersion,
  ) {
    final currentVersionList = currentVersion.split('.').map(int.parse).toList();
    final updatedVersionList = updatedVersion.split('.').map(int.parse).toList();
    print('from version: $currentVersionList $updatedVersionList');
    if (updatedVersionList[0] > currentVersionList[0]) {
      return true;
    }
    if (updatedVersionList[1] > currentVersionList[1]) {
      return true;
    }
    if (updatedVersionList[2] > currentVersionList[2]) {
      return true;
    }

    return false;
  }

  static bool _shouldUpdateBasedOnBuildNumber(
    String currentBuildNumber,
    String updatedBuildNumber,
  ) {
    return int.parse(updatedBuildNumber) > int.parse(currentBuildNumber);
  }
}
