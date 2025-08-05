import 'package:chat_app/app/core/constants/app_color.dart';
import 'package:chat_app/app/modules/admin/provider/admin_provider.dart';
import 'package:chat_app/app/modules/super_admin/provider/super_admin_provider.dart';
import 'package:chat_app/app/modules/super_admin/views/client_screen.dart';
import 'package:chat_app/app/modules/super_admin/views/create_admin_screen.dart';
import 'package:chat_app/app/modules/user/views/profile/user_profile_screen.dart';
import 'package:chat_app/app/widgets/common_button.dart';
import 'package:chat_app/app/widgets/common_snackbar.dart';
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
          return RefreshIndicator(
            onRefresh: () {
              return provider.fetchAdmin(context: context);
            },
            child: ListView.builder(
              padding: EdgeInsets.all(8),
              itemCount: provider.getAdminList.length,
              itemBuilder: (context, index) {
                final admin = provider.getAdminList[index];
                return Card(
                  color: AppColor.white,
                  child: ListTile(
                    title: Text(admin.adminUserName ?? ""),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(admin.adminName ?? ""),
                        Text("Total Users : ${admin.users!.length}"),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Edit Button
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
                                    userName: admin.adminUserName,
                                    firstName: admin.adminName,
                                    lastName: admin.adminName,
                                    adminId: admin.adminId,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        SizedBox(width: 10),
                        // Delete Button
                        Opacity(
                          opacity: admin.users!.length > 0 ? 0.5 : 1,
                          child: IgnorePointer(
                            ignoring: admin.users!.length > 0 ? true : false,
                            child: CircleAvatar(
                              backgroundColor: AppColor.red,
                              child: IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: AppColor.white,
                                ),
                                onPressed: () {
                                  if (admin.users!.length > 0) {
                                    showSnackBar(
                                      context: context,
                                      message:
                                          "Please delete all users after admin delete access",
                                    );
                                  } else {
                                    showDialog(
                                      context: context,
                                      builder: (context) {
                                        return AlertDialog(
                                          title: Text(
                                            "Delete ${admin.adminUserName}",
                                          ),
                                          content: Text(
                                            "Are you sure delete this admin?",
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
                                                backgroundColor:
                                                    WidgetStatePropertyAll(
                                                      AppColor.primaryColor,
                                                    ),
                                              ),
                                              onPressed: () {
                                                provider
                                                    .removeAdmin(
                                                      context: context,
                                                      userId: admin.adminId,
                                                    )
                                                    .then((value) {
                                                      Navigator.pop(context);
                                                      Provider.of<
                                                            SuperAdminProvider
                                                          >(
                                                            context,
                                                            listen: false,
                                                          )
                                                          .fetchAdmin(
                                                            context: context,
                                                          );
                                                    });
                                              },
                                              child: Text(
                                                "Yes",
                                                style: TextStyle(
                                                  color: AppColor.white,
                                                ),
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                    );
                                  }

                                  FocusManager.instance.primaryFocus?.unfocus();
                                },
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ClientScreen(
                            users: admin.users,
                            adminName: admin.adminUserName ?? "",
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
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
