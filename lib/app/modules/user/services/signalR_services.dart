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
    hubConnection = HubConnectionBuilder()
        .withUrl(
          '${URL}chatHub',
          options: HttpConnectionOptions(
            accessTokenFactory: () async => userToken!,
          ),
        )
        .withAutomaticReconnect()
        .build();
  }
}
