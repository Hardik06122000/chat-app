import 'package:chat_app/app/core/constants/app_color.dart';
import 'package:chat_app/app/core/constants/app_variable.dart';
import 'package:chat_app/app/modules/user/models/get_all_user_response_model.dart';
import 'package:chat_app/app/modules/user/provider/group/group_provider.dart';
import 'package:chat_app/app/modules/user/provider/user_provider.dart';
import 'package:chat_app/app/modules/user/views/group/create_group_screen.dart';
import 'package:chat_app/app/widgets/common_button.dart';
import 'package:chat_app/app/widgets/common_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// ignore: must_be_immutable
class SelectMembersScreen extends StatefulWidget {
  List<GetAllUserList>? selectedUser;
  String? groupId;
  SelectMembersScreen({super.key, this.selectedUser, this.groupId});

  @override
  State<SelectMembersScreen> createState() => _SelectMembersScreenState();
}

class _SelectMembersScreenState extends State<SelectMembersScreen> {
  List<GetAllUserList> selectedUsers = [];
  String searchQuery = "";
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    if (widget.selectedUser != null) {
      selectedUsers = List.from(widget.selectedUser!);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<UserProvider>(
        context,
        listen: false,
      ).fetchUser(context: context);
    });
    context.read<UserProvider>().setLoadingAfterBuild(true);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primaryColor,
        iconTheme: IconThemeData(color: AppColor.white),
        title: Padding(
          padding: EdgeInsets.only(left: 12),
          child: Text(
            widget.groupId != null
                ? "Add members to group"
                : "Select members for new group",
            style: TextStyle(color: AppColor.white),
          ),
        ),
      ),
      body: Consumer<UserProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) return CommonLoader();

          final removeMeUsers = provider.getAllUserList
              .where((user) => user.id != userId)
              .toList();

          final filteredUsers = removeMeUsers.where((user) {
            final name = user.userName?.toLowerCase() ?? "";
            return name.contains(searchQuery.toLowerCase());
          }).toList();

          if (filteredUsers.isEmpty) {
            return Column(
              children: [
                _buildSearchBar(),
                Expanded(child: Center(child: Text("No Users found."))),
              ],
            );
          }

          return Column(
            children: [
              _buildSearchBar(),
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.only(top: 10),
                  itemCount: filteredUsers.length,
                  itemBuilder: (_, index) {
                    final user = filteredUsers[index];
                    final isPreSelected =
                        widget.selectedUser?.any((u) => u.id == user.id) ??
                        false;
                    final isSelected = selectedUsers.any(
                      (u) => u.id == user.id,
                    );

                    return ListTile(
                      leading: CircleAvatar(child: Text(user.userName![0])),
                      title: Text(user.userName ?? ""),
                      trailing: Checkbox(
                        activeColor: AppColor.primaryColor,
                        value: isSelected,
                        onChanged: isPreSelected
                            ? null
                            : (_) {
                                if (mounted)
                                  setState(() {
                                    isSelected
                                        ? selectedUsers.removeWhere(
                                            (u) => u.id == user.id,
                                          )
                                        : selectedUsers.add(user);
                                  });
                              },
                      ),
                    );
                  },
                ),
              ),
              if (selectedUsers.isNotEmpty)
                Padding(
                  padding: EdgeInsets.all(12),
                  child: TextButton(
                    onPressed: () {
                      if (widget.groupId != null) {
                        // Existing group → Add members API
                        final newMembers = selectedUsers
                            .where(
                              (u) =>
                                  !(widget.selectedUser?.any(
                                        (exist) => exist.id == u.id,
                                      ) ??
                                      false),
                            )
                            .toList();

                        if (newMembers.isEmpty) {
                          showSnackBar(
                            context: context,
                            message: "No new members selected",
                          );
                          return;
                        }

                        final newIds = newMembers.map((m) => m.id!).toList();

                        Provider.of<GroupProvider>(
                          context,
                          listen: false,
                        ).addMembersToGroup(
                          context: context,
                          groupId: widget.groupId!,
                          memberIds: newIds,
                        );
                      } else {
                        // New group → go to CreateGroupScreen
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CreateGroupScreen(selectedUsers),
                          ),
                        );
                      }
                    },
                    child: Text('Add', style: TextStyle(color: AppColor.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.primaryColor,
                      minimumSize: Size(double.infinity, 50),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(15, 15, 15, 0),
      child: TextField(
        controller: searchController,
        onChanged: (value) {
          if (mounted)
            setState(() {
              searchQuery = value;
            });
        },
        decoration: InputDecoration(
          hintText: "Search name",
          prefixIcon: Icon(Icons.search),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }
}
