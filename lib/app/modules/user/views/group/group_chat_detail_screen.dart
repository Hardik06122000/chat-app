import 'package:chat_app/app/core/constants/app_color.dart';
import 'package:chat_app/app/core/constants/app_variable.dart';
import 'package:chat_app/app/modules/user/provider/chat_history_provider.dart';
import 'package:chat_app/app/modules/user/views/group/group_setting_screen.dart';
import 'package:chat_app/app/widgets/whatsapp_textfiled.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class GroupChatDetailScreen extends StatefulWidget {
  final String? image;
  final String name;
  final String groupId;

  const GroupChatDetailScreen({
    super.key,
    this.image,
    required this.name,
    required this.groupId,
  });

  @override
  State<GroupChatDetailScreen> createState() => _GroupChatDetailScreenState();
}

class _GroupChatDetailScreenState extends State<GroupChatDetailScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final Set<String> onlineUsers = {};

  @override
  void initState() {
    // ===================================================== Chat Hsistory API Call =====================================================
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ChatHistoryProvider>(
        context,
        listen: false,
      ).fetchChatHistory(context: context, toUserId: widget.groupId);
    });

    // ===================================================== Pagination =====================================================
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 50) {
        final chatProvider = Provider.of<ChatHistoryProvider>(
          context,
          listen: false,
        );
        if (chatProvider.hasMore && !chatProvider.isFetchingMore) {
          chatProvider.fetchChatHistory(
            context: context,
            toUserId: widget.groupId,
            pageNumber: chatProvider.currentPage + 1,
            isLoadMore: true,
          );
        }
      }
    });

    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  // Future<bool> _handleBack() async {
  //   await Provider.of<ChatHistoryProvider>(
  //     context,
  //     listen: false,
  //   ).fetchChatHistory(toUserId: widget.groupId, context: context);

  //   Navigator.pop(context, true);

  //   return false;
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primaryColor,
        iconTheme: IconThemeData(color: Colors.white),
        title: InkWell(
          onTap: () async {
            FocusManager.instance.primaryFocus?.unfocus();
            final result = Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => GroupMemberInfoScreen(
                  name: widget.name,
                  profileUrl: "",
                  groupId: widget.groupId,
                ),
              ),
            );

            if (result == true) {
              await Provider.of<ChatHistoryProvider>(
                context,
                listen: false,
              ).fetchChatHistory(context: context, toUserId: widget.groupId);
            }

            // Navigator.push(
            //   context,
            //   PageRouteBuilder(
            //     pageBuilder: (context, animation, secondaryAnimation) =>
            //         GroupMemberInfoScreen(
            //           name: widget.name,
            //           profileUrl: "",
            //           groupId: widget.groupId,
            //         ),
            //     transitionsBuilder:
            //         (context, animation, secondaryAnimation, child) {
            //           const begin = Offset(1.0, 0.0);
            //           const end = Offset.zero;
            //           const curve = Curves.easeInOut;

            //           var tween = Tween(
            //             begin: begin,
            //             end: end,
            //           ).chain(CurveTween(curve: curve));

            //           return SlideTransition(
            //             position: animation.drive(tween),
            //             child: child,
            //           );
            //         },
            //   ),
            // );
          },
          child: Row(
            children: [
              CircleAvatar(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: widget.image == null || widget.image!.isEmpty
                      ? Text(widget.name[0])
                      : Image.asset(widget.image!),
                ),
              ),
              SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.name, style: TextStyle(color: Colors.white)),
                ],
              ),
            ],
          ),
        ),
        // actions: [
        //   IconButton(
        //     onPressed: () async {
        //       final result = await Navigator.push(
        //         context,
        //         MaterialPageRoute(
        //           builder: (_) => DisappearingMessagesScreen(
        //             selectedTime: selectedDisappearTime,
        //             toUserId: widget.toUserId,
        //             onSelected: (newTime) {
        //               if (mounted)
        //                 setState(() {
        //                   selectedDisappearTime = newTime;
        //                 });
        //             },
        //           ),
        //         ),
        //       );
        //       if (result == true) {
        //         await Provider.of<ChatHistoryProvider>(
        //           context,
        //           listen: false,
        //         ).fetchChatHistory(
        //           context: context,
        //           toUserId: widget.toUserId,
        //         );
        //         chatHubService.hubConnection.on(
        //           "DisappearingSettingChanged",
        //           (args) async {
        //             await handleDisappearSettingChanged(args);
        //           },
        //         );
        //       }
        //     },
        //     icon: Icon(Icons.timer),
        //   ),
        // ],
      ),
      body: Column(
        children: [
          Expanded(child: _buildMessageList()),
          WhatsAppInputBar(
            controller: _messageController,
            onChanged: (text) {},
            onSend: () => null,
          ),
          SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _buildMessageList() {
    return Consumer<ChatHistoryProvider>(
      builder: (context, chatHistoryProvider, _) {
        final messages = chatHistoryProvider.getChatHistoryList;
        final currentUserId = userId;

        if (messages.isEmpty) {
          return Center(child: Text("No message found"));
        }

        return ListView.builder(
          controller: _scrollController,
          reverse: true,
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          itemCount: messages.length,
          itemBuilder: (context, index) {
            final msg = messages[index];
            final isCurrentUser = msg.fromUserId == currentUserId;

            return GestureDetector(
              onLongPress: isCurrentUser
                  ? () {
                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: Text("Edit or Delete"),
                          actions: [
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              child: Text("Delete"),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                                showDialog(
                                  context: context,
                                  builder: (_) {
                                    TextEditingController _editController =
                                        TextEditingController(
                                          text: msg.message,
                                        );
                                    return AlertDialog(
                                      title: Text("Edit Message"),
                                      content: TextField(
                                        controller: _editController,
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () {
                                            Navigator.pop(context);
                                          },
                                          child: Text("Save"),
                                        ),
                                      ],
                                    );
                                  },
                                );
                              },
                              child: Text("Edit"),
                            ),
                          ],
                        ),
                      );
                    }
                  : null,
              child: Align(
                alignment: isCurrentUser
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: Container(
                  margin: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: isCurrentUser
                        ? AppColor.primaryColor
                        : AppColor.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(12),
                      topRight: Radius.circular(12),
                      bottomLeft: Radius.circular(isCurrentUser ? 12 : 0),
                      bottomRight: Radius.circular(isCurrentUser ? 0 : 12),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: isCurrentUser
                        ? CrossAxisAlignment.end
                        : CrossAxisAlignment.start,
                    children: [
                      // msg.type == "image"
                      //     ? ClipRRect(
                      //   borderRadius: BorderRadius.circular(12),
                      //   child: Image.network(
                      //     msg.message ?? "",
                      //     width: 200,
                      //     height: 200,
                      //     fit: BoxFit.cover,
                      //     errorBuilder: (_, __, ___) => Icon(Icons.broken_image),
                      //   ),
                      // )
                      //     : msg.type == "document"
                      //     ?
                      // Row(
                      //   mainAxisSize: MainAxisSize.min,
                      //   children: [
                      //     Icon(
                      //       Icons.insert_drive_file,
                      //       color: isCurrentUser ? Colors.white : Colors.black,
                      //     ),
                      //     const SizedBox(width: 8),
                      //     Flexible(
                      //       child: Text(
                      //         msg.message?.split('/').last ?? 'Document',
                      //         style: TextStyle(
                      //           color: isCurrentUser
                      //               ? Colors.white
                      //               : Colors.black,
                      //           decoration: TextDecoration.underline,
                      //         ),
                      //       ),
                      //     ),
                      //   ],
                      // ),
                      Text(
                        msg.message ?? "",
                        style: TextStyle(
                          fontSize: 16,
                          color: isCurrentUser
                              ? AppColor.white
                              : AppColor.black,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        "${DateFormat('h:mm a').format(DateTime.parse(msg.sentAt ?? "").add(Duration(hours: 5, minutes: 30)))}",
                        style: TextStyle(
                          fontSize: 11,
                          color: isCurrentUser
                              ? AppColor.white
                              : AppColor.black,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
