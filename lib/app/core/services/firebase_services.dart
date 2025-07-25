import 'dart:developer';

import 'package:chat_app/app/modules/admin/provider/admin_provider.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:provider/provider.dart';

Future<void> showNotificationDialog(
  BuildContext context,
  RemoteMessage message,
) async {
  if (message.notification == null) return;

  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: Text(message.notification?.title ?? ""),
      content: Text(message.notification?.body ?? ""),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("No"),
        ),
        TextButton(
          onPressed: () {
            log("Userid:- ${message.data["UserId"]}");
            Provider.of<AdminProvider>(
              context,
              listen: false,
            ).removeUser(context: context, userID: message.data["UserId"]);
            Navigator.pop(context);
          },
          child: const Text("Yes"),
        ),
      ],
    ),
  );
}

Future<void> showCallNotification(RemoteMessage message) async {
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  final AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
    'call_channel',
    'Calls',
    channelDescription: 'Incoming call notifications',
    importance: Importance.max,
    priority: Priority.high,
    fullScreenIntent: true,
    category: AndroidNotificationCategory.call,
    actions: <AndroidNotificationAction>[
      AndroidNotificationAction('ACCEPT', 'Accept', showsUserInterface: true),
      AndroidNotificationAction('DECLINE', 'Decline', cancelNotification: true),
    ],
  );

  NotificationDetails platformDetails = NotificationDetails(
    android: androidDetails,
  );

  await flutterLocalNotificationsPlugin.show(
    12345,
    'Incoming Call',
    '${message.data['callerName']} is calling you',
    platformDetails,
    payload: message.data['callId'],
  );
}
