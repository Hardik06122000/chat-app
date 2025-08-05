import 'package:chat_app/app/core/constants/app_color.dart';
import 'package:chat_app/app/modules/user/services/signalR_services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'dart:async';

enum CallState { calling, incoming, connected }

// ignore: must_be_immutable
class VoiceCallScreen extends StatefulWidget {
  final String userName;
  String? toUserId;
  final String userImage;
  final MediaStream? localStream;
  final CallState initialState;
  final VoidCallback onEndCall;
  final VoidCallback onAnswerCall;

  VoiceCallScreen({
    super.key,
    required this.userName,
    this.toUserId,
    required this.userImage,
    required this.localStream,
    required this.initialState,
    required this.onEndCall,
    required this.onAnswerCall,
  });

  @override
  State<VoiceCallScreen> createState() => _VoiceCallScreenState();
}

class _VoiceCallScreenState extends State<VoiceCallScreen> {
  CallState _callState = CallState.calling;
  Timer? _timer;
  int _seconds = 0;
  bool isMuted = false;
  bool isSpeakerOn = false;

  ChatHubService chatHubService = ChatHubService();

  @override
  void initState() {
    _callState = widget.initialState;

    if (_callState == CallState.connected) {
      isSpeakerOn = true;
      Helper.setSpeakerphoneOn(true);
      _startTimer();
    }

    super.initState();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      setState(() {
        _seconds++;
      });
    });
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  void _toggleMute() {
    final audioTrack = widget.localStream?.getAudioTracks().firstWhere(
      (track) => track.kind == 'audio',
    );

    if (audioTrack != null) {
      setState(() {
        isMuted = !isMuted;
        audioTrack.enabled = !isMuted;
      });
    }
  }

  void _toggleSpeaker() async {
    setState(() {
      isSpeakerOn = !isSpeakerOn;
    });

    await Helper.setSpeakerphoneOn(isSpeakerOn);
  }

  void _answerCall() async {
    setState(() {
      _callState = CallState.connected;
      isSpeakerOn = true;
    });
    await Helper.setSpeakerphoneOn(true);
    _startTimer();
    widget.onAnswerCall();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColor.primaryColor,
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(height: 100),
                CircleAvatar(
                  radius: 70,
                  backgroundImage: widget.userImage.isNotEmpty
                      ? AssetImage(widget.userImage) as ImageProvider
                      : null,
                  child: widget.userImage.isEmpty
                      ? Text(
                          widget.userName[0].toUpperCase(),
                          style: TextStyle(fontSize: 40, color: Colors.white),
                        )
                      : null,
                ),
                SizedBox(height: 16),
                Text(
                  widget.userName,
                  style: TextStyle(color: Colors.white, fontSize: 22),
                ),
                SizedBox(height: 8),
                Text(
                  _callState == CallState.calling
                      ? "Calling..."
                      : _callState == CallState.incoming
                      ? "Incoming Call"
                      : _formatTime(_seconds),
                  style: TextStyle(color: Colors.white60),
                ),
                // _buildCallStatus(),
                Spacer(),
                if (_callState == CallState.connected)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _callButton(
                        icon: isMuted ? Icons.mic_off : Icons.mic,
                        label: isMuted ? "Unmute" : "Mute",
                        onPressed: _toggleMute,
                      ),
                      Column(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: Colors.red,
                            child: IconButton(
                              icon: Icon(Icons.call_end, color: Colors.white),
                              onPressed: widget.onEndCall,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text("End", style: TextStyle(color: Colors.white70)),
                        ],
                      ),
                      _callButton(
                        icon: Icons.volume_up,
                        label: isSpeakerOn ? "Earpiece" : "Speaker",
                        onPressed: _toggleSpeaker,
                      ),
                    ],
                  )
                else if (_callState == CallState.incoming)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _callButton(
                        icon: Icons.call_end,
                        label: "Reject",
                        color: Colors.red,
                        onPressed: widget.onEndCall,
                      ),
                      _callButton(
                        icon: Icons.call,
                        label: "Accept",
                        color: Colors.green,
                        onPressed: _answerCall,
                      ),
                    ],
                  )
                else // CallState.calling
                  Center(
                    child: _callButton(
                      icon: Icons.call_end,
                      label: "End",
                      color: Colors.red,
                      onPressed: () async {
                        await chatHubService.hubConnection.invoke(
                          'EndCall',
                          args: [widget.toUserId!],
                        );
                        Navigator.pop(context);
                      },
                    ),
                  ),
                // _buildBottomButtons(),
                SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _callButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    Color? color,
  }) {
    return Column(
      children: [
        CircleAvatar(
          radius: 30,
          backgroundColor: color,
          child: IconButton(
            icon: Icon(icon, color: AppColor.primaryColor),
            onPressed: onPressed,
          ),
        ),
        SizedBox(height: 8),
        Text(label, style: TextStyle(color: Colors.white70)),
      ],
    );
  }
}

// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:flutter_webrtc/flutter_webrtc.dart';
// import 'package:chat_app/app/modules/user/services/signalR_services.dart';

// enum CallState { calling, incoming, connected }

