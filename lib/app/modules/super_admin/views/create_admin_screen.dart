import 'package:chat_app/app/core/constants/app_color.dart';
import 'package:chat_app/app/core/constants/app_string.dart';
import 'package:chat_app/app/modules/super_admin/provider/super_admin_provider.dart';
import 'package:chat_app/app/widgets/common_button.dart';
import 'package:chat_app/app/widgets/common_snackbar.dart';
import 'package:chat_app/app/widgets/common_textfiled.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// ignore: must_be_immutable
class CreateAdminScreen extends StatefulWidget {
  final bool isEdit;
  String? userName, firstName, lastName, adminId;
  CreateAdminScreen({
    super.key,
    required this.isEdit,
    this.firstName,
    this.lastName,
    this.userName,
    this.adminId,
  });

  @override
  State<CreateAdminScreen> createState() => _CreateAdminScreenState();
}

class _CreateAdminScreenState extends State<CreateAdminScreen> {
  final firstnameController = TextEditingController();
  final usernameController = TextEditingController();
  final lastnameController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.isEdit) {
      usernameController.text = widget.userName ?? "";
      firstnameController.text = widget.firstName ?? "";
      lastnameController.text = widget.lastName ?? "";
    }
  }

  @override
  void dispose() {
    _clearController();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final createAdminProvider = Provider.of<SuperAdminProvider>(
      context,
      listen: false,
    );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primaryColor,
        iconTheme: IconThemeData(color: AppColor.white),
        title: Text(
          widget.isEdit ? "Update Admin" : "Create Admin",
          style: TextStyle(color: AppColor.white),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Username
            CommonTextFiled(
              controller: usernameController,
              title: "Username",
              hintText: "Enter username",
              ignorePointers: widget.isEdit,
            ),
            SizedBox(height: 20),
            // First name
            CommonTextFiled(
              controller: firstnameController,
              hintText: "Enter firstname",
              title: "Firstname",
            ),
            SizedBox(height: 20),
            // Last name
            CommonTextFiled(
              controller: lastnameController,
              hintText: "Enter lastname",
              title: "Lastname",
            ),
            SizedBox(height: 20),
            // Password
            CommonTextFiled(
              controller: passwordController,
              hintText: "Enter password",
              title: "Password",
            ),
            SizedBox(height: 20),
            // Create - Update Admin Button
            Opacity(
              opacity: createAdminProvider.isLoading ? 0.5 : 1,
              child: CommonButton(
                color: AppColor.primaryColor,
                isLoader: createAdminProvider.isLoading,
                text: widget.isEdit
                    ? AppConst.UpdateAdmin
                    : AppConst.CreateAdmin,
                onPressed: _onCreateUpdateAdmin,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onCreateUpdateAdmin() {
    FocusScope.of(context).unfocus();
    if (usernameController.text.isEmpty) {
      showSnackBar(context: context, message: "Please enter admin name");
    } else if (firstnameController.text.isEmpty) {
      showSnackBar(context: context, message: "Please enter first name");
    } else if (lastnameController.text.isEmpty) {
      showSnackBar(context: context, message: "Please enter last name");
    } else if (passwordController.text.isEmpty) {
      showSnackBar(context: context, message: "Please enter password");
    } else {
      widget.isEdit
          ? Provider.of<SuperAdminProvider>(context, listen: false).updateAdmin(
              context: context,
              id: widget.adminId!,
              firstName: firstnameController.text,
              lastname: lastnameController.text,
              password: passwordController.text,
            )
          : Provider.of<SuperAdminProvider>(context, listen: false).createAdmin(
              context: context,
              username: usernameController.text,
              firstName: firstnameController.text,
              lastname: lastnameController.text,
              password: passwordController.text,
            );
      _clearController();
    }
  }

  void _clearController() {
    usernameController.clear();
    firstnameController.clear();
    lastnameController.clear();
    passwordController.clear();
  }
}
