import 'package:chat_app/app/core/constants/app_color.dart';
import 'package:chat_app/app/core/constants/app_string.dart';
import 'package:chat_app/app/modules/super_admin/provider/super_admin_provider.dart';
import 'package:chat_app/app/widgets/common_button.dart';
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
            CommonTextFiled(
              controller: usernameController,
              title: "Username",
              hintText: "Enter username",
            ),
            SizedBox(height: 20),
            CommonTextFiled(
              controller: firstController,
              hintText: "Enter firstname",
              title: "Firstname",
            ),
            SizedBox(height: 20),
            CommonTextFiled(
              controller: lastnameController,
              hintText: "Enter lastname",
              title: "Lastname",
            ),
            SizedBox(height: 20),
            CommonTextFiled(
              controller: passwordController,
              hintText: "Enter password",
              title: "Password",
            ),
            SizedBox(height: 20),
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
    widget.isEdit
        ? Provider.of<SuperAdminProvider>(context, listen: false).updateAdmin(
            context: context,
            id: widget.adminId!,
            firstName: firstController.text,
            lastname: lastnameController.text,
            password: passwordController.text,
          )
        : Provider.of<SuperAdminProvider>(context, listen: false).createAdmin(
            context: context,
            username: usernameController.text,
            firstName: firstController.text,
            lastname: lastnameController.text,
            password: passwordController.text,
          );
    _clearController();
  }

  void _clearController() {
    usernameController.clear();
    firstController.clear();
    lastnameController.clear();
    passwordController.clear();
  }
}
