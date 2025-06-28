import 'package:chat_app/app/core/constants/app_color.dart';
import 'package:chat_app/app/core/utils/utilsz.dart';
import 'package:chat_app/app/data/responsive_page.dart';
import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

class CommonButton extends StatelessWidget {
  final String text;
  final Color color;
  final VoidCallback onPressed;
  final bool isLoader;
  const CommonButton({
    super.key,
    required this.text,
    required this.color,
    required this.onPressed,
    required this.isLoader,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        minimumSize: Size(
          double.infinity,
          Utils.fullScreenHeight(context) *
              (Responsive.isMobile(context) ? 0.06 : 0.07),
        ),
      ),
      onPressed: onPressed,
      child: isLoader
          ? const CommonLoader()
          : Text(
              text,
              style: TextStyle(
                color: AppColor.white,
                fontWeight: FontWeight.bold,
                fontSize: Responsive.isMobile(context) ? 16 : 18,
              ),
            ),
    );
  }
}

class CommonLoader extends StatelessWidget {
  const CommonLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: LoadingAnimationWidget.progressiveDots(
        color: AppColor.white,
        size: 40,
      ),
    );
  }
}
