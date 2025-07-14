import 'package:chat_app/app/core/constants/app_color.dart';
import 'package:chat_app/app/modules/super_admin/models/get_admin_user_chat_tree_model.dart';
import 'package:flutter/material.dart';

// ignore: must_be_immutable
class ClientScreen extends StatefulWidget {
  List<Users>? users;
  String? adminName;
  ClientScreen({super.key, required this.users, required this.adminName});

  @override
  State<ClientScreen> createState() => _ClientScreenState();
}

class _ClientScreenState extends State<ClientScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primaryColor,
        iconTheme: IconThemeData(color: AppColor.white),
        title: Padding(
          padding: EdgeInsets.only(left: 12),
          child: Text(
            "${widget.adminName} all user",
            style: TextStyle(color: AppColor.white),
          ),
        ),
      ),
      body: ListView.builder(
        padding: EdgeInsets.all(8),
        itemCount: widget.users!.length,
        itemBuilder: (context, index) {
          final user = widget.users![index];
          return Card(
            color: AppColor.white,
            child: ListTile(
              title: Text(user.userName ?? ""),
              subtitle: Text(user.userFullName ?? ""),
              // trailing: Row(
              //   mainAxisSize: MainAxisSize.min,
              //   children: [
              //     CircleAvatar(
              //       backgroundColor: AppColor.primaryColor,
              //       child: IconButton(
              //         icon: const Icon(Icons.edit, color: AppColor.white),
              //         onPressed: () {
              //           Navigator.push(
              //             context,
              //             MaterialPageRoute(
              //               builder: (context) => CreateUserScreen(
              //                 isEdit: true,
              //                 userName: user.userName,
              //                 firstName: user.userFullName,
              //                 lastName: user.userFullName,
              //               ),
              //             ),
              //           );
              //         },
              //       ),
              //     ),
              //     SizedBox(width: 10),
              //     CircleAvatar(
              //       backgroundColor: AppColor.red,
              //       child: IconButton(
              //         icon: const Icon(Icons.delete, color: AppColor.white),
              //         onPressed: () {
              //           showDialog(
              //             context: context,
              //             builder: (context) {
              //               return AlertDialog(
              //                 title: Text(
              //                   "Delete ${widget.users![index].userName}",
              //                 ),
              //                 content: Text("Are you sure delete this user?"),
              //                 actions: [
              //                   TextButton(
              //                     onPressed: () {
              //                       Navigator.pop(context);
              //                     },
              //                     child: Text("No"),
              //                   ),
              //                   OutlinedButton(
              //                     style: ButtonStyle(
              //                       backgroundColor: WidgetStatePropertyAll(
              //                         AppColor.primaryColor,
              //                       ),
              //                     ),
              //                     onPressed: () {
              //                       Provider.of<AdminProvider>(
              //                         context,
              //                         listen: false,
              //                       ).removeUser(
              //                         context: context,
              //                         userID: user.userId,
              //                       );
              //                     },
              //                     child: Text(
              //                       "Yes",
              //                       style: TextStyle(color: AppColor.white),
              //                     ),
              //                   ),
              //                 ],
              //               );
              //             },
              //           );
              //           FocusManager.instance.primaryFocus?.unfocus();
              //         },
              //       ),
              //     ),
              //   ],
              // ),
            ),
          );
        },
      ),
      // floatingActionButton: FloatingActionButton(
      //   backgroundColor: AppColor.primaryColor,
      //   onPressed: () {
      //     Navigator.push(
      //       context,
      //       MaterialPageRoute(
      //         builder: (context) => CreateUserScreen(isEdit: false),
      //       ),
      //     );
      //   },
      //   child: Icon(Icons.group_add_sharp, color: AppColor.white),
      // ),
    );
  }
}

// import 'package:chat_app/app/core/constants/app_color.dart';
// import 'package:chat_app/app/modules/admin/provider/admin_provider.dart';
// import 'package:chat_app/app/modules/admin/views/create_user_screen.dart';
// import 'package:chat_app/app/modules/user/provider/user_provider.dart';
// import 'package:chat_app/app/widgets/common_button.dart';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';

// class ClientScreen extends StatefulWidget {
//   final String adminName;
//   final String userID;
//   const ClientScreen({
//     super.key,
//     required this.userID,
//     required this.adminName,
//   });

//   @override
//   State<ClientScreen> createState() => _ClientScreenState();
// }

// class _ClientScreenState extends State<ClientScreen> {
//   @override
//   void initState() {
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       Provider.of<AdminProvider>(
//         context,
//         listen: false,
//       ).fetchUser(context: context, userID: widget.userID);
//     });
//     context.read<UserProvider>().setLoadingAfterBuild(true);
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
//             "${widget.adminName} all user",
//             style: TextStyle(color: AppColor.white),
//           ),
//         ),
//       ),
//       body: Consumer<AdminProvider>(
//         builder: (context, provider, child) {
//           if (provider.isLoading) {
//             return CommonLoader();
//           }
//           if (provider.getUserList.isEmpty) {
//             return Center(child: Text("No user found."));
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
//                             Provider.of<AdminProvider>(
//                               context,
//                               listen: false,
//                             ).removeUser(context: context, userID: user.id);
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
//             ).fetchUser(context: context, userID: widget.userID);
//           });
//         },
//         child: Icon(Icons.group_add_sharp, color: AppColor.white),
//       ),
//     );
//   }
// }
