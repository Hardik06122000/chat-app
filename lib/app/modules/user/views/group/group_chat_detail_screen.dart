import 'dart:async';
import 'dart:developer';
import 'dart:io';

import 'package:chat_app/app/core/constants/app_color.dart';
import 'package:chat_app/app/core/constants/app_variable.dart';
import 'package:chat_app/app/modules/user/models/group/get_group_chat_history_response_model.dart';
import 'package:chat_app/app/modules/user/provider/group/group_provider.dart';
import 'package:chat_app/app/modules/user/services/signalR_services.dart';
import 'package:chat_app/app/modules/user/views/group/group_setting_screen.dart';
import 'package:chat_app/app/widgets/coomon_image_priview.dart';
import 'package:chat_app/app/widgets/whatsapp_textfiled.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:signalr_netcore/hub_connection.dart';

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

  bool isTyping = false;

  ChatHubService chatHubService = ChatHubService();

  final Set<String> onlineUsers = {};

  @override
  void initState() {
    // ===================================================== Chat Hsistory API Call =====================================================
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<GroupProvider>(
        context,
        listen: false,
      ).fetchGroupChatHistory(context: context, groupId: widget.groupId);
    });

    // ===================================================== Pagination =====================================================
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 50) {
        final groupChatProvider = Provider.of<GroupProvider>(
          context,
          listen: false,
        );
        if (groupChatProvider.hasMore && !groupChatProvider.isFetchingMore) {
          groupChatProvider.fetchGroupChatHistory(
            context: context,
            groupId: widget.groupId,
            pageNumber: groupChatProvider.currentPage + 1,
            isLoadMore: true,
          );
        }
      }
    });

    chatHubService.hubConnection.off('ReceiveGroupMessage');
    chatHubService.hubConnection.off('ReceiveMessageGroupChatMedia');
    chatHubService.hubConnection.off('MessageSentConfirmationGroupChatMedia');
    chatHubService.hubConnection.off('GroupMessageSentConfirmation');
    chatHubService.hubConnection.off('UserTyping');
    chatHubService.hubConnection.off('UserOnlineStatusChanged');

    // ===================================================== Hub Receive Group Message =====================================================
    chatHubService.hubConnection.on('ReceiveGroupMessage', (arguments) {
      if (arguments == null || arguments.isEmpty) return;

      final data = arguments[0] as Map<String, dynamic>;

      final fromUserId = data["fromUserId"];
      final message = data["message"];
      final sentAt = data["sentAt"];
      final mediaUrl = data["mediaUrl"];
      final userName = data["userName"];

      if (fromUserId == null || message == null) return;
      final provider = Provider.of<GroupProvider>(context, listen: false);
      if (mounted)
        setState(() {
          provider.getGroupChatHistoryList.insert(
            0,
            GroupMessages(
              userName: userName,
              groupId: userId,
              fromUserId: fromUserId,
              message: message,
              sentAt: sentAt,
              mediaUrl: mediaUrl,
            ),
          );
        });

      log('ReceiveGroupMessage Success and Summary call sucess');
      _scrollController.animateTo(
        0.0,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });

    // ===================================================== Hub Receive Message Group Chat Media =====================================================
    chatHubService.hubConnection.on('ReceiveMessageGroupChatMedia', (
      arguments,
    ) {
      if (arguments == null || arguments.isEmpty) return;

      final data = arguments[0] as Map<String, dynamic>;

      final fromUserId = data["fromUserId"];
      final message = data["message"];
      final sentAt = data["sentAt"];
      final mediaUrl = data["mediaUrl"];
      final userName = arguments[1] as String;

      if (fromUserId == null || message == null) return;
      final provider = Provider.of<GroupProvider>(context, listen: false);
      if (mounted)
        setState(() {
          provider.getGroupChatHistoryList.insert(
            0,
            GroupMessages(
              userName: userName,
              groupId: userId,
              fromUserId: fromUserId,
              message: message,
              sentAt: sentAt,
              mediaUrl: mediaUrl,
            ),
          );
        });

      log('ReceiveMessageGroupChatMedia Success and Summary call sucess');
      _scrollController.animateTo(
        0.0,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });

    super.initState();
  }

  // ===================================================== Hub Send Message =====================================================
  Future<void> sendGroupMessage(String message) async {
    try {
      if (chatHubService.hubConnection.state != HubConnectionState.Connected) {
        log('SignalR not connected. Trying to reconnect...');
        await chatHubService.hubConnection.start();
      }

      await chatHubService.hubConnection.invoke(
        'SendGroupMessage',
        args: [widget.groupId, message],
      );

      // final provider = Provider.of<GroupProvider>(context, listen: false);
      // provider.getGroupChatHistoryList.insert(
      //   0,
      //   GroupMessages(
      //     groupId: widget.groupId,
      //     fromUserId: userId,
      //     message: message,
      //     sentAt: DateTime.now().toUtc().toString(),
      //   ),
      // );

      log('SendGroupMessage Success: ${_messageController.text}');
      _messageController.clear();
      _scrollController.animateTo(
        0.0,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
      if (mounted) setState(() {});
    } catch (e) {
      log('SendGroupMessage error: $e');
    }
  }

  // ===================================================== Hub Edit Delete Message =====================================================
  Future<void> editMessage(String messageId, String newText) async {
    try {
      await chatHubService.hubConnection.invoke(
        'EditMessage',
        args: [messageId, newText],
      );

      // Update local state via provider
      final provider = Provider.of<GroupProvider>(context, listen: false);
      provider.editLocalMessage(messageId, newText);
    } catch (e) {
      log('EditMessage error: $e');
    }
  }

  Future<void> deleteMessage(String messageId) async {
    try {
      await chatHubService.hubConnection.invoke(
        'DeleteMessage',
        args: [messageId],
      );

      // Update local state via provider
      final provider = Provider.of<GroupProvider>(context, listen: false);
      provider.deleteLocalMessage(messageId);
    } catch (e) {
      log('DeleteMessage error: $e');
    }
  }

  Future<bool> _handleBack() async {
    await Provider.of<GroupProvider>(
      context,
      listen: false,
    ).fetchGroupChatHistory(groupId: widget.groupId, context: context);

    Navigator.pop(context, true);

    return false;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _handleBack,
      child: Scaffold(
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
                await Provider.of<GroupProvider>(
                  context,
                  listen: false,
                ).fetchGroupChatHistory(
                  context: context,
                  groupId: widget.groupId,
                );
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
                        : Image.network(widget.image!),
                  ),
                ),
                SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.name, style: TextStyle(color: Colors.white)),
                    if (isTyping || onlineUsers.contains(widget.groupId))
                      Text(
                        isTyping
                            ? "typing..."
                            : onlineUsers.contains(widget.groupId)
                            ? "online"
                            : "",
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        body: Column(
          children: [
            Expanded(child: _buildMessageList()),
            WhatsAppInputBar(
              controller: _messageController,
              toUserId: "",
              groupId: widget.groupId,
              onChanged: (text) {
                if (text.isNotEmpty) {
                  chatHubService.hubConnection.invoke(
                    'Typing',
                    args: [widget.groupId],
                  );
                }
              },
              onSend: () => sendGroupMessage(_messageController.text),
            ),
            SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageList() {
    return Consumer<GroupProvider>(
      builder: (context, groupChatHistoryProvider, _) {
        final messages = groupChatHistoryProvider.getGroupChatHistoryList;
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
                      msg.mediaUrl!.isEmpty
                          ? showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: Text("Edit or Delete"),
                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      deleteMessage(msg.id!);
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
                                          TextEditingController
                                          _editController =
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
                                                  editMessage(
                                                    msg.id!,
                                                    _editController.text,
                                                  );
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
                            )
                          : showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: Text("Delete"),
                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      deleteMessage(msg.id!);
                                      Navigator.pop(context);
                                    },
                                    child: Text("Delete"),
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
                      if (!isCurrentUser)
                        Text(
                          "${msg.userName}",
                          style: TextStyle(
                            fontSize: 11,
                            color: isCurrentUser
                                ? AppColor.white
                                : AppColor.black,
                          ),
                        ),
                      (msg.mediaUrl != null && msg.mediaUrl!.isNotEmpty) &&
                              (msg.mediaUrl!.contains(".png") ||
                                  msg.mediaUrl!.contains(".jpg") ||
                                  msg.mediaUrl!.contains(".jpeg"))
                          ? InkWell(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ImagePreviewScreen(
                                      imageUrl: msg.mediaUrl!,
                                    ),
                                  ),
                                );
                              },
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.network(
                                  msg.mediaUrl ?? "",
                                  width: 200,
                                  height: 200,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Icon(
                                    Icons.broken_image,
                                    size: 200,
                                    color: isCurrentUser
                                        ? AppColor.white
                                        : AppColor.black,
                                  ),
                                ),
                              ),
                            )
                          : (msg.mediaUrl != null &&
                                    msg.mediaUrl!.isNotEmpty) &&
                                (msg.mediaUrl!.contains(".pdf") ||
                                    msg.mediaUrl!.contains(".doc") ||
                                    msg.mediaUrl!.contains(".docx") ||
                                    msg.mediaUrl!.contains(".xls") ||
                                    msg.mediaUrl!.contains(".xlsx"))
                          ? InkWell(
                              onTap: () => openDocumentFromUrl(msg.mediaUrl!),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.insert_drive_file,
                                    color: isCurrentUser
                                        ? Colors.white
                                        : Colors.black,
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      msg.mediaUrl?.split('-').last ??
                                          'Document',
                                      style: TextStyle(
                                        color: isCurrentUser
                                            ? Colors.white
                                            : Colors.black,
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : Text(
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

  Future<void> openDocumentFromUrl(String url) async {
    try {
      // Temporary directory
      final dir = await getTemporaryDirectory();
      final fileName = url.split('/').last;
      final savePath = "${dir.path}/$fileName";

      // Download with http
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final file = File(savePath);
        await file.writeAsBytes(response.bodyBytes);

        // Open file
        final result = await OpenFilex.open(savePath);
        print("📂 OpenFilex result: ${result.message}");
      } else {
        print("❌ Download failed: ${response.statusCode}");
      }
    } catch (e) {
      print("❌ Error opening document: $e");
    }
  }
}
