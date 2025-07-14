import 'package:chat_app/app/core/constants/app_color.dart';
import 'package:chat_app/app/core/constants/app_string.dart';
import 'package:chat_app/app/modules/admin/provider/admin_provider.dart';
import 'package:chat_app/app/widgets/common_button.dart';
import 'package:chat_app/app/widgets/common_snackbar.dart';
import 'package:chat_app/app/widgets/common_textfiled.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// ignore: must_be_immutable
class CreateUserScreen extends StatefulWidget {
  final bool isEdit;
  String? userName, firstName, lastName, userID;
  CreateUserScreen({
    super.key,
    required this.isEdit,
    this.firstName,
    this.lastName,
    this.userName,
    this.userID,
  });

  @override
  State<CreateUserScreen> createState() => _CreateUserScreenState();
}

class _CreateUserScreenState extends State<CreateUserScreen> {
  final firstController = TextEditingController();
  final usernameController = TextEditingController();
  final lastnameController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.isEdit) {
      usernameController.text = widget.userName ?? "";
      firstController.text = widget.firstName ?? "";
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
    final createUserProvider = Provider.of<AdminProvider>(
      context,
      listen: false,
    );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primaryColor,
        iconTheme: IconThemeData(color: AppColor.white),
        title: Text(
          widget.isEdit ? "Update User" : "Create User",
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
              controller: firstController,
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
            // Create - Update User Button
            Opacity(
              opacity: createUserProvider.isAddEditLoading ? 0.5 : 1,
              child: CommonButton(
                color: AppColor.primaryColor,
                isLoader: createUserProvider.isAddEditLoading,
                text: widget.isEdit ? AppConst.UpdateUser : AppConst.CreateUser,
                onPressed: _onCreateUpdateUser,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onCreateUpdateUser() {
    FocusScope.of(context).unfocus();
    if (usernameController.text.isEmpty) {
      showSnackBar(context: context, message: "Please enter user name");
    } else if (firstController.text.isEmpty) {
      showSnackBar(context: context, message: "Please enter first name");
    } else if (lastnameController.text.isEmpty) {
      showSnackBar(context: context, message: "Please enter last name");
    } else if (passwordController.text.isEmpty) {
      showSnackBar(context: context, message: "Please enter password");
    } else {
      widget.isEdit
          ? Provider.of<AdminProvider>(context, listen: false).updateUser(
              context: context,
              id: widget.userID!,
              firstName: firstController.text,
              lastname: lastnameController.text,
              password: passwordController.text,
            )
          : Provider.of<AdminProvider>(context, listen: false).createUser(
              context: context,
              username: usernameController.text,
              firstName: firstController.text,
              lastname: lastnameController.text,
              password: passwordController.text,
            );
      _clearController();
    }
  }

  void _clearController() {
    usernameController.clear();
    firstController.clear();
    lastnameController.clear();
    passwordController.clear();
  }
}
