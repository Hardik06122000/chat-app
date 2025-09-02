import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:chat_app/app/core/constants/app_color.dart';
import 'package:chat_app/app/core/constants/app_variable.dart';
import 'package:chat_app/app/core/constants/disappear_time.dart';
import 'package:chat_app/app/modules/user/models/get_user_chat_history_response_model.dart';
import 'package:chat_app/app/modules/user/provider/chat_history_provider.dart';
import 'package:chat_app/app/modules/user/services/signalR_services.dart';
import 'package:chat_app/app/modules/user/views/chat/disappearing_messages_screen.dart';
import 'package:chat_app/app/modules/user/views/chat/voice_call_screen.dart';
import 'package:chat_app/app/widgets/coomon_image_priview.dart';
import 'package:chat_app/app/widgets/whatsapp_textfiled.dart';
import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:signalr_netcore/signalr_client.dart';
import 'package:http/http.dart' as http;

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
  // Call Variable
  RTCPeerConnection? _peerConnection;
  MediaStream? _localStream;
  RTCVideoRenderer _remoteRenderer = RTCVideoRenderer();
  RTCVideoRenderer _localRenderer = RTCVideoRenderer();

  String? _pendingOffer;

  // Variable
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // Chat Variable
  ChatHubService chatHubService = ChatHubService();
  DisappearTime selectedDisappearTime = DisappearTime.none;

  bool isTyping = false;
  bool _isCallEnded = false;
  Timer? _typingTimer;

  final Set<String> onlineUsers = {};

  @override
  void initState() {
    _initRenderers();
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
    chatHubService.hubConnection.off('ReceiveMessageMedia');
    chatHubService.hubConnection.off('UserTyping');
    chatHubService.hubConnection.off('UserOnlineStatusChanged');

    // ===================================================== Hub Receive Message =====================================================
    chatHubService.hubConnection.on('ReceiveMessage', (arguments) {
      if (arguments == null || arguments.isEmpty) return;

      final data = arguments[0] as Map<String, dynamic>;

      final fromUserId = data["fromUserId"];
      final toUserId = data["toUserId"];
      final message = data["message"];
      final sentAt = data["sentAt"];
      final mediaUrl = data["mediaUrl"];

      if (fromUserId == null || message == null) return;
      final provider = Provider.of<ChatHistoryProvider>(context, listen: false);

      if (mounted)
        setState(() {
          provider.getChatHistoryList.insert(
            0,
            Messages(
              toUserId: toUserId,
              fromUserId: fromUserId,
              message: message,
              sentAt: sentAt,
              mediaUrl: mediaUrl,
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

    // ===================================================== Hub Receive Message Chat Media =====================================================
    chatHubService.hubConnection.on('ReceiveMessageMedia', (arguments) {
      if (arguments == null || arguments.isEmpty) return;

      final data = arguments[0] as Map<String, dynamic>;

      final chatId = data["id"];
      final fromUserId = data["fromUserId"];
      final message = data["message"];
      final sentAt = data["sentAt"];
      final mediaUrl = data["mediaUrl"];

      if (fromUserId == null || message == null) return;
      final provider = Provider.of<ChatHistoryProvider>(context, listen: false);
      if (mounted)
        setState(() {
          provider.getChatHistoryList.insert(
            0,
            Messages(
              id: chatId,
              toUserId: widget.toUserId,
              fromUserId: fromUserId,
              message: message,
              sentAt: sentAt,
              mediaUrl: mediaUrl,
            ),
          );
        });

      log('ReceiveMessageMedia Success and Summary call sucess');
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
        if (mounted)
          setState(() {
            isTyping = true;
          });

        // Reset typing after timeout
        _typingTimer?.cancel();
        _typingTimer = Timer(Duration(seconds: 2), () {
          if (mounted)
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

    // ===================================================== Hub Call =====================================================
    chatHubService.hubConnection.on('IncomingCall', (args) {
      final fromUserId = args?[0];
      log("📞 IncomingCall args: $fromUserId");
      if (fromUserId == widget.toUserId) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => VoiceCallScreen(
              userName: widget.name,
              userImage: "", // You might want to pass the actual caller's image
              localStream: _localStream,
              initialState:
                  CallState.incoming, // Initial state for the receiver
              onEndCall: _endCall, // This will handle rejection and ending
              onAnswerCall: () async {
                if (_pendingOffer == null)
                  return; // Ensure an offer was received

                await _createPeerConnection(); // Create PC if not already done
                _localStream = await navigator.mediaDevices.getUserMedia({
                  'audio': true,
                  'video': false,
                });
                _localStream!.getTracks().forEach((track) {
                  _peerConnection?.addTrack(track, _localStream!);
                });

                final offerMap = jsonDecode(_pendingOffer!);
                final offer = RTCSessionDescription(
                  offerMap['sdp'],
                  offerMap['type'],
                );
                await _peerConnection?.setRemoteDescription(offer);

                final answer = await _peerConnection?.createAnswer();
                await _peerConnection?.setLocalDescription(answer!);

                await chatHubService.hubConnection.invoke(
                  'SendAnswer',
                  args: [widget.toUserId, jsonEncode(answer?.toMap())],
                );
                log("📞 SendAnswer: ${widget.toUserId} after accept from UI");
                _pendingOffer = null; // Clear pending offer
              },
            ),
          ),
        ).then((value) {
          _initRenderers();
          _createPeerConnection();
        });
      }
    });

    // chatHubService.hubConnection.on('ReceiveOffer', (args) async {
    //   final offerStr = args?[1];
    //   _pendingOffer = args?[1].toString(); // Store the offer
    //   log("📞 ReceiveOffer args: $offerStr");
    // });

    // In _ChatDetailsScreenState (Receiver's side)
    chatHubService.hubConnection.on('ReceiveOffer', (args) async {
      final fromUserId = args?[0];
      final offerStr = args?[1];
      log("📞 ReceiveOffer args: $fromUserId, $offerStr");

      if (_peerConnection == null) {
        await _createPeerConnection();
      }

      final offerMap = jsonDecode(offerStr.toString());
      final offer = RTCSessionDescription(offerMap['sdp'], offerMap['type']);

      await _peerConnection?.setRemoteDescription(offer);
      log("📞 Remote Description set for incoming offer");

      // Show Incoming Call screen
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => VoiceCallScreen(
            userName: widget.name,
            userImage: "", // Optional
            localStream: null,
            initialState: CallState.incoming,
            onEndCall: _endCall,
            onAnswerCall: () async {
              // Get mic permission + local stream
              if (_localStream == null) {
                _localStream = await navigator.mediaDevices.getUserMedia({
                  'audio': true,
                  'video': false,
                });
                _localStream!.getTracks().forEach((track) {
                  _peerConnection?.addTrack(track, _localStream!);
                });
              }

              final answer = await _peerConnection?.createAnswer();
              await _peerConnection?.setLocalDescription(answer!);

              await chatHubService.hubConnection.invoke(
                'SendAnswer',
                args: [widget.toUserId, jsonEncode(answer?.toMap())],
              );
              log("📞 SendAnswer to ${widget.toUserId}");

              // ✅ Replace Incoming screen with Connected screen
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => VoiceCallScreen(
                    userName: widget.name,
                    userImage: "",
                    localStream: _localStream,
                    initialState: CallState.connected,
                    onEndCall: _endCall,
                    onAnswerCall: () {},
                  ),
                ),
              );
            },
          ),
        ),
      );
    });

    chatHubService.hubConnection.on('ReceiveAnswer', (args) async {
      final answerStr = args?[1];
      log("📞 ReceiveAnswer args: $answerStr");
      final answer = RTCSessionDescription(
        jsonDecode(answerStr.toString())['sdp'],
        jsonDecode(answerStr.toString())['type'],
      );
      await _peerConnection?.setRemoteDescription(answer);
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => VoiceCallScreen(
            userName: widget.name, // The person they are calling
            userImage: widget.image ?? '',
            localStream: _localStream,
            initialState:
                CallState.connected, // THIS IS THE KEY CHANGE FOR THE CALLER
            onEndCall: _endCall,
            onAnswerCall:
                () {}, // Caller does not "answer" after receiving an answer.
          ),
        ),
      ).then((value) {
        _initRenderers();
        _createPeerConnection();
      });
    });

    chatHubService.hubConnection.on('ReceiveIceCandidate', (args) async {
      final candidateStr = args?[1];
      log("📞 ReceiveIceCandidate args: $candidateStr");
      final candidate = RTCIceCandidate(
        jsonDecode(candidateStr.toString())['candidate'],
        jsonDecode(candidateStr.toString())['sdpMid'],
        jsonDecode(candidateStr.toString())['sdpMLineIndex'],
      );
      await _peerConnection?.addCandidate(candidate);
    });

    chatHubService.hubConnection.on('CallEnded', (args) {
      _endCall();
      log("📞 Call Ended");
    });

    chatHubService.hubConnection.on("DisappearingSettingChanged", (args) async {
      await handleDisappearSettingChanged(args);
    });

    super.initState();
  }

  @override
  void dispose() {
    _remoteRenderer.dispose();
    _localRenderer.dispose();
    _localStream?.dispose();
    _peerConnection?.dispose();
    chatHubService.hubConnection.off("DisappearingSettingChanged");
    super.dispose();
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
          sentAt: DateTime.now().toUtc().toString(),
        ),
      );

      log('SendMessage Success: ${_messageController.text}');
      _messageController.clear();
      _scrollController.animateTo(
        0.0,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
      if (mounted) setState(() {});
    } catch (e) {
      log('SendMessage error: $e');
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
      final provider = Provider.of<ChatHistoryProvider>(context, listen: false);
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
      final provider = Provider.of<ChatHistoryProvider>(context, listen: false);
      provider.deleteLocalMessage(messageId);
    } catch (e) {
      log('DeleteMessage error: $e');
    }
  }

  Future<void> handleDisappearSettingChanged(arguments) async {
    if (arguments == null || arguments.isEmpty) return;

    final data = arguments[0] as Map<String, dynamic>;
    final int expiryType = data["ExpiryType"];

    final DisappearTime newTime = DisappearTime.values[expiryType];

    // Optional: update state, call API, or show message
    Provider.of<ChatHistoryProvider>(
      context,
      listen: false,
    ).fetchChatHistory(toUserId: widget.toUserId, context: context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Disappearing message changed to ${newTime.label}"),
      ),
    );
  }

  // ===================================================== Hub Call =====================================================
  Future<void> _initRenderers() async {
    await _remoteRenderer.initialize();
    await _localRenderer.initialize();
  }

  Future<void> _startCall() async {
    await _createPeerConnection();
    _localStream = await navigator.mediaDevices.getUserMedia({
      'audio': true,
      'video': false,
    });

    _localStream!.getTracks().forEach((track) {
      _peerConnection?.addTrack(track, _localStream!);
    });

    final offer = await _peerConnection?.createOffer();
    await _peerConnection?.setLocalDescription(offer!);

    await chatHubService.hubConnection.invoke(
      'StartCall',
      args: [widget.toUserId],
    );
    log("📞 Start Call");

    // This is the crucial navigation for the calling side
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VoiceCallScreen(
          userName: widget.name,
          toUserId: widget.toUserId,
          userImage: widget.image ?? '',
          initialState: CallState.calling, // Initial state for the caller
          localStream: _localStream,
          onEndCall: _endCall,
          onAnswerCall: () {},
        ),
      ),
    );

    if (result == true) {
      _remoteRenderer.dispose();
      _localRenderer.dispose();
      _localStream?.dispose();
      _peerConnection?.dispose();

      Future.delayed(Duration(seconds: 2)).then((value) {
        _initRenderers();
        _createPeerConnection();
      });
    }

    await chatHubService.hubConnection.invoke(
      'SendOffer',
      args: [widget.toUserId, jsonEncode(offer?.toMap())],
    );
  }

  Future<void> _createPeerConnection() async {
    final config = {
      'iceServers': [
        {'urls': 'stun:stun.l.google.com:19302'},
      ],
    };
    _peerConnection = await createPeerConnection(config);

    _peerConnection?.onIceCandidate = (candidate) {
      chatHubService.hubConnection.invoke(
        'SendIceCandidate',
        args: [widget.toUserId, jsonEncode(candidate.toMap())],
      );
    };

    _peerConnection?.onTrack = (event) {
      if (event.track.kind == 'video') {
        _remoteRenderer.srcObject = event.streams.first;
      }
    };
  }

  Future<void> _endCall({bool sendSignal = true}) async {
    if (_isCallEnded) return;
    _isCallEnded = true;

    if (sendSignal) {
      await chatHubService.hubConnection.invoke(
        'EndCall',
        args: [widget.toUserId],
      );
    }

    try {
      await _peerConnection?.close();
      await _peerConnection?.dispose();
    } catch (_) {}

    _remoteRenderer.srcObject = null;
    await _localStream?.dispose();
    _localStream = null;

    // ✅ Pop only the VoiceCallScreen
    if (mounted && Navigator.canPop(context)) {
      Navigator.pop(context);
    }
    _initRenderers();
    _createPeerConnection();
  }

  Future<bool> _handleBack() async {
    await Provider.of<ChatHistoryProvider>(
      context,
      listen: false,
    ).fetchChatHistory(toUserId: widget.toUserId, context: context);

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
          actions: [
            IconButton(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DisappearingMessagesScreen(
                      selectedTime: selectedDisappearTime,
                      toUserId: widget.toUserId,
                      onSelected: (newTime) {
                        if (mounted)
                          setState(() {
                            selectedDisappearTime = newTime;
                          });
                      },
                    ),
                  ),
                );
                if (result == true) {
                  await Provider.of<ChatHistoryProvider>(
                    context,
                    listen: false,
                  ).fetchChatHistory(
                    context: context,
                    toUserId: widget.toUserId,
                  );
                  chatHubService.hubConnection.on(
                    "DisappearingSettingChanged",
                    (args) async {
                      await handleDisappearSettingChanged(args);
                    },
                  );
                }
              },
              icon: Icon(Icons.timer),
            ),
            IconButton(
              icon: Icon(Icons.call, color: Colors.white),
              onPressed: () {
                _startCall();
              },
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(child: _buildMessageList()),
            WhatsAppInputBar(
              controller: _messageController,
              toUserId: widget.toUserId,
              groupId: "",
              onChanged: (text) {
                if (text.isNotEmpty) {
                  chatHubService.hubConnection.invoke(
                    'Typing',
                    args: [widget.toUserId],
                  );
                }
              },
              onSend: () =>
                  sendMessage(widget.toUserId, _messageController.text),
            ),
            SizedBox(height: 10),
          ],
        ),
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
