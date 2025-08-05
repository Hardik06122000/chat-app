import 'package:chat_app/app/core/constants/app_color.dart';
import 'package:chat_app/app/core/constants/app_variable.dart';
import 'package:chat_app/app/modules/user/models/get_all_user_response_model.dart';
import 'package:chat_app/app/modules/user/views/user_layout_screen.dart';
import 'package:chat_app/app/widgets/common_snackbar.dart';
import 'package:flutter/material.dart';

class CreateGroupScreen extends StatefulWidget {
  final List<GetAllUserList> members;

  CreateGroupScreen(this.members);

  @override
  _CreateGroupScreenState createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  final TextEditingController _groupNameController = TextEditingController();

  void removeMember(GetAllUserList user) {
    setState(() {
      widget.members.remove(user);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primaryColor,
        iconTheme: IconThemeData(color: AppColor.white),
        title: Text('Create Group', style: TextStyle(color: AppColor.white)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          children: [
            TextField(
              controller: _groupNameController,
              decoration: InputDecoration(
                hintText: "Enter group name",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            SizedBox(height: 20),
            Row(
              children: [
                Icon(Icons.group_add),
                SizedBox(width: 8),
                Text('Add members to group', style: TextStyle(fontSize: 16)),
              ],
            ),
            SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: widget.members.length,
                itemBuilder: (_, index) {
                  final user = widget.members[index];
                  return ListTile(
                    contentPadding: EdgeInsets.all(0),
                    leading: CircleAvatar(child: Text(user.userName![0])),
                    title: Text(user.userName ?? ""),
                    trailing: IconButton(
                      icon: Icon(Icons.close, color: Colors.red),
                      onPressed: () => removeMember(user),
                    ),
                  );
                },
              ),
            ),
            ElevatedButton(
              onPressed: () {
                if (_groupNameController.text.isEmpty) {
                  showSnackBar(
                    context: context,
                    message: "Please enter group name",
                  );
                } else if (widget.members.isEmpty) {
                  showSnackBar(
                    context: context,
                    message: "Please select member",
                  );
                } else {
                  // Handle create group logic
                  print('Group Name: ${_groupNameController.text}');
                  print(
                    'Members: ${widget.members.map((e) => e.userName).toList()}',
                  );
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('Group Created')));
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => UserLayoutScreen()),
                    (route) => false,
                  );
                  setState(() {
                    currentIndex = 1;
                  }); // Handle create group logic
                  print('Group Name: ${_groupNameController.text}');
                  print(
                    'Members: ${widget.members.map((e) => e.userName).toList()}',
                  );
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('Group Created')));
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => UserLayoutScreen()),
                    (route) => false,
                  );
                  setState(() {
                    currentIndex = 1;
                  });
                }
              },
              child: Text(
                'Create Group',
                style: TextStyle(color: AppColor.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.primaryColor,
                minimumSize: Size(double.infinity, 50),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