// class VoiceCallScreen extends StatefulWidget {
//   final String userName;
//   final String userImage;
//   final String toUserId;
//   final CallState initialState;
//   final MediaStream? localStream;

//   const VoiceCallScreen({
//     super.key,
//     required this.userName,
//     required this.toUserId,
//     required this.userImage,
//     required this.initialState,
//     required this.localStream,
//   });

//   @override
//   State<VoiceCallScreen> createState() => _VoiceCallScreenState();
// }

// class _VoiceCallScreenState extends State<VoiceCallScreen> {
//   CallState _callState = CallState.calling;
//   Timer? _timer;
//   int _seconds = 0;
//   bool isMuted = false;
//   bool isSpeakerOn = true;
//   final ChatHubService chatHubService = ChatHubService();

//   @override
//   void initState() {
//     super.initState();
//     _callState = widget.initialState;
//     Helper.setSpeakerphoneOn(true);

//     if (_callState == CallState.connected) {
//       _startTimer();
//     }

//     chatHubService.hubConnection.on('CallEnded', (_) {
//       Navigator.pop(context);
//     });
//   }

//   @override
//   void dispose() {
//     _timer?.cancel();
//     chatHubService.hubConnection.off('CallEnded');
//     super.dispose();
//   }

//   void _startTimer() {
//     _timer = Timer.periodic(Duration(seconds: 1), (timer) {
//       setState(() => _seconds++);
//     });
//   }

//   void _endCall() async {
//     await chatHubService.hubConnection.invoke(
//       'EndCall',
//       args: [widget.toUserId],
//     );
//     Navigator.pop(context);
//   }

//   void _answerCall() async {
//     setState(() => _callState = CallState.connected);
//     Helper.setSpeakerphoneOn(true);
//     _startTimer();
//   }

//   void _toggleMute() {
//     final audioTrack = widget.localStream?.getAudioTracks().firstWhere(
//       (track) => track.kind == 'audio',
//     );

//     if (audioTrack != null) {
//       setState(() {
//         isMuted = !isMuted;
//         audioTrack.enabled = !isMuted;
//       });
//     }
//   }

//   void _toggleSpeaker() async {
//     setState(() => isSpeakerOn = !isSpeakerOn);
//     await Helper.setSpeakerphoneOn(isSpeakerOn);
//   }

//   String _formatTime(int seconds) {
//     final minutes = seconds ~/ 60;
//     final secs = seconds % 60;
//     return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
//   }

//   Widget _buildCallControls() {
//     if (_callState == CallState.connected) {
//       return Row(
//         mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//         children: [
//           _iconButton(Icons.mic, isMuted ? 'Unmute' : 'Mute', _toggleMute),
//           _iconButton(Icons.call_end, 'End', _endCall, bgColor: Colors.red),
//           _iconButton(
//             Icons.volume_up,
//             isSpeakerOn ? 'Earpiece' : 'Speaker',
//             _toggleSpeaker,
//           ),
//         ],
//       );
//     } else if (_callState == CallState.incoming) {
//       return Row(
//         mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//         children: [
//           _iconButton(Icons.call_end, 'Reject', _endCall, bgColor: Colors.red),
//           _iconButton(Icons.call, 'Accept', _answerCall, bgColor: Colors.green),
//         ],
//       );
//     } else {
//       return Center(
//         child: _iconButton(
//           Icons.call_end,
//           'End',
//           _endCall,
//           bgColor: Colors.red,
//         ),
//       );
//     }
//   }

//   Widget _iconButton(
//     IconData icon,
//     String label,
//     VoidCallback onPressed, {
//     Color? bgColor,
//   }) {
//     return Column(
//       children: [
//         CircleAvatar(
//           backgroundColor: bgColor ?? Colors.white,
//           radius: 30,
//           child: IconButton(
//             icon: Icon(icon, color: Colors.black),
//             onPressed: onPressed,
//           ),
//         ),
//         SizedBox(height: 6),
//         Text(label, style: TextStyle(color: Colors.white)),
//       ],
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.black,
//       body: SafeArea(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Spacer(),
//             CircleAvatar(
//               radius: 60,
//               backgroundImage: widget.userImage.isNotEmpty
//                   ? AssetImage(widget.userImage) as ImageProvider
//                   : null,
//               child: widget.userImage.isEmpty
//                   ? Text(
//                       widget.userName[0].toUpperCase(),
//                       style: TextStyle(fontSize: 40, color: Colors.white),
//                     )
//                   : null,
//             ),
//             SizedBox(height: 16),
//             Text(
//               widget.userName,
//               style: TextStyle(color: Colors.white, fontSize: 22),
//             ),
//             SizedBox(height: 8),
//             Text(
//               _callState == CallState.calling
//                   ? 'Calling...'
//                   : _callState == CallState.incoming
//                   ? 'Incoming Call'
//                   : _formatTime(_seconds),
//               style: TextStyle(color: Colors.white70),
//             ),
//             Spacer(),
//             _buildCallControls(),
//             SizedBox(height: 30),
//           ],
//         ),
//       ),
//     );
//   }
// }
