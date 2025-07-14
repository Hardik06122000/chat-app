import 'dart:async';
import 'dart:developer';

import 'package:chat_app/app/core/constants/app_color.dart';
import 'package:chat_app/app/core/constants/app_variable.dart';
import 'package:chat_app/app/modules/user/models/get_chat_history_response_model.dart';
import 'package:chat_app/app/modules/user/provider/chat_history_provider.dart';
import 'package:chat_app/app/modules/user/services/signalR_services.dart';
import 'package:chat_app/app/widgets/whatsapp_textfiled.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:signalr_netcore/signalr_client.dart';

class ChatDetailsScreen extends StatefulWidget {
  final String? image;
  final String name;
  final String toUserId;

  const ChatDetailsScreen({
    super.key,
    this.image,
    required this.name,
    required this.toUserId,
  });

  @override
  State<ChatDetailsScreen> createState() => _ChatDetailsScreenState();
}

class _ChatDetailsScreenState extends State<ChatDetailsScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  ChatHubService chatHubService = ChatHubService();

  bool isTyping = false;
  Timer? _typingTimer;

  final Set<String> onlineUsers = {};

  @override
  void initState() {
    // ===================================================== Chat Hsistory API Call =====================================================
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.toUserId.isNotEmpty) {
        Provider.of<ChatHistoryProvider>(
          context,
          listen: false,
        ).fetchChatHistory(context: context, toUserId: widget.toUserId);
      }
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
            toUserId: widget.toUserId,
            pageNumber: chatProvider.currentPage + 1,
            isLoadMore: true,
          );
        }
      }
    });

    // ===================================================== Hub Services Off =====================================================
    chatHubService.hubConnection.off('ReceiveMessage');
    chatHubService.hubConnection.off('UserTyping');
    chatHubService.hubConnection.off('UserOnlineStatusChanged');

    // ===================================================== Hub Receive Message =====================================================
    chatHubService.hubConnection.on('ReceiveMessage', (arguments) {
      final fromUserId = arguments?[0];
      final message = arguments?[1];

      if (fromUserId == null || message == null) return;
      final provider = Provider.of<ChatHistoryProvider>(context, listen: false);

      setState(() {
        provider.getChatHistoryList.insert(
          0,
          Messages(
            toUserId: userId,
            fromUserId: fromUserId.toString(),
            message: message.toString(),
            sentAt: DateTime.now().toIso8601String(),
          ),
        );
      });

      log('ReceiveMessage Success and Summary call sucess');
      _scrollController.animateTo(
        0.0,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });

    // ===================================================== Hub Typing =====================================================
    chatHubService.hubConnection.on('UserTyping', (arguments) {
      final fromUserId = arguments?[0];
      if (fromUserId == widget.toUserId) {
        setState(() {
          isTyping = true;
        });

        // Reset typing after timeout
        _typingTimer?.cancel();
        _typingTimer = Timer(Duration(seconds: 2), () {
          setState(() {
            isTyping = false;
          });
        });
      }
    });

    // ===================================================== Hub Online - Offline =====================================================
    chatHubService.hubConnection.on("UserOnlineStatusChanged", (args) {
      final userId = args?[0] as String;
      final isOnline = args?[1] as bool;

      if (isOnline) {
        onlineUsers.add(userId);
      } else {
        onlineUsers.remove(userId);
      }
    });

    super.initState();
  }

  // ===================================================== Hub Send Message =====================================================
  Future<void> sendMessage(String toUserId, String message) async {
    try {
      if (chatHubService.hubConnection.state != HubConnectionState.Connected) {
        log('SignalR not connected. Trying to reconnect...');
        await chatHubService.hubConnection.start();
      }

      await chatHubService.hubConnection.invoke(
        'SendMessage',
        args: [toUserId, message],
      );

      final provider = Provider.of<ChatHistoryProvider>(context, listen: false);
      provider.getChatHistoryList.insert(
        0,
        Messages(
          toUserId: toUserId,
          fromUserId: userId,
          message: message,
          sentAt: DateTime.now().toIso8601String(),
        ),
      );

      log('SendMessage Success: ${_messageController.text}');
      _messageController.clear();
      _scrollController.animateTo(
        0.0,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
      setState(() {});
    } catch (e) {
      log('SendMessage error: $e');
    }
  }

  // ===================================================== Hub Delete Message =====================================================
  Future<void> deleteMessage(String messageId) async {
    await chatHubService.hubConnection.invoke(
      'DeleteMessage',
      args: [messageId],
    );
  }

  // ===================================================== Hub Edit Message =====================================================
  Future<void> editMessage(String messageId, String newText) async {
    await chatHubService.hubConnection.invoke(
      'EditMessage',
      args: [messageId, newText],
    );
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
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.name, style: TextStyle(color: Colors.white)),
                if (isTyping || onlineUsers.contains(widget.toUserId))
                  Text(
                    isTyping
                        ? "typing..."
                        : onlineUsers.contains(widget.toUserId)
                        ? "online"
                        : "",
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(child: _buildMessageList()),
          WhatsAppInputBar(
            controller: _messageController,
            onChanged: (text) {
              if (text.isNotEmpty) {
                chatHubService.hubConnection.invoke(
                  'Typing',
                  args: [widget.toUserId],
                );
              }
            },
            onSend: () => sendMessage(widget.toUserId, _messageController.text),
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
              onLongPress: () {
                showDialog(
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
                              TextEditingController _editController =
                                  TextEditingController(text: msg.message);
                              return AlertDialog(
                                title: Text("Edit Message"),
                                content: TextField(controller: _editController),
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
