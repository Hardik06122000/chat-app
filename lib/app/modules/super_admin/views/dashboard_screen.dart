// import 'package:chat_app/app/core/constants/app_color.dart';
// import 'package:chat_app/app/core/constants/app_string.dart';
// import 'package:chat_app/app/data/responsive_page.dart';
// import 'package:chat_app/app/modules/super_admin/views/admin_screen.dart';
// import 'package:chat_app/app/modules/super_admin/views/client_screen.dart';
// import 'package:flutter/material.dart';

// class DashboardScreen extends StatefulWidget {
//   const DashboardScreen({super.key});

//   @override
//   State<DashboardScreen> createState() => _DashboardScreenState();
// }

// class _DashboardScreenState extends State<DashboardScreen> {
//   int currentIndex = 0;

//   final List<Widget> _screens = [AdminScreen(), ClientScreen()];

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColor.grey2,
//       body: _screens[currentIndex],
//       bottomNavigationBar: ClipRRect(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
//         child: Container(
//           decoration: BoxDecoration(
//             color: AppColor.grey2,
//             borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
//           ),
//           child: BottomNavigationBar(
//             selectedIconTheme: IconThemeData(color: AppColor.primaryColor),
//             selectedItemColor: AppColor.primaryColor,
//             elevation: 10,
//             backgroundColor: AppColor.white,
//             currentIndex: currentIndex,
//             selectedFontSize: Responsive.isMobile(context) ? 12 : 14,
//             unselectedFontSize: Responsive.isMobile(context) ? 12 : 14,
//             iconSize: Responsive.isMobile(context) ? 24 : 28,
//             onTap: (index) => setState(() => currentIndex = index),
//             items: [
//               BottomNavigationBarItem(
//                 icon: Icon(Icons.person),
//                 label: AppConst.Admin,
//                 backgroundColor: AppColor.white,
//               ),
//               BottomNavigationBarItem(
//                 icon: Icon(Icons.people_alt),
//                 label: AppConst.Client,
//                 backgroundColor: AppColor.white,
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
