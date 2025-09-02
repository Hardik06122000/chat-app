import 'package:chat_app/app/core/constants/app_color.dart';
import 'package:chat_app/app/core/constants/app_variable.dart';
import 'package:chat_app/app/modules/user/models/get_all_user_response_model.dart';
import 'package:chat_app/app/modules/user/provider/group/group_provider.dart';
import 'package:chat_app/app/modules/user/views/chat/chat_details_screen.dart';
import 'package:chat_app/app/modules/user/views/group/select_members_screen.dart';
import 'package:chat_app/app/modules/user/views/user_layout_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class GroupMemberInfoScreen extends StatefulWidget {
  final String name;
  final String profileUrl;
  final String groupId;

  const GroupMemberInfoScreen({
    super.key,
    required this.name,
    required this.profileUrl,
    required this.groupId,
  });

  @override
  State<GroupMemberInfoScreen> createState() => _GroupMemberInfoScreenState();
}

class _GroupMemberInfoScreenState extends State<GroupMemberInfoScreen> {
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<GroupProvider>(
        context,
        listen: false,
      ).fetchGroupMember(context: context, groupId: widget.groupId);
    });
    context.read<GroupProvider>().setLoadingAfterBuild(true);

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.white),
        title: Text(widget.name, style: TextStyle(color: Colors.white)),
        backgroundColor: AppColor.primaryColor,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Profile Section
            Container(
              padding: EdgeInsets.all(20),
              alignment: Alignment.center,
              child: CircleAvatar(
                radius: 60,
                child: Icon(Icons.groups_2, size: 50),
              ),
            ),
            Text(
              widget.name,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            Divider(height: 40),
            Consumer<GroupProvider>(
              builder: (context, provider, child) {
                return Column(
                  children: [
                    // Group Members Section
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Group Participants (${provider.getGroupMemberList.length})",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    if (provider.getGroupMemberList
                        .where(
                          (element) =>
                              element.role == "Owner" &&
                              element.userId == userId,
                        )
                        .isNotEmpty)
                      ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColor.primaryColor,
                          child: Icon(
                            Icons.person_add_outlined,
                            color: AppColor.white,
                          ),
                        ),
                        title: Text("Add Members"),
                        onTap: () async {
                          final result = Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => SelectMembersScreen(
                                selectedUser: provider.getGroupMemberList
                                    .map(
                                      (member) => GetAllUserList(
                                        id: member.userId,
                                        userName: member.memberName,
                                      ),
                                    )
                                    .toList(),
                                groupId: widget.groupId,
                              ),
                            ),
                          );

                          if (result == true) {
                            await Provider.of<GroupProvider>(
                              context,
                              listen: false,
                            ).fetchGroupMember(
                              context: context,
                              groupId: widget.groupId,
                            );
                          }
                        },
                      ),
                    ListView.builder(
                      physics: NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemCount: provider.getGroupMemberList.length,
                      itemBuilder: (context, index) {
                        final member = provider.getGroupMemberList[index];
                        return ListTile(
                          leading: CircleAvatar(
                            child: Text(member.memberName![0]),
                          ),
                          onTap: member.role == "Owner"
                              ? null
                              : () {
                                  showDialog(
                                    context: context,
                                    builder: (context) {
                                      return AlertDialog(
                                        content: Wrap(
                                          children: [
                                            ListTile(
                                              onTap: () {
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (context) =>
                                                        ChatDetailsScreen(
                                                          name:
                                                              member
                                                                  .memberName ??
                                                              "",
                                                          toUserId:
                                                              member.userId ??
                                                              "",
                                                        ),
                                                  ),
                                                );
                                              },
                                              title: Text(
                                                "Message ${member.memberName}",
                                              ),
                                            ),
                                            ListTile(
                                              onTap: () {
                                                Navigator.pop(context);
                                                showDialog(
                                                  context: context,
                                                  builder: (context) {
                                                    return AlertDialog(
                                                      content: Text(
                                                        'Remove ${member.memberName} from "${widget.name}" group?',
                                                      ),
                                                      actions: [
                                                        TextButton(
                                                          onPressed: () {
                                                            Navigator.pop(
                                                              context,
                                                            );
                                                          },
                                                          child: Text("Cancel"),
                                                        ),
                                                        OutlinedButton(
                                                          style: ButtonStyle(
                                                            backgroundColor:
                                                                WidgetStatePropertyAll(
                                                                  AppColor
                                                                      .primaryColor,
                                                                ),
                                                          ),
                                                          onPressed: () {
                                                            Provider.of<
                                                                  GroupProvider
                                                                >(
                                                                  context,
                                                                  listen: false,
                                                                )
                                                                .removeMembersToGroup(
                                                                  context:
                                                                      context,
                                                                  memberId:
                                                                      member
                                                                          .userId ??
                                                                      "",
                                                                  groupId: widget
                                                                      .groupId,
                                                                )
                                                                .then((value) {
                                                                  setState(() {
                                                                    currentIndex =
                                                                        1;
                                                                  });
                                                                });
                                                          },
                                                          child: Text(
                                                            "Ok",
                                                            style: TextStyle(
                                                              color: AppColor
                                                                  .white,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    );
                                                  },
                                                );
                                              },
                                              title: Text(
                                                "Remove ${member.memberName}",
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  );
                                },
                          title: Text(member.memberName ?? ""),
                          trailing: member.role == "Owner"
                              ? Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.teal.shade100,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    "Admin",
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                )
                              : null,
                        );
                      },
                    ),

                    if (provider.getGroupMemberList
                        .where(
                          (element) =>
                              element.role == "Owner" &&
                              element.userId == userId,
                        )
                        .isNotEmpty) ...[
                      Divider(),
                      ListTile(
                        leading: Icon(
                          Icons.edit_square,
                          color: AppColor.primaryColor,
                        ),
                        title: Text(
                          "Edit from group",
                          style: TextStyle(color: AppColor.primaryColor),
                        ),
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (_) {
                              TextEditingController _editController =
                                  TextEditingController(text: widget.name);
                              return AlertDialog(
                                title: Text("Edit Group Name"),
                                content: TextField(
                                  controller: _editController,
                                  style: TextStyle(fontSize: 16),
                                  decoration: InputDecoration(
                                    contentPadding: EdgeInsets.only(
                                      top: 12,
                                      left: 15,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    hintStyle: TextStyle(
                                      color: AppColor.grey4,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                    },
                                    child: Text("Cancel"),
                                  ),
                                  OutlinedButton(
                                    style: ButtonStyle(
                                      backgroundColor: WidgetStatePropertyAll(
                                        AppColor.primaryColor,
                                      ),
                                    ),
                                    onPressed: () {
                                      Provider.of<GroupProvider>(
                                            context,
                                            listen: false,
                                          )
                                          .updateGroup(
                                            context: context,
                                            groupName: _editController.text,
                                            groupId: widget.groupId,
                                            groupImageUrl: "",
                                          )
                                          .then((value) {
                                            _editController.clear();

                                            Navigator.pushAndRemoveUntil(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    UserLayoutScreen(),
                                              ),
                                              (route) => false,
                                            );
                                            setState(() {
                                              currentIndex = 1;
                                            });
                                          });
                                    },
                                    child: Text(
                                      "Save",
                                      style: TextStyle(color: AppColor.white),
                                    ),
                                  ),
                                ],
                              );
                            },
                          );
                        },
                      ),
                    ],

                    Divider(),

                    // Admin only - Remove from group
                    if (provider.getGroupMemberList
                        .where(
                          (element) =>
                              element.role == "Owner" &&
                              element.userId == userId,
                        )
                        .isNotEmpty)
                      ListTile(
                        leading: Icon(Icons.remove_circle, color: Colors.red),
                        title: Text(
                          "Remove from group",
                          style: TextStyle(color: Colors.red),
                        ),
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (context) {
                              return AlertDialog(
                                title: Text("Delete ${widget.name}"),
                                content: Text(
                                  "Are you sure delete this group?",
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                    },
                                    child: Text("No"),
                                  ),
                                  OutlinedButton(
                                    style: ButtonStyle(
                                      backgroundColor: WidgetStatePropertyAll(
                                        AppColor.primaryColor,
                                      ),
                                    ),
                                    onPressed: () {
                                      Provider.of<GroupProvider>(
                                            context,
                                            listen: false,
                                          )
                                          .removeGroup(
                                            context: context,
                                            groupID: widget.groupId,
                                          )
                                          .then((value) {
                                            Navigator.pushAndRemoveUntil(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    UserLayoutScreen(),
                                              ),
                                              (route) => false,
                                            );
                                            setState(() {
                                              currentIndex = 1;
                                            });
                                          });
                                    },
                                    child: Text(
                                      "Yes",
                                      style: TextStyle(color: AppColor.white),
                                    ),
                                  ),
                                ],
                              );
                            },
                          );
                        },
                      ),
                    if (!provider.getGroupMemberList
                        .where(
                          (element) =>
                              element.role == "Owner" &&
                              element.userId == userId,
                        )
                        .isNotEmpty)
                      ListTile(
                        leading: Icon(Icons.remove_circle, color: Colors.red),
                        title: Text(
                          "Exit from group",
                          style: TextStyle(color: Colors.red),
                        ),
                        onTap: () {
                          // Remove user action
                        },
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
