import 'dart:developer';

import 'package:chat_app/app/core/constants/app_color.dart';
import 'package:chat_app/app/modules/user/models/group/get_group_response_model.dart';
import 'package:chat_app/app/modules/user/provider/group/group_provider.dart';
import 'package:chat_app/app/modules/user/services/signalR_services.dart';
import 'package:chat_app/app/modules/user/views/group/group_chat_detail_screen.dart';
import 'package:chat_app/app/modules/user/views/group/select_members_screen.dart';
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
  ChatHubService chatHubService = ChatHubService();
  String searchQuery = "";

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<GroupProvider>(
        context,
        listen: false,
      ).fetchGroup(context: context);
    });
    context.read<GroupProvider>().setLoadingAfterBuild(true);

    if (mounted)
      setState(() {
        // Receive Message
        receivedMessage();
      });
    super.initState();
  }

  void receivedMessage() {
    chatHubService.hubConnection.off('ReceiveGroupMessage');
    chatHubService.hubConnection.on('ReceiveGroupMessage', (arguments) {
      final fromUserId = arguments?[0];
      final message = arguments?[1];

      if (fromUserId == null || message == null) return;

      Provider.of<GroupProvider>(
        context,
        listen: false,
      ).fetchGroup(context: context);
      log("🗯 Chat Screen Count");
    });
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
      body: Consumer<GroupProvider>(
        builder: (context, provider, child) {
          List<GroupList> filteredList = provider.getGroupList.where((
            chatGroup,
          ) {
            final name = chatGroup.name?.toLowerCase() ?? "";
            return name.contains(searchQuery.toLowerCase());
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(15, 15, 15, 8),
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
                          final chatGroup = filteredList[index];
                          // final result = getFormattedDateAndTime(
                          //   chatUser.lastMessageTime ?? "",
                          // );

                          return ListTile(
                            leading: Stack(
                              children: [
                                CircleAvatar(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(20),
                                    child: Text(chatGroup.name?[0] ?? ""),
                                  ),
                                ),
                              ],
                            ),
                            title: Text(chatGroup.name ?? ""),
                            subtitle: Text(chatGroup.lastMessage ?? ""),
                            // trailing: Row(
                            //   mainAxisSize: MainAxisSize.min,
                            //   mainAxisAlignment: MainAxisAlignment.center,
                            //   children: [
                            //     Column(
                            //       crossAxisAlignment: CrossAxisAlignment.center,
                            //       mainAxisAlignment: MainAxisAlignment.center,
                            //       children: [
                            //         Flexible(child: Text("${result['date']}")),
                            //         Flexible(child: Text("${result['time']}")),
                            //       ],
                            //     ),
                            //     if ((chatUser.unreadCount) > 0)
                            //       Container(
                            //         margin: EdgeInsets.only(left: 10),
                            //         decoration: BoxDecoration(
                            //           color: AppColor.primaryColor,
                            //           shape: BoxShape.circle,
                            //         ),
                            //         padding: EdgeInsets.all(8),
                            //         child: Text(
                            //           chatUser.unreadCount.toString(),
                            //           style: TextStyle(color: AppColor.white),
                            //         ),
                            //       ),
                            //   ],
                            // ),
                            onTap: () async {
                              FocusManager.instance.primaryFocus?.unfocus();
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => GroupChatDetailScreen(
                                    groupId: chatGroup.groupId ?? "",
                                    image: "",
                                    name: chatGroup.name ?? "",
                                  ),
                                ),
                              );
                              if (result == true) {
                                await Provider.of<GroupProvider>(
                                  context,
                                  listen: false,
                                ).fetchGroup(context: context);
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
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => SelectMembersScreen()),
          );
          if (result == true) {
            await Provider.of<GroupProvider>(
              context,
              listen: false,
            ).fetchGroup(context: context);
          }
        },
        child: Icon(Icons.add, color: AppColor.white),
      ),
    );
  }
}
