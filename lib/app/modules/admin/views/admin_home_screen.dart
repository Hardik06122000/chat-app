import 'package:chat_app/app/core/constants/app_color.dart';
import 'package:chat_app/app/core/constants/app_variable.dart';
import 'package:chat_app/app/core/services/firebase_services.dart';
import 'package:chat_app/app/modules/admin/provider/admin_provider.dart';
import 'package:chat_app/app/modules/admin/views/admin_user_screen.dart';
import 'package:chat_app/app/modules/admin/views/create_user_screen.dart';
import 'package:chat_app/app/modules/user/views/profile/user_profile_screen.dart';
import 'package:chat_app/app/widgets/common_button.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AgentHomeScreen extends StatefulWidget {
  const AgentHomeScreen({super.key});

  @override
  State<AgentHomeScreen> createState() => _AgentHomeScreenState();
}

class _AgentHomeScreenState extends State<AgentHomeScreen> {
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
        automaticallyImplyLeading: false,
        title: Padding(
          padding: EdgeInsets.only(left: 12),
          child: Text(
            "Admin Dashboard",
            style: TextStyle(color: AppColor.white),
          ),
        ),
        actions: [
          CircleAvatar(
            backgroundColor: AppColor.white,
            child: IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => UserProfileScreen()),
                );
              },
              icon: Icon(Icons.person),
            ),
          ),
          SizedBox(width: 15),
        ],
      ),
      body: Consumer<AdminProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return CommonLoader();
          }
          if (provider.getUserList.isEmpty) {
            return Center(child: Text("No user found."));
          }
          return ListView.builder(
            padding: EdgeInsets.all(8),
            itemCount: provider.getUserList.length,
            itemBuilder: (context, index) {
              final user = provider.getUserList[index];
              return Card(
                color: AppColor.white,
                child: ListTile(
                  title: Text(user.userName ?? ""),
                  // subtitle: Text(user.name ?? ""),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AdminUserScreen(
                          chattedWith: user.chattedWith,
                          fromUserId: user.userId,
                        ),
                      ),
                    );
                  },
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        backgroundColor: AppColor.primaryColor,
                        child: IconButton(
                          icon: const Icon(Icons.edit, color: AppColor.white),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => CreateUserScreen(
                                  isEdit: true,
                                  userName: user.userName,
                                  firstName: user.userFullName,
                                  lastName: user.userFullName,
                                  userID: user.userId,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      SizedBox(width: 10),
                      CircleAvatar(
                        backgroundColor: AppColor.red,
                        child: IconButton(
                          icon: const Icon(Icons.delete, color: AppColor.white),
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (context) {
                                return AlertDialog(
                                  title: Text("Delete ${user.userName}"),
                                  content: Text(
                                    "Are you sure delete this user?",
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () {
                                        Navigator.pop(context);
                                      },
                                      child: Text("No"),
                                    ),
                                    OutlinedButton(
                                      style: ButtonStyle(
                                        backgroundColor: WidgetStatePropertyAll(
                                          AppColor.primaryColor,
                                        ),
                                      ),
                                      onPressed: () {
                                        provider
                                            .removeUser(
                                              context: context,
                                              userID: user.userId,
                                            )
                                            .then((value) {
                                              provider.fetchUser(
                                                context: context,
                                                userID: userId!,
                                              );
                                            });
                                        Navigator.pop(context);
                                      },
                                      child: Text(
                                        "Yes",
                                        style: TextStyle(color: AppColor.white),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            );
                            FocusManager.instance.primaryFocus?.unfocus();
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColor.primaryColor,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CreateUserScreen(isEdit: false),
            ),
          ).then((value) {
            Provider.of<AdminProvider>(
              context,
              listen: false,
            ).fetchUser(context: context, userID: userId!);
          });
        },
        child: Icon(Icons.group_add_sharp, color: AppColor.white),
      ),
    );
  }
}
