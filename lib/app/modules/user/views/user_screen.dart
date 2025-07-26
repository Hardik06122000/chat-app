import 'package:chat_app/app/core/constants/app_color.dart';
import 'package:chat_app/app/core/constants/app_variable.dart';
import 'package:chat_app/app/core/services/firebase_services.dart';
import 'package:chat_app/app/modules/user/provider/user_provider.dart';
import 'package:chat_app/app/modules/user/views/chat_details_screen.dart';
import 'package:chat_app/app/widgets/common_button.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class UserScreen extends StatefulWidget {
  const UserScreen({super.key});

  @override
  State<UserScreen> createState() => _UserScreenState();
}

class _UserScreenState extends State<UserScreen> {
  TextEditingController searchController = TextEditingController();
  String searchQuery = "";
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<UserProvider>(
        context,
        listen: false,
      ).fetchUser(context: context);

      // 1. Foreground message
      FirebaseMessaging.onMessage.listen((message) {
        showCallNotification(message);
      });

      // 2. App in background & user taps notification
      FirebaseMessaging.onMessageOpenedApp.listen((message) {
        showCallNotification(message);
      });

      // 3. App was terminated and opened via notification
      checkInitialMessage();
    });
    context.read<UserProvider>().setLoadingAfterBuild(true);
    super.initState();
  }

  Future<void> checkInitialMessage() async {
    RemoteMessage? initialMessage = await FirebaseMessaging.instance
        .getInitialMessage();
    if (initialMessage?.notification != null) {
      showCallNotification(initialMessage!);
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
          child: Text(
            "Select Contact",
            style: TextStyle(color: AppColor.white),
          ),
        ),
      ),
      body: Consumer<UserProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return CommonLoader();
          }

          final removeMeUsers = provider.getAllUserList
              .where((user) => user.id != userId)
              .toList();

          final filteredUsers = removeMeUsers.where((user) {
            final name = user.userName?.toLowerCase() ?? "";
            return name.contains(searchQuery.toLowerCase());
          }).toList();

          if (filteredUsers.isEmpty) {
            return Column(
              children: [
                _buildSearchBar(),
                Expanded(child: Center(child: Text("No Users found."))),
              ],
            );
          }

          return Column(
            children: [
              _buildSearchBar(),
              Expanded(
                child: ListView.builder(
                  itemCount: filteredUsers.length,
                  padding: EdgeInsets.only(top: 10),
                  itemBuilder: (context, index) {
                    final user = filteredUsers[index];

                    return ListTile(
                      leading: CircleAvatar(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Text(user.userName?[0] ?? ""),
                        ),
                      ),
                      title: Text(user.userName ?? ""),
                      onTap: () {
                        FocusManager.instance.primaryFocus?.unfocus();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ChatDetailsScreen(
                              toUserId: user.id!,
                              image: "",
                              name: user.name ?? "",
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(15, 15, 15, 0),
      child: TextField(
        controller: searchController,
        onChanged: (value) {
          if (mounted)
            setState(() {
              searchQuery = value;
            });
        },
        decoration: InputDecoration(
          hintText: "Search name",
          prefixIcon: Icon(Icons.search),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }
}
