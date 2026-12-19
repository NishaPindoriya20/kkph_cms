import 'dart:convert';
import 'dart:developer' as dev;

import 'package:app_settings/app_settings.dart';
import 'package:complain_management/app/app.dart';

import 'package:complain_management/cubit/get_message_cubit.dart';
import 'package:complain_management/model/complaint_model.dart';
import 'package:complain_management/model/message_model.dart';
import 'package:complain_management/screens/bottom_navbar_screen.dart';
import 'package:complain_management/screens/dept_complaints_details_screen.dart';
import 'package:complain_management/screens/dept_complaints_screen.dart';
import 'package:complain_management/screens/discussion_communication_screen.dart';
import 'package:complain_management/screens/home_page.dart';
import 'package:complain_management/screens/task_screen.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  static final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  static Map<String, dynamic>? _pendingNotificationData;

  static bool comeFromNotification = false;
  static Future<AuthorizationStatus> getNotificationPermission() async {
    final settings = await _messaging.getNotificationSettings();

    dev.log(
      'Current notification permission: ${settings.authorizationStatus}',
    );

    return settings.authorizationStatus;
  }

  static Future<AuthorizationStatus> requestNotificationPermission() async {
    final settings = await _messaging.requestPermission();

    dev.log(
      'Notification permission after request: '
      '${settings.authorizationStatus}',
    );

    return settings.authorizationStatus;
  }

  static bool isNotificationPermissionGranted(
    AuthorizationStatus status,
  ) {
    return status == AuthorizationStatus.authorized || status == AuthorizationStatus.provisional;
  }

  static Future<void> openNotificationSettings() async {
    await AppSettings.openAppSettings(
      type: AppSettingsType.notification,
    );
  }

  static Future<void> init() async {
    final status = await requestNotificationPermission();

    if (isNotificationPermissionGranted(status)) {
      dev.log('Notification permission allowed');
    } else {
      dev.log('Notification permission denied');
    }

    await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
      badge: true,
    );

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

    const darwinSettings = DarwinInitializationSettings();

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
    );

    await _localNotifications.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (details) {
        dev.log('Notification tapped: ${details.payload}');

        if (details.payload != null && details.payload!.isNotEmpty) {
          try {
            final data = jsonDecode(details.payload!) as Map<String, dynamic>;

            _handleMessageTap(data);
          } catch (e) {
            dev.log('Error decoding payload: $e');
            _handleMessageTap({});
          }
        }
      },
    );

    await _createNotificationChannel();

    // ----------------------------------------------------------
    // APP TERMINATED / KILLED
    // ----------------------------------------------------------
    final initialMessage = await _messaging.getInitialMessage();

    if (initialMessage != null) {
      dev.log(
        'Initial notification received: ${initialMessage.data}',
      );

      // Don't navigate immediately.
      // Navigator may not be ready yet.
      _pendingNotificationData = Map<String, dynamic>.from(
        initialMessage.data,
      );
    }

    // ----------------------------------------------------------
    // FOREGROUND
    // ----------------------------------------------------------
    FirebaseMessaging.onMessage.listen((message) async {
      final complaintId = int.tryParse(
        message.data['complaint_id']?.toString() ?? '',
      );

      final isChatMessage = message.data['type'] == 'chat' || message.data.containsKey('message');

      if (isChatMessage && complaintId != null) {
        final incomingMsg = MessageModel(
          id:
              int.tryParse(
                message.data['id']?.toString() ?? '',
              ) ??
              DateTime.now().millisecondsSinceEpoch,
          message: message.data['message']?.toString() ?? message.notification?.body ?? '',
          userName: message.data['user_name']?.toString() ?? 'Sender',
          isMine: false,
          createdAt: message.data['created_at']?.toString() ?? 'Just now',
        );

        final isCurrentChat = DiscussionCommunicationScreen.activeComplaintId == complaintId;

        if (isCurrentChat) {
          final context = navigatorKey.currentContext;

          if (context != null) {
            try {
              context.read<GetMessageCubit>().addMessageLocally(
                message: incomingMsg,
              );
            } catch (e) {
              dev.log(
                'Error adding message locally: $e',
              );
            }
          }

          return;
        }
      }
      if (complaintId != null && (message.data['type'] == 'complaint_closed' || message.data['type'] == 'complaint_reopened')) {
        deptComplaintsGlobalKey.currentState?.changeComplaintsStatusLocally(
          complaintId: complaintId,
          newStatus: message.data['type'] == 'complaint_closed' ? StatusType.closed : StatusType.open,
        );
        final isCurrentScreen = deptComplaintDetailsGlobalKey.currentState?.isComplaintActive(complaintId) ?? false;
        if (isCurrentScreen) {
          deptComplaintDetailsGlobalKey.currentState?.changeComplaintStatus(message.data['type'] == 'complaint_closed' ? StatusType.closed : StatusType.open);
        }
      }

      if (message.notification != null) {
        await _showNotification(message);
      }
    });

    // ----------------------------------------------------------
    // APP IN BACKGROUND
    // ----------------------------------------------------------
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      dev.log(
        'Opened app from notification: ${message.data}',
      );

      _handleMessageTap(
        Map<String, dynamic>.from(message.data),
      );
    });
  }

  // ------------------------------------------------------------
  // CALL THIS AFTER MaterialApp / NAVIGATOR IS READY
  // ------------------------------------------------------------
  static void handlePendingNotification() {
    if (_pendingNotificationData == null) {
      return;
    }

    final data = _pendingNotificationData!;

    _pendingNotificationData = null;

    dev.log(
      'Handling pending notification: $data',
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(
        const Duration(milliseconds: 300),
        () {
          _handleMessageTap(data);
        },
      );
    });
  }

  static Future<void> _showNotification(
    RemoteMessage message,
  ) async {
    const androidDetails = AndroidNotificationDetails(
      'channel_id',
      'General Notifications',
      importance: Importance.max,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
    );

    final payloadData = jsonEncode(message.data);

    await _localNotifications.show(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: message.notification?.title ?? message.data['title']?.toString() ?? '',
      body: message.notification?.body ?? message.data['body']?.toString() ?? '',
      notificationDetails: notificationDetails,
      payload: payloadData,
    );
  }

  static Future<void> _createNotificationChannel() async {
    const channel = AndroidNotificationChannel(
      'channel_id',
      'General Notifications',
      description: 'This channel is used for important notifications.',
      importance: Importance.max,
    );

    await _localNotifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.createNotificationChannel(channel);
  }

  static void _handleMessageTap(Map<String, dynamic> rawData) {
    var data = rawData;

    if (rawData.containsKey('payload') && rawData['payload'] is String) {
      try {
        data = jsonDecode(rawData['payload'] as String) as Map<String, dynamic>;
      } catch (e) {
        dev.log('Failed to decode nested payload: $e');
        return;
      }
    }

    final type = data['type']?.toString().toLowerCase().trim() ?? '';

    final complaintId = int.tryParse(
      data['complaint_id']?.toString() ?? '',
    );

    dev.log('Type: $type');

    if (complaintId != null && (type == 'complaint_closed' || type == 'complaint_reopened')) {
      final newStatus = type == 'complaint_closed' ? StatusType.closed : StatusType.open;

      //  Always update complaints list
      deptComplaintsGlobalKey.currentState?.changeComplaintsStatusLocally(
        complaintId: complaintId,
        newStatus: newStatus,
      );

      // = Check if this complaint's details screen is already open
      final isCurrentScreen = deptComplaintDetailsGlobalKey.currentState?.isComplaintActive(complaintId) ?? false;

      if (isCurrentScreen) {
        dev.log(
          'Already viewing complaint $complaintId. '
          'Not navigating.',
        );

        // Update details screen too
        deptComplaintDetailsGlobalKey.currentState?.changeComplaintStatus(
          newStatus,
        );

        return;
      }
      final navigator = navigatorKey.currentState;
      if (navigator == null) {
        dev.log('Navigator not ready. Saving notification.');

        _pendingNotificationData = Map<String, dynamic>.from(data);

        return;
      }

      dev.log('Opening complaint details: $complaintId');

      navigator.push(
        DeptComplaintsDetailsScreen.route(
          RouteSettings(
            arguments: {
              'complaintId': complaintId,
            },
          ),
        )!,
      );

      return;
    }

    if (type == 'chat' && complaintId != null) {
      final navigator = navigatorKey.currentState;

      if (navigator == null) {
        dev.log('Navigator not ready. Saving notification.');

        _pendingNotificationData = Map<String, dynamic>.from(data);

        return;
      }

      if (DiscussionCommunicationScreen.activeComplaintId == complaintId) {
        dev.log('Already viewing chat $complaintId');
        return;
      }

      navigator.push(
        DiscussionCommunicationScreen.route(
          RouteSettings(
            arguments: {
              'complaintId': complaintId,
            },
          ),
        )!,
      );

      return;
    }

    // Assigned task notification
    if (dashboardKey.currentState != null) {
      dashboardKey.currentState?.changeTab(1);

      // taskGlobalKey.currentState?.openFilter(
      //   ComplaintFilter.pending,
      // );
      taskGlobalKey.currentState?.openStatusFilter(
        StatusType.assigned,
      );
      homeGlobalKey.currentState?.increasePendingCount();
    } else {
      comeFromNotification = true;
    }
  }
}
// import 'dart:convert';
// import 'dart:developer' as dev;
// import 'package:complain_management/app/app.dart';
// import 'package:complain_management/cubit/get_message_cubit.dart';
// import 'package:complain_management/model/message_model.dart';
// import 'package:complain_management/screens/bottom_navbar_screen.dart';
// import 'package:complain_management/screens/discussion_communication_screen.dart';
// import 'package:complain_management/screens/home_page.dart';
// import 'package:complain_management/screens/task_screen.dart';

// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';

// import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// // ignore: avoid_classes_with_only_static_members
// class NotificationService {
//   static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

//   static final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

//   static Future<void> init() async {
//     // Permission
//     final settings = await _messaging.requestPermission();

//     if (settings.authorizationStatus == AuthorizationStatus.authorized || settings.authorizationStatus == AuthorizationStatus.provisional) {
//       print('Permission allowed  ');
//     } else {
//       print(' Permission denied');
//     }
//     await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
//       badge: true,
//     );

//     //  Android Settings
//     const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

//     // iOS / Darwin Settings
//     const darwinSettings = DarwinInitializationSettings();

//     const initSettings = InitializationSettings(android: androidSettings, iOS: darwinSettings);

//     await _localNotifications.initialize(
//       settings: initSettings,
//       onDidReceiveNotificationResponse: (details) {
//         dev.log('Notification tapped: ${details.payload}');
//         if (details.payload != null && details.payload!.isNotEmpty) {
//           try {
//             final data = jsonDecode(details.payload!) as Map<String, dynamic>;
//             _handleMessageTap(data);
//           } catch (e) {
//             dev.log('Error decoding payload: $e');
//             _handleMessageTap({});
//           }
//         }
//       },
//     );
//     await _createNotificationChannel();
//     // ----------------------------------------------------------
//     // APP TERMINATED / KILLED
//     // ----------------------------------------------------------
//     final initialMessage = await FirebaseMessaging.instance.getInitialMessage();

