import 'dart:developer';

import 'package:chat_app/app/core/constants/app_color.dart';
import 'package:chat_app/app/modules/user/models/get_chat_summary_response_model.dart';
import 'package:chat_app/app/modules/user/provider/chat_provider.dart';
import 'package:chat_app/app/modules/user/services/signalR_services.dart';
import 'package:chat_app/app/modules/user/views/chat_details_screen.dart';
import 'package:chat_app/app/modules/user/views/user_profile_screen.dart';
import 'package:chat_app/app/modules/user/views/user_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<ChatScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  ChatHubService chatHubService = ChatHubService();

  final Set<String> onlineUsers = {};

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

    if (mounted)
      setState(() {
        // Receive Message
        receivedMessage();
        // Online - Offline
        onlineOfflineUser();
      });
    super.initState();
  }

  void receivedMessage() {
    chatHubService.hubConnection.off('ReceiveMessage');
    chatHubService.hubConnection.on('ReceiveMessage', (arguments) {
      final fromUserId = arguments?[0];
      final message = arguments?[1];

      if (fromUserId == null || message == null) return;

      Provider.of<ChatProvider>(
        context,
        listen: false,
      ).fetchChatSummary(context: context);
      log("🗯 Chat Screen Count");
    });
  }

  void onlineOfflineUser() {
    chatHubService.hubConnection.off('UserOnlineStatusChanged');
    chatHubService.hubConnection.on("UserOnlineStatusChanged", (args) {
      final userId = args?[0] as String;
      final isOnline = args?[1] as bool;

      if (isOnline) {
        onlineUsers.add(userId);
      } else {
        onlineUsers.remove(userId);
      }

      Provider.of<ChatProvider>(
        context,
        listen: false,
      ).fetchChatSummary(context: context);

      log("🗯 Chat Screen User Online");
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
    super.build(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primaryColor,
        automaticallyImplyLeading: false,
        title: Padding(
          padding: EdgeInsets.only(left: 12),
          child: Text("E-Chat", style: TextStyle(color: AppColor.white)),
        ),
        actions: [
          CircleAvatar(
            backgroundColor: AppColor.white,
            child: IconButton(
              onPressed: () {
                FocusManager.instance.primaryFocus?.unfocus();
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => UserProfileScreen()),
                );
              },
              icon: Icon(Icons.person),
            ),
          ),
          SizedBox(width: 15),
        ],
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
                    hintText: "Search name",
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: filteredList.isEmpty
                    ? Center(child: Text("No user found"))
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

                                receivedMessage();
                                onlineOfflineUser();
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
                MaterialPageRoute(builder: (context) => UserScreen()),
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

            receivedMessage();
            onlineOfflineUser();
          }
        },
        child: Icon(Icons.add, color: AppColor.white),
      ),
    );
  }
}
