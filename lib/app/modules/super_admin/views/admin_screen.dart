// import 'package:chat_app/app/core/constants/app_color.dart';
// import 'package:chat_app/app/modules/admin/provider/admin_provider.dart';
// import 'package:chat_app/app/modules/admin/views/create_user_screen.dart';
// import 'package:chat_app/app/modules/user/views/user_profile_screen.dart';
// import 'package:chat_app/app/widgets/common_button.dart';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';

// class AdminScreen extends StatefulWidget {
//   const AdminScreen({super.key});

//   @override
//   State<AdminScreen> createState() => _AdminScreenState();
// }

// class _AdminScreenState extends State<AdminScreen> {
//   @override
//   void initState() {
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       Provider.of<AdminProvider>(
//         context,
//         listen: false,
//       ).fetchUser(context: context);
//     });
//     context.read<AdminProvider>().setLoadingAfterBuild(true);
//     super.initState();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: AppColor.primaryColor,
//         automaticallyImplyLeading: false,
//         title: Padding(
//           padding: EdgeInsets.only(left: 12),
//           child: Text(
//             "Admin Dashboard",
//             style: TextStyle(color: AppColor.white),
//           ),
//         ),
//         actions: [
//           CircleAvatar(
//             backgroundColor: AppColor.white,
//             child: IconButton(
//               onPressed: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => UserProfileScreen()),
//                 );
//               },
//               icon: Icon(Icons.person),
//             ),
//           ),
//           SizedBox(width: 15),
//         ],
//       ),
//       body: Consumer<AdminProvider>(
//         builder: (context, provider, child) {
//           if (provider.isLoading) {
//             return CommonLoader();
//           }
//           if (provider.getUserList.isEmpty) {
//             return Center(child: Text("No products found."));
//           }
//           return ListView.builder(
//             padding: EdgeInsets.all(8),
//             itemCount: provider.getUserList.length,
//             itemBuilder: (context, index) {
//               final user = provider.getUserList[index];
//               return Card(
//                 color: AppColor.white,
//                 child: ListTile(
//                   title: Text(user.userName ?? ""),
//                   subtitle: Text(user.name ?? ""),
//                   trailing: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       CircleAvatar(
//                         backgroundColor: AppColor.primaryColor,
//                         child: IconButton(
//                           icon: const Icon(Icons.edit, color: AppColor.white),
//                           onPressed: () {
//                             Navigator.push(
//                               context,
//                               MaterialPageRoute(
//                                 builder: (context) => CreateUserScreen(
//                                   isEdit: true,
//                                   userName: user.userName,
//                                   firstName: user.name,
//                                   lastName: user.lastName,
//                                 ),
//                               ),
//                             );
//                           },
//                         ),
//                       ),
//                       SizedBox(width: 10),
//                       CircleAvatar(
//                         backgroundColor: AppColor.red,
//                         child: IconButton(
//                           icon: const Icon(Icons.delete, color: AppColor.white),
//                           onPressed: () {
//                             provider.removeUser(
//                               context: context,
//                               userId: user.id,
//                             );
//                             FocusManager.instance.primaryFocus?.unfocus();
//                           },
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               );
//             },
//           );
//         },
//       ),
//       floatingActionButton: FloatingActionButton(
//         backgroundColor: AppColor.primaryColor,
//         onPressed: () {
//           Navigator.push(
//             context,
//             MaterialPageRoute(
//               builder: (context) => CreateUserScreen(isEdit: false),
//             ),
//           ).then((value) {
//             Provider.of<AdminProvider>(
//               context,
//               listen: false,
//             ).fetchUser(context: context);
//           });
//         },
//         child: Icon(Icons.group_add_sharp, color: AppColor.white),
//       ),
//     );
//   }
// }
