import 'package:chat_app/app/core/constants/app_color.dart';
import 'package:chat_app/app/core/constants/app_variable.dart';
import 'package:chat_app/app/core/services/firebase_services.dart';
import 'package:chat_app/app/modules/admin/provider/admin_provider.dart';
import 'package:chat_app/app/modules/admin/views/admin_user_chat_details_screen.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AdminUserScreen extends StatefulWidget {
  final dynamic fromUserId;
  final dynamic chattedWith;
  const AdminUserScreen({super.key, this.chattedWith, this.fromUserId});

  @override
  State<AdminUserScreen> createState() => _AdminUserScreenState();
}

class _AdminUserScreenState extends State<AdminUserScreen> {
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AdminProvider>(
        context,
        listen: false,
      ).fetchUser(context: context, userID: userId!);
    });
    context.read<AdminProvider>().setLoadingAfterBuild(true);

    // 1. Foreground message
    FirebaseMessaging.onMessage.listen((message) {
      showNotificationDialog(context, message).then((value) {
        Provider.of<AdminProvider>(
          context,
          listen: false,
        ).fetchUser(context: context, userID: userId!);
      });
    });

    // 2. App in background & user taps notification
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      showNotificationDialog(context, message).then((value) {
        Provider.of<AdminProvider>(
          context,
          listen: false,
        ).fetchUser(context: context, userID: userId!);
      });
    });

    // 3. App was terminated and opened via notification
    checkInitialMessage();
    super.initState();
  }

  Future<void> checkInitialMessage() async {
    RemoteMessage? initialMessage = await FirebaseMessaging.instance
        .getInitialMessage();
    if (initialMessage?.notification != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showNotificationDialog(context, initialMessage!).then((value) {
          Provider.of<AdminProvider>(
            context,
            listen: false,
          ).fetchUser(context: context, userID: userId!);
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primaryColor,
        iconTheme: IconThemeData(color: AppColor.white),
        title: Padding(
          padding: EdgeInsets.only(left: 12),
          child: Text("Chat User", style: TextStyle(color: AppColor.white)),
        ),
      ),
      body: ListView.builder(
        padding: EdgeInsets.all(8),
        itemCount: widget.chattedWith.length,
        itemBuilder: (context, index) {
          final user = widget.chattedWith[index];
          return Card(
            color: AppColor.white,
            child: ListTile(
              title: Text(user.userName ?? ""),
              // subtitle: Text(user.name ?? ""),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AdminChatDetailsScreen(
                      fromUserId: widget.fromUserId,
                      toUserId: user.userId ?? "",
                      image: "",
                      name: user.userName ?? "",
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