//     if (initialMessage != null) {
//       _handleMessageTap(initialMessage.data);
//     }
//     // ----------------------------------------------------------
//     // FOREGROUND
//     // ----------------------------------------------------------
//     FirebaseMessaging.onMessage.listen((message) async {
//       final complaintId = int.tryParse(
//         message.data['complaint_id']?.toString() ?? '',
//       );

//       final isChatMessage = message.data['type'] == 'chat' || message.data.containsKey('message');

//       if (isChatMessage && complaintId != null) {
//         final incomingMsg = MessageModel(
//           id:
//               int.tryParse(
//                 message.data['id']?.toString() ?? '',
//               ) ??
//               DateTime.now().millisecondsSinceEpoch,
//           message: message.data['message']?.toString() ?? message.notification?.body ?? '',
//           userName: message.data['user_name']?.toString() ?? 'Sender',
//           isMine: false,
//           createdAt: message.data['created_at']?.toString() ?? 'Just now',
//         );

//         // Check if user is currently inside this complaint's chat.
//         final isCurrentChat = DiscussionCommunicationScreen.activeComplaintId == complaintId;

//         if (isCurrentChat) {
//           // Add message directly to the currently open chat.
//           final context = navigatorKey.currentContext;

//           if (context != null) {
//             try {
//               context.read<GetMessageCubit>().addMessageLocally(
//                 message: incomingMsg,
//               );
//             } catch (e) {
//               dev.log('Error adding message locally: $e');
//             }
//           }

