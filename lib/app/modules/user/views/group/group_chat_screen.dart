import 'package:chat_app/app/core/constants/app_color.dart';
import 'package:chat_app/app/modules/user/models/get_chat_summary_response_model.dart';
import 'package:chat_app/app/modules/user/provider/chat_provider.dart';
import 'package:chat_app/app/modules/user/views/group/select_members_screen.dart';
import 'package:chat_app/app/modules/user/views/chat/chat_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class GroupChatScreen extends StatefulWidget {
  const GroupChatScreen({super.key});

  @override
  State<GroupChatScreen> createState() => _GroupChatScreenState();
}

class _GroupChatScreenState extends State<GroupChatScreen> {
  TextEditingController searchController = TextEditingController();
  String searchQuery = "";

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ChatProvider>(
        context,
        listen: false,
      ).fetchChatSummary(context: context);
    });
    context.read<ChatProvider>().setLoadingAfterBuild(true);

    super.initState();
  }

  Map<String, String> getFormattedDateAndTime(String apiDateTimeString) {
    // Parse the input datetime
    DateTime originalDateTime = DateTime.parse(apiDateTimeString);

    // Subtract 10 years
    DateTime adjustedDateTime = DateTime(
      originalDateTime.year - 10,
      originalDateTime.month,
      originalDateTime.day,
      originalDateTime.hour,
      originalDateTime.minute,
      originalDateTime.second,
    ).add(Duration(minutes: 30, hours: 5));

    // Format separately
    String formattedDate = DateFormat('dd/MM/yyyy').format(adjustedDateTime);
    String formattedTime = DateFormat('h:mm a').format(adjustedDateTime);

    return {'date': formattedDate, 'time': formattedTime};
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primaryColor,
        automaticallyImplyLeading: false,
        title: Padding(
          padding: EdgeInsets.only(left: 12),
          child: Text("Group Chat", style: TextStyle(color: AppColor.white)),
        ),
      ),
      body: Consumer<ChatProvider>(
        builder: (context, provider, child) {
          List<ChatSummaryList> filteredList = provider.getChatSummaryList
              .where((chatUser) {
                final name = chatUser.userName?.toLowerCase() ?? "";
                return name.contains(searchQuery.toLowerCase());
              })
              .toList();

          return Column(
            children: [
              Padding(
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
                    hintText: "Search group",
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: filteredList.isEmpty
                    ? Center(child: Text("No group found"))
                    : ListView.builder(
                        itemCount: filteredList.length,
                        itemBuilder: (context, index) {
                          final chatUser = filteredList[index];
                          final result = getFormattedDateAndTime(
                            chatUser.lastMessageTime ?? "",
                          );

                          return ListTile(
                            leading: Stack(
                              children: [
                                CircleAvatar(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(20),
                                    child: Text(chatUser.userName?[0] ?? ""),
                                  ),
                                ),
                                if (chatUser.isOnline!)
                                  Positioned(
                                    bottom: 0,
                                    right: 2,
                                    child: CircleAvatar(
                                      radius: 5,
                                      backgroundColor: Colors.green,
                                    ),
                                  ),
                              ],
                            ),
                            title: Text(chatUser.userName ?? ""),
                            subtitle: Text(chatUser.lastMessage ?? ""),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Flexible(child: Text("${result['date']}")),
                                    Flexible(child: Text("${result['time']}")),
                                  ],
                                ),
                                if ((chatUser.unreadCount) > 0)
                                  Container(
                                    margin: EdgeInsets.only(left: 10),
                                    decoration: BoxDecoration(
                                      color: AppColor.primaryColor,
                                      shape: BoxShape.circle,
                                    ),
                                    padding: EdgeInsets.all(8),
                                    child: Text(
                                      chatUser.unreadCount.toString(),
                                      style: TextStyle(color: AppColor.white),
                                    ),
                                  ),
                              ],
                            ),
                            onTap: () async {
                              FocusManager.instance.primaryFocus?.unfocus();
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ChatDetailsScreen(
                                    toUserId: chatUser.userId ?? "",
                                    image: "",
                                    name: chatUser.userName ?? "",
                                  ),
                                ),
                              );
                              if (result == true) {
                                await Provider.of<ChatProvider>(
                                  context,
                                  listen: false,
                                ).fetchChatSummary(context: context);
                              }
                            },
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColor.primaryColor,
        onPressed: () async {
          FocusManager.instance.primaryFocus?.unfocus();
          final result =
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => SelectMembersScreen()),
              ).then((value) {
                Provider.of<ChatProvider>(
                  context,
                  listen: false,
                ).fetchChatSummary(context: context);
              });
          if (result == true) {
            await Provider.of<ChatProvider>(
              context,
              listen: false,
            ).fetchChatSummary(context: context);
          }
        },
        child: Icon(Icons.add, color: AppColor.white),
      ),
    );
  }
}
