import 'package:chat_app/app/core/constants/app_variable.dart';
import 'package:chat_app/app/core/services/api_services.dart';
import 'package:signalr_netcore/signalr_client.dart';

class ChatHubService {
  static final ChatHubService _instance = ChatHubService._internal();
  late HubConnection hubConnection;

  factory ChatHubService() {
    return _instance;
  }

  ChatHubService._internal();

  Future<void> connect() async {
    // if (hubConnection != null &&
    //     (hubConnection!.state == HubConnectionState.Connected ||
    //         hubConnection!.state == HubConnectionState.Connecting)) {
    //   await hubConnection!.stop();
    //   print("Previous SignalR connection stopped.");
    // }

    hubConnection = HubConnectionBuilder()
        .withUrl(
          '${URL}chatHub',
          options: HttpConnectionOptions(
            accessTokenFactory: () async => userToken!,
            // skipNegotiation: true,
            // transport: HttpTransportType.WebSockets,
          ),
        )
        .withAutomaticReconnect()
        .build();

    // Register server method listeners
    // _hubConnection!.on('ReceiveMessage', _onReceiveMessage);
    // _hubConnection!.on('MessageRead', _onMessageRead);
    // _hubConnection!.on('MessageEdited', _onMessageEdited);
    // _hubConnection!.on('MessageDeleted', _onMessageDeleted);
    // _hubConnection!.on('UserTyping', _onUserTyping);
    // _hubConnection!.on('UserOnlineStatusChanged', _onUserStatusChanged);
    // try {
    // await _hubConnection!.start();
    // print("SignalR Connected");
    // } catch (e) {
    // print("SignalR Error");
    // }
  }

  // These are callback handlers (you can later pass these as stream events)
  // void _onReceiveMessage(List<Object?>? args) {
  //   print("New message from: ${args?[0]} - Message: ${args?[1]}");
  // }

  // void _onMessageRead(List<Object?>? args) {
  //   print("Message read info: $args");
  // }

  // void _onMessageEdited(List<Object?>? args) {
  //   print("Message edited: $args");
  // }

  // void _onMessageDeleted(List<Object?>? args) {
  //   print("Message deleted: $args");
  // }

  // void _onUserTyping(List<Object?>? args) {
  //   print("User typing: ${args?[0]}");
  // }

  // void _onUserStatusChanged(List<Object?>? args) {
  //   print("User status changed: ${args?[0]} isOnline: ${args?[1]}");
  // }

  // // Send message
  // Future<void> sendMessage(String toUserId, String message) async {
  //   await _hubConnection!.invoke("SendMessage", args: [toUserId, message]);
  // }

  // // Mark as read
  // Future<void> markMessageAsRead(String messageId) async {
  //   await _hubConnection!.invoke("MarkMessageAsRead", args: [messageId]);
  // }

  // // Edit message
  // Future<void> editMessage(String messageId, String newText) async {
  //   await _hubConnection!.invoke("EditMessage", args: [messageId, newText]);
  // }

  // // Delete message
  // Future<void> deleteMessage(String messageId) async {
  //   await _hubConnection!.invoke("DeleteMessage", args: [messageId]);
  // }

  // // Typing notification
  // Future<void> sendTyping(String toUserId) async {
  //   await _hubConnection!.invoke("Typing", args: [toUserId]);
  // }

  // Future<void> disconnect() async {
  //   await _hubConnection!.stop();
  //   print("SignalR Disconnected");
  // }
}
