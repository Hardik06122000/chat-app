import 'package:chat_app/app/core/constants/app_color.dart';
import 'package:chat_app/app/core/constants/app_variable.dart';
import 'package:chat_app/app/modules/user/provider/user_provider.dart';
import 'package:chat_app/app/modules/user/views/chat_details_screen.dart';
import 'package:chat_app/app/widgets/common_button.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class UserScreen extends StatefulWidget {
  const UserScreen({super.key});

  @override
  State<UserScreen> createState() => _UserScreenState();
}

class _UserScreenState extends State<UserScreen> {
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<UserProvider>(
        context,
        listen: false,
      ).fetchUser(context: context);
    });
    context.read<UserProvider>().setLoadingAfterBuild(true);
    super.initState();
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
          final removeMeUsers = provider.getAllUserList
              .where((user) => user.id != userId)
              .toList();
          if (provider.isLoading) {
            return CommonLoader();
          }
          if (removeMeUsers.isEmpty) {
            return Center(child: Text("No Users found."));
          }
          return ListView.builder(
            itemCount: removeMeUsers.length,
            padding: EdgeInsets.only(top: 10),
            itemBuilder: (context, index) {
              final user = removeMeUsers[index];

              return ListTile(
                leading: CircleAvatar(
                  child: ClipRRect(
                    borderRadius: BorderRadiusGeometry.circular(20),
                    child: Text(user.userName?[0] ?? ""),
                  ),
                ),
                title: Text(user.userName ?? ""),
                onTap: () {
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
          );
        },
      ),
    );
  }
}