//           // Don't show local notification.
//           return;
//         }
//       }

//       // Different complaint → show local notification.
//       if (message.notification != null) {
//         await _showNotification(message);
//       }
//     });

//     // ----------------------------------------------------------
//     // APP IN BACKGROUND
//     // ----------------------------------------------------------
//     FirebaseMessaging.onMessageOpenedApp.listen((message) {
//       print('Opened app from notification');
//       _handleMessageTap(message.data);
//     });
//   }

//   static Future<void> _showNotification(RemoteMessage message) async {
//     const androidDetails = AndroidNotificationDetails(
//       'channel_id',
//       'General Notifications',
//       importance: Importance.max,
//       priority: Priority.high,
//       icon: '@mipmap/ic_launcher',
//     );
//     const darwinDetails = DarwinNotificationDetails(
//       presentAlert: true,
//       presentBadge: true,
//       presentSound: true,
//     );

//     const notificationDetails = NotificationDetails(android: androidDetails, iOS: darwinDetails);
//     final payloadData = jsonEncode(message.data);

//     await _localNotifications.show(
//       id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
//       title: message.notification?.title ?? message.data['title'].toString(),
//       body: message.notification?.body ?? message.data['body'].toString(),
//       notificationDetails: notificationDetails,
//       payload: payloadData,
//     );
//   }

//   static Future<void> _createNotificationChannel() async {
//     const channel = AndroidNotificationChannel(
//       'channel_id',
//       'General Notifications',
//       description: 'This channel is used for important notifications.',
//       importance: Importance.max,
//     );

//     await _localNotifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.createNotificationChannel(channel);
//   }

//   static bool comeFromNotification = false;
//   static void _handleMessageTap(Map<String, dynamic> rawData) {
//     dev.log('Handling message tap with data: $rawData');

//     var data = rawData;

//     if (rawData.containsKey('payload') && rawData['payload'] is String) {
//       try {
//         data = jsonDecode(rawData['payload'] as String) as Map<String, dynamic>;
//       } catch (e) {
//         dev.log('Failed to parse payload string: $e');
//       }
//     }

//     final type = data['type']?.toString().toLowerCase() ?? '';
//     final complaintId = int.tryParse(data['complaint_id']?.toString() ?? '0') ?? 0;

//     // Check if it's a chat notification
//     if (type == 'chat' || complaintId != 0) {
//       if (complaintId != 0 && navigatorKey.currentState != null) {
//         // Prevent pushing the screen if we are already viewing the chat for this complaint
//         if (DiscussionCommunicationScreen.activeComplaintId == complaintId) {
//           dev.log('Already on the chat screen for complaint $complaintId, skipping push.');
//           return;
//         }
//         navigatorKey.currentState?.push(
//           DiscussionCommunicationScreen.route(
//             RouteSettings(
//               arguments: {'complaintId': complaintId},
//             ),
//           )!,
//         );
//       }
//       return;
//     }

//     if (dashboardKey.currentState != null) {
//       dashboardKey.currentState?.changeTab(1);
//       taskGlobalKey.currentState?.openFilter(ComplaintFilter.pending);

//       if (homeGlobalKey.currentState != null) {
//         homeGlobalKey.currentState?.increasePendingCount();
//       }
//     } else {
//       comeFromNotification = true;
//     }
//   }
// }
