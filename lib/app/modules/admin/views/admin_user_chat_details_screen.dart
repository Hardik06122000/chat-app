import 'package:chat_app/app/core/constants/app_color.dart';
import 'package:chat_app/app/modules/admin/provider/admin_chat_provider.dart';
import 'package:chat_app/app/modules/user/services/signalR_services.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class AdminChatDetailsScreen extends StatefulWidget {
  final String? image;
  final String name;
  final String fromUserId;
  final String toUserId;

  const AdminChatDetailsScreen({
    super.key,
    this.image,
    required this.name,
    required this.fromUserId,
    required this.toUserId,
  });

  @override
  State<AdminChatDetailsScreen> createState() => _AdminChatDetailsScreenState();
}

class _AdminChatDetailsScreenState extends State<AdminChatDetailsScreen> {
  final ScrollController _scrollController = ScrollController();
  ChatHubService chatHubService = ChatHubService();

  @override
  void initState() {
    // ===================================================== Admin Chat Hsistory API Call =====================================================
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AdminChatHistoryProvider>(
        context,
        listen: false,
      ).fetchAdminChatHistory(
        context: context,
        fromUserId: widget.fromUserId,
        toUserId: widget.toUserId,
      );
    });

    // ===================================================== Pagination =====================================================
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 50) {
        final chatProvider = Provider.of<AdminChatHistoryProvider>(
          context,
          listen: false,
        );
        if (chatProvider.hasMore && !chatProvider.isFetchingMore) {
          chatProvider.fetchAdminChatHistory(
            context: context,
            fromUserId: widget.fromUserId,
            toUserId: widget.toUserId,
            pageNumber: chatProvider.currentPage + 1,
            isLoadMore: true,
          );
        }
      }
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primaryColor,
        iconTheme: IconThemeData(color: Colors.white),
        title: Row(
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
            Text(widget.name, style: TextStyle(color: Colors.white)),
          ],
        ),
      ),
      body: Column(children: [Expanded(child: _buildMessageList())]),
    );
  }

  Widget _buildMessageList() {
    return Consumer<AdminChatHistoryProvider>(
      builder: (context, chatHistoryProvider, _) {
        final messages = chatHistoryProvider.getAdminChatHistoryList;
        final currentUserId = widget.fromUserId;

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
              onLongPress: msg.isDeleted!
                  ? null
                  : () {
                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: Text("Edit or Delete"),
                          actions: [
                            TextButton(
                              onPressed: () {
                                Provider.of<AdminChatHistoryProvider>(
                                  context,
                                  listen: false,
                                ).deleteAdminUserChat(
                                  context: context,
                                  messageId: msg.id ?? "",
                                );
                                Navigator.pop(context);
                                Provider.of<AdminChatHistoryProvider>(
                                  context,
                                  listen: false,
                                ).fetchAdminChatHistory(
                                  context: context,
                                  fromUserId: widget.fromUserId,
                                  toUserId: widget.toUserId,
                                );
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
                                            Provider.of<
                                                  AdminChatHistoryProvider
                                                >(context, listen: false)
                                                .editAdminUserChat(
                                                  context: context,
                                                  messageId: msg.id ?? "",
                                                  message: _editController.text,
                                                );
                                            Navigator.pop(context);
                                            Provider.of<
                                                  AdminChatHistoryProvider
                                                >(context, listen: false)
                                                .fetchAdminChatHistory(
                                                  context: context,
                                                  fromUserId: widget.fromUserId,
                                                  toUserId: widget.toUserId,
                                                );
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
                    },
              child: Align(
                alignment: isCurrentUser
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: Container(
                  margin: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: msg.isDeleted!
                        ? AppColor.red
                        : isCurrentUser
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
                      Text(
                        msg.message ?? "",
                        style: TextStyle(
                          fontSize: 16,
                          color: msg.isDeleted!
                              ? AppColor.white
                              : isCurrentUser
                              ? AppColor.white
                              : AppColor.black,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        "${DateFormat('h:mm a').format(DateTime.parse(msg.sentAt ?? "").add(Duration(hours: 5, minutes: 30)))}",
                        style: TextStyle(
                          fontSize: 11,
                          color: msg.isDeleted!
                              ? AppColor.white
                              : isCurrentUser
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
