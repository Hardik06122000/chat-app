import 'package:flutter/widgets.dart';

class Utils {
  static fullScreenHeight(BuildContext context) {
    return MediaQuery.of(context).size.height;
  }

  static fullScreenWidth(BuildContext context) {
    return MediaQuery.of(context).size.width;
  }
}
