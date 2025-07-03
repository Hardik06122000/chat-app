import 'package:chat_app/app/core/constants/app_color.dart';
import 'package:chat_app/app/modules/admin/provider/admin_provider.dart';
import 'package:chat_app/app/modules/super_admin/provider/super_admin_provider.dart';
import 'package:chat_app/app/modules/super_admin/views/client_screen.dart';
import 'package:chat_app/app/modules/super_admin/views/create_admin_screen.dart';
import 'package:chat_app/app/modules/user/views/user_profile_screen.dart';
import 'package:chat_app/app/widgets/common_button.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SuperAdminHomeScreen extends StatefulWidget {
  const SuperAdminHomeScreen({super.key});

  @override
  State<SuperAdminHomeScreen> createState() => _SuperAdminHomeScreenState();
}

class _SuperAdminHomeScreenState extends State<SuperAdminHomeScreen> {
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<SuperAdminProvider>(
        context,
        listen: false,
      ).fetchAdmin(context: context);
    });
    context.read<AdminProvider>().setLoadingAfterBuild(true);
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
          child: Text(
            "Super Admin Dashboard",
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
      body: Consumer<SuperAdminProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return CommonLoader();
          }
          if (provider.getAdminList.isEmpty) {
            return Center(child: Text("No admin found."));
          }
          return ListView.builder(
            padding: EdgeInsets.all(8),
            itemCount: provider.getAdminList.length,
            itemBuilder: (context, index) {
              final admin = provider.getAdminList[index];
              return Card(
                color: AppColor.white,
                child: ListTile(
                  title: Text(admin.userName ?? ""),
                  subtitle: Text(admin.name ?? ""),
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
                                builder: (context) => CreateAdminScreen(
                                  isEdit: true,
                                  userName: admin.userName,
                                  firstName: admin.name,
                                  lastName: admin.lastName,
                                  adminId: admin.id,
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
                            provider.removeAdmin(
                              context: context,
                              userId: admin.id,
                            );
                            FocusManager.instance.primaryFocus?.unfocus();
                          },
                        ),
                      ),
                    ],
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ClientScreen(
                          userID: admin.id!,
                          adminName: admin.userName ?? "",
                        ),
                      ),
                    ).then((value) {
                      Provider.of<SuperAdminProvider>(
                        context,
                        listen: false,
                      ).fetchAdmin(context: context);
                    });
                  },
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
              builder: (context) => CreateAdminScreen(isEdit: false),
            ),
          ).then((value) {
            Provider.of<SuperAdminProvider>(
              context,
              listen: false,
            ).fetchAdmin(context: context);
          });
        },
        child: Icon(Icons.group_add_sharp, color: AppColor.white),
      ),
    );
  }
}
