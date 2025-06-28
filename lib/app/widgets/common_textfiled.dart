import 'package:chat_app/app/core/constants/app_color.dart';
import 'package:flutter/material.dart';

// ignore: must_be_immutable
class CommonTextFiled extends StatelessWidget {
  TextEditingController? controller;
  String title;
  String? hintText;
  int? maxLength;
  int? maxLines;
  IconData? icon;
  bool isMobile;
  bool ignorePointers;
  bool isobscure;
  String? Function(String?)? validator;
  Widget? suffixIcon;
  Widget? prefixIcon;
  CommonTextFiled({
    super.key,
    this.controller,
    this.hintText,
    this.maxLength,
    this.maxLines,
    this.icon,
    this.isMobile = false,
    this.isobscure = false,
    this.ignorePointers = false,
    this.validator,
    this.suffixIcon,
    this.prefixIcon,
    this.title = "",
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: Text(
              title,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
        TextFormField(
          controller: controller,
          obscureText: isobscure,
          ignorePointers: ignorePointers,
          style: TextStyle(fontSize: isMobile ? 16 : 18),
          validator: validator,
          maxLength: maxLength,
          maxLines: maxLines,
          decoration: InputDecoration(
            contentPadding: EdgeInsets.only(
              top: isMobile ? 12 : 10,
              left: isMobile ? 15 : 10,
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            prefixIcon: prefixIcon,
            hintText: hintText,
            hintStyle: TextStyle(
              color: AppColor.grey4,
              fontSize: isMobile ? 14 : 16,
            ),
            suffixIcon: suffixIcon,
          ),
        ),
      ],
    );
  }
}
