import 'package:chat_app/app/core/constants/app_color.dart';
import 'package:chat_app/app/core/constants/app_variable.dart';
import 'package:chat_app/app/modules/user/models/get_all_user_response_model.dart';
import 'package:chat_app/app/modules/user/provider/user_provider.dart';
import 'package:chat_app/app/modules/user/views/group/create_group_screen.dart';
import 'package:chat_app/app/widgets/common_button.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SelectMembersScreen extends StatefulWidget {
  @override
  _SelectMembersScreenState createState() => _SelectMembersScreenState();
}

class _SelectMembersScreenState extends State<SelectMembersScreen> {
  List<GetAllUserList> selectedUsers = [];
  String searchQuery = "";
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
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
            "Add members to group",
            style: TextStyle(color: AppColor.white),
          ),
        ),
      ),
      body: Consumer<UserProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return CommonLoader();
          }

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
                    final isSelected = selectedUsers.contains(user);
                    return ListTile(
                      leading: CircleAvatar(child: Text(user.userName![0])),
                      title: Text(user.userName ?? ""),
                      trailing: Checkbox(
                        activeColor: AppColor.primaryColor,
                        value: isSelected,
                        onChanged: (_) {
                          setState(() {
                            isSelected
                                ? selectedUsers.remove(user)
                                : selectedUsers.add(user);
                          });
                        },
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: EdgeInsets.all(12),
                child: TextButton(
                  onPressed: selectedUsers.isEmpty
                      ? null
                      : () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CreateGroupScreen(selectedUsers),
                            ),
                          );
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
