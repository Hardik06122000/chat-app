import 'package:chat_app/app/core/constants/app_color.dart';
import 'package:flutter/material.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/foundation.dart' as foundation;

class WhatsAppInputBar extends StatefulWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  final VoidCallback onVoiceRecord;

  const WhatsAppInputBar({
    super.key,
    required this.controller,
    required this.onSend,
    required this.onVoiceRecord,
  });

  @override
  State<WhatsAppInputBar> createState() => _WhatsAppInputBarState();
}

class _WhatsAppInputBarState extends State<WhatsAppInputBar> {
  bool _showEmojiPicker = false;
  bool _showAttachmentOptions = false;
  final FocusNode _focusNode = FocusNode();

  void _toggleEmojiKeyboard() {
    if (_showEmojiPicker) {
      _focusNode.requestFocus();
    } else {
      _focusNode.unfocus();
    }
    setState(() => _showEmojiPicker = !_showEmojiPicker);
  }

  void _toggleAttachmentOptions() {
    setState(() {
      _showAttachmentOptions = !_showAttachmentOptions;
      _showEmojiPicker = false;
      _focusNode.unfocus();
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  Widget buildAttachmentOptions() {
    final List<Map<String, dynamic>> options = [
      {"icon": Icons.camera_alt, "label": "Camera"},
      {"icon": Icons.mic, "label": "Record"},
      {"icon": Icons.contacts, "label": "Contact"},
      {"icon": Icons.photo, "label": "Gallery"},
      {"icon": Icons.location_on, "label": "Location"},
      {"icon": Icons.insert_drive_file, "label": "Document"},
    ];

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColor.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 80,
        runSpacing: 20,
        children: options.map((item) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                backgroundColor: AppColor.primaryColor,
                radius: 28,
                child: IconButton(
                  icon: Icon(item["icon"], size: 26, color: AppColor.white),
                  onPressed: () {
                    print("Clicked: ${item["label"]}");
                    setState(() => _showAttachmentOptions = false);
                  },
                ),
              ),
              const SizedBox(height: 6),
              Text(item["label"], style: const TextStyle(fontSize: 13)),
            ],
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isTyping = widget.controller.text.trim().isNotEmpty;

    return Column(
      children: [
        if (_showAttachmentOptions) buildAttachmentOptions(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          // color: Colors.grey[100],
          child: Row(
            children: [
              // Emoji Toggle
              IconButton(
                icon: const Icon(
                  Icons.emoji_emotions_outlined,
                  color: Colors.grey,
                ),
                onPressed: _toggleEmojiKeyboard,
              ),
              // Text Field
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: widget.controller,
                          focusNode: _focusNode,
                          decoration: const InputDecoration(
                            contentPadding: EdgeInsets.only(left: 10),
                            hintText: "Type a message",
                            border: InputBorder.none,
                          ),
                          onChanged: (value) => setState(() {}),
                          minLines: 1,
                          maxLines: 2,
                        ),
                      ),
                      // Attachment Icon Inside Text Field
                      IconButton(
                        icon: const Icon(Icons.attach_file, color: Colors.grey),
                        onPressed: _toggleAttachmentOptions,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Send or Mic Button
              CircleAvatar(
                backgroundColor: AppColor.primaryColor,
                radius: 22,
                child: IconButton(
                  icon: Icon(
                    isTyping ? Icons.send : Icons.mic,
                    color: Colors.white,
                  ),
                  onPressed: isTyping ? widget.onSend : widget.onVoiceRecord,
                ),
              ),
            ],
          ),
        ),
        if (_showEmojiPicker)
          SizedBox(
            height: 250,
            child: EmojiPicker(
              onEmojiSelected: (category, emoji) {
                widget.controller.text += emoji.emoji;
                widget.controller.selection = TextSelection.fromPosition(
                  TextPosition(offset: widget.controller.text.length),
                );
                setState(() {});
              },
              config: Config(
                height: 256,
                checkPlatformCompatibility: true,
                emojiViewConfig: EmojiViewConfig(
                  // Issue: https://github.com/flutter/flutter/issues/28894
                  emojiSizeMax:
                      28 *
                      (foundation.defaultTargetPlatform == TargetPlatform.iOS
                          ? 1.20
                          : 1.0),
                ),
                viewOrderConfig: const ViewOrderConfig(
                  top: EmojiPickerItem.categoryBar,
                  middle: EmojiPickerItem.emojiView,
                  bottom: EmojiPickerItem.searchBar,
                ),
                skinToneConfig: const SkinToneConfig(),
                categoryViewConfig: const CategoryViewConfig(),
                bottomActionBarConfig: const BottomActionBarConfig(),
                searchViewConfig: const SearchViewConfig(),
              ),
            ),
          ),
      ],
    );
  }
}

class ChatDetailsScreen extends StatefulWidget {
  final String image;
  final String name;
  const ChatDetailsScreen({super.key, required this.image, required this.name});

  @override
  State<ChatDetailsScreen> createState() => _ChatDetailsScreenState();
}

class _ChatDetailsScreenState extends State<ChatDetailsScreen> {
  final TextEditingController _messageController = TextEditingController();

  void _onSend() {
    String msg = _messageController.text.trim();
    if (msg.isNotEmpty) {
      print("Sending: $msg");
      _messageController.clear();
      setState(() {});
    }
  }

  void _onVoiceRecord() {
    print("Voice recording...");
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Scaffold(
        appBar: AppBar(
          iconTheme: IconThemeData(color: AppColor.white),
          backgroundColor: AppColor.primaryColor,
          title: Row(
            children: [
              CircleAvatar(
                child: ClipRRect(
                  borderRadius: BorderRadiusGeometry.circular(20),
                  child: Image.asset(widget.image),
                ),
              ),
              SizedBox(width: 10),
              Text(widget.name, style: TextStyle(color: AppColor.white)),
            ],
          ),
          actions: [IconButton(onPressed: () {}, icon: Icon(Icons.more_horiz))],
        ),
        body: Column(
          children: [
            Expanded(
              child: Container(color: Colors.grey[100]),
            ), // Chat messages
            WhatsAppInputBar(
              controller: _messageController,
              onSend: _onSend,
              onVoiceRecord: _onVoiceRecord,
            ),
            SizedBox(height: 15),
          ],
        ),
      ),
    );
  }
}
