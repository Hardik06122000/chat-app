import 'dart:developer';

import 'package:chat_app/app/modules/admin/provider/admin_provider.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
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
