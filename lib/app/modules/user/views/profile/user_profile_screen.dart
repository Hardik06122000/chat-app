import 'package:chat_app/app/core/constants/app_color.dart';
import 'package:chat_app/app/core/services/api_services.dart';
import 'package:chat_app/app/core/utils/utilsz.dart';
import 'package:chat_app/app/modules/auth/provider/auth_provider.dart';
import 'package:chat_app/app/widgets/common_button.dart';
import 'package:chat_app/app/widgets/common_textfiled.dart';
import 'package:chat_app/app/data/responsive_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  // Controller

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(color: AppColor.white),
        backgroundColor: AppColor.primaryColor,
        title: Padding(
          padding: EdgeInsets.only(left: 12),
          child: Text("Profile", style: TextStyle(color: AppColor.white)),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Consumer<AuthProvider>(
          builder: (context, provider, child) {
            if (provider.isLoading) {
              return CommonLoader();
            }
            return Column(
              children: [
                CommonTextFiled(
                  controller: provider.userNameController,
                  title: "Username",
                  isMobile: isMobile,
                  icon: Icons.person,
                  ignorePointers: true,
                ),
                SizedBox(height: 15),
                CommonTextFiled(
                  controller: provider.firstNameController,
                  title: "Firstname",
                  isMobile: isMobile,
                  icon: Icons.person,
                  ignorePointers: true,
                ),
                SizedBox(height: 15),
                CommonTextFiled(
                  controller: provider.lastNameController,
                  title: "Lastname",
                  isMobile: isMobile,
                  icon: Icons.person,
                  ignorePointers: true,
                ),
                SizedBox(height: 30),
                InkWell(
                  borderRadius: BorderRadius.circular(15),
                  onTap: () {
                    handleUnauthorized(context, "Logout Successfully", true);
                  },
                  child: Container(
                    width: double.infinity,
                    height:
                        Utils.fullScreenHeight(context) *
                        (Responsive.isMobile(context) ? 0.06 : 0.07),
                    decoration: BoxDecoration(
                      color: Colors.red.shade100,
                      border: Border.all(color: AppColor.red),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Center(
                      child: Text(
                        "Logout",
                        style: TextStyle(
                          color: AppColor.red,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
