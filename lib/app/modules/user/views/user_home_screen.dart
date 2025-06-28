import 'package:chat_app/app/core/constants/app_color.dart';
import 'package:chat_app/app/modules/user/provider/user_provider.dart';
import 'package:chat_app/app/modules/user/views/user_profile_screen.dart';
import 'package:chat_app/app/widgets/common_button.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class UserHomeScreen extends StatefulWidget {
  const UserHomeScreen({super.key});

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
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
        automaticallyImplyLeading: false,
        title: Padding(
          padding: EdgeInsets.only(left: 12),
          child: Text("E-Chat", style: TextStyle(color: AppColor.white)),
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
          SizedBox(width: 10),
        ],
      ),
      body: Consumer<UserProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return CommonLoader();
          }
          if (provider.getAllUserList.isEmpty) {
            return Center(child: Text("No Users found."));
          }
          return ListView.builder(
            itemCount: provider.getAllUserList.length,
            itemBuilder: (context, index) {
              final user = provider.getAllUserList[index];
              return ListTile(
                leading: CircleAvatar(
                  child: ClipRRect(
                    borderRadius: BorderRadiusGeometry.circular(20),
                    child: Text(user.userName?[0] ?? ""),
                  ),
                ),
                title: Text(user.userName ?? ""),
                subtitle: Text(user.name ?? ""),
                trailing: Column(
                  children: [
                    Text("10:25"),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColor.primaryColor,
                        shape: BoxShape.circle,
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(8),
                        child: Text(
                          "5",
                          style: TextStyle(color: AppColor.white),
                        ),
                      ),
                    ),
                  ],
                ),
                onTap: () {
                  // Navigator.push(
                  //   context,
                  //   MaterialPageRoute(
                  //     builder: (context) => ChatDetailsScreen(
                  //       image: imageList[index],
                  //       name: titleList[index],
                  //     ),
                  //   ),
                  // );
                },
              );
            },
          );
        },
      ),
    );
  }
}
