import 'package:chat_app/app/core/constants/app_color.dart';
import 'package:chat_app/app/core/constants/app_variable.dart';
import 'package:chat_app/app/core/utils/utilsz.dart';
import 'package:chat_app/app/data/responsive_page.dart';
import 'package:flutter/material.dart';

void showSnackBar({
  required BuildContext context,
  String message = '',
  bool isSuccess = false,
}) {
  try {
    final isTablet = Responsive.isTablet(context);
    final isMobile = Responsive.isMobile(context);

    final snackBar = SnackBar(
      duration: const Duration(seconds: 2),
      behavior: isTablet ? SnackBarBehavior.fixed : SnackBarBehavior.floating,
      backgroundColor: isSuccess ? AppColor.green : AppColor.red,
      elevation: isTablet ? 20 : 15,
      margin: isTablet
          ? EdgeInsets.symmetric(
              horizontal: Utils.fullScreenWidth(context) * 0.2,
              vertical: 24,
            )
          : null,
      content: Text(
        message,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: isTablet ? (isMobile ? 14 : 20) : null,
        ),
        textAlign: isMobile ? null : TextAlign.center,
      ),
    );

    final messenger =
        ScaffoldMessenger.maybeOf(context) ??
        rootScaffoldMessengerKey.currentState;
    messenger?.hideCurrentSnackBar();
    messenger?.showSnackBar(snackBar);
  } catch (e) {
    debugPrint('SnackBar Error: $e');
  }
}
