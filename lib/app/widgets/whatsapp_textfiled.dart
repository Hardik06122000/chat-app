import 'dart:developer';
import 'dart:io';

import 'package:chat_app/app/core/constants/app_color.dart';
import 'package:chat_app/app/widgets/common_snackbar.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' as foundation;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class WhatsAppInputBar extends StatefulWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  final ValueChanged<String>? onChanged;

  const WhatsAppInputBar({
    super.key,
    required this.controller,
    required this.onSend,
    this.onChanged,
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
    if (mounted) setState(() => _showEmojiPicker = !_showEmojiPicker);
    _showAttachmentOptions = false;
    FocusManager.instance.primaryFocus!.unfocus();
  }

  void _toggleAttachmentOptions() {
    setState(() {
      _showAttachmentOptions = !_showAttachmentOptions;
      _showEmojiPicker = false;
      _focusNode.unfocus();
    });
  }

  Future<void> _pickImageFromCamera() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.camera);
    if (picked != null) {
      log("Picked camera image: ${picked.path}");
      _sendAttachment(picked.path, "image");
    }
  }

  Future<void> _pickImageFromGallery() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      log("Picked gallery image: ${picked.path}");
      _sendAttachment(picked.path, "image");
    }
  }

  Future<void> _pickDocument() async {
    final picked = await FilePicker.platform.pickFiles(
      withData: false,
      withReadStream: true,
      allowMultiple: false,
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx', 'xls', 'xlsx'],
    );

    if (picked != null && picked.files.isNotEmpty) {
      final file = File(picked.files.single.path!);
      final fileSizeInMB = await file.length() / (1024 * 1024);

      if (fileSizeInMB > 100) {
        showSnackBar(context: context, message: "File size must be ≤ 100 MB");
        return;
      }

      log("Picked document: ${picked.files.single.path}");
      _sendAttachment(picked.files.single.path!, "document");
    }
  }

  void _sendAttachment(String filePath, String type) {
    // 🔁 Replace this with actual upload/send logic
    print("Send $type from: $filePath");
    // You can emit this file to your backend via SignalR or HTTP
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  Widget buildAttachmentOptions() {
    final List<Map<String, dynamic>> options = [
      {"icon": Icons.camera_alt, "label": "Camera"},
      // {"icon": Icons.mic, "label": "Record"},
      // {"icon": Icons.contacts, "label": "Contact"},
      {"icon": Icons.photo, "label": "Gallery"},
      // {"icon": Icons.location_on, "label": "Location"},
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
                  onPressed: () async {
                    setState(() => _showAttachmentOptions = false);
                    switch (item["label"]) {
                      case "Camera":
                        await _pickImageFromCamera();
                        break;
                      case "Gallery":
                        await _pickImageFromGallery();
                        break;
                      case "Document":
                        await _pickDocument();
                        break;
                    }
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
    return Column(
      children: [
        if (_showAttachmentOptions) buildAttachmentOptions(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
                          onChanged: (value) {
                            if (mounted) setState(() {}); // for isTyping
                            if (widget.onChanged != null) {
                              widget.onChanged!(value); // ✅ emit changes
                            }
                          },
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
                  icon: Icon(Icons.send, color: Colors.white),
                  onPressed: widget.onSend,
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
                if (mounted) setState(() {});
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
