import 'dart:developer';
import 'dart:io';

import 'package:chat_app/app/core/constants/app_api.dart';
import 'package:chat_app/app/core/constants/app_color.dart';
import 'package:chat_app/app/core/constants/app_variable.dart';
import 'package:chat_app/app/core/services/api_services.dart';
import 'package:chat_app/app/modules/user/provider/chat_history_provider.dart';
import 'package:chat_app/app/modules/user/provider/group/group_provider.dart';
import 'package:chat_app/app/widgets/common_snackbar.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' as foundation;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';
import 'package:path/path.dart' as path;
import 'package:flutter_image_compress/flutter_image_compress.dart';

class WhatsAppInputBar extends StatefulWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  final ValueChanged<String>? onChanged;
  final String? toUserId;
  final String? groupId;

  const WhatsAppInputBar({
    super.key,
    required this.toUserId,
    required this.groupId,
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

  Future<File?> compressImage(File file) async {
    final targetPath = file.path.replaceAll(".jpg", "_compressed.jpg");

    XFile? compressedXFile = await FlutterImageCompress.compressAndGetFile(
      file.absolute.path,
      targetPath,
      quality: 50,
      minWidth: 1080,
      minHeight: 1080,
    );
    if (compressedXFile == null) return null;

    return File(compressedXFile.path);
  }

  Future<void> _pickImageFromCamera() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.camera,
      // imageQuality: 50,
      // maxWidth: 1080,
      // maxHeight: 1080,
    );
    if (picked != null) {
      File file = File(picked.path);
      File? compressed = await compressImage(file);
      log("Picked camera image: ${picked.path}");
      if (compressed != null) {
        _openPreview(File(compressed.path));
        // await uploadFile(compressed, caption);
      } else {
        print("❌ Compression failed");
      }
    }
  }

  Future<void> _pickImageFromGallery() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      File file = File(picked.path);
      log("Picked gallery image: ${picked.path}");
      // await uploadFile(file);
      _openPreview(File(file.path));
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
        showSnackBar(
          context: context,
          message: "❌ File too large! Must be ≤ 100 MB",
        );
        return;
      }

      log("Picked document: ${picked.files.single.path}");
      // await uploadFile(file);
      _openPreview(File(picked.files.single.path!));
    }
  }

  // 🔹 Open preview screen
  Future<void> _openPreview(File file) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FilePreviewScreen(
          file: file,
          onSend: (caption) async {
            await uploadFile(file, caption);
          },
        ),
      ),
    );

    if (result != null) {
      print("✅ File sent: ${file.path}");
    }
  }

  Future<void> uploadFile(File file, String caption) async {
    Uri? url;
    if (widget.toUserId!.isNotEmpty) {
      url = Uri.parse(
        "${URL}${ApiConst.chatUploadMedia}?toUserId=${widget.toUserId}",
      );
      log(
        "📤 Request URL: ${URL}${ApiConst.chatUploadMedia}?toUserId=${widget.toUserId}",
      );
    } else {
      url = Uri.parse(
        "${URL}${ApiConst.groupUploadMedia}?groupId=${widget.groupId}",
      );
      log(
        "📤 Request URL: ${URL}${ApiConst.groupUploadMedia}?groupId=${widget.groupId}",
      );
    }

    final request = http.MultipartRequest("POST", url);

    // Headers
    request.headers.addAll({
      "accept": "text/plain",
      "Authorization": "Bearer $userToken",
      // "Content-Type": "multipart/form-data",
    });

    // Attach file
    final mimeType = lookupMimeType(file.path) ?? "application/octet-stream";
    final mimeSplit = mimeType.split('/');

    request.files.add(
      await http.MultipartFile.fromPath(
        'file',
        file.path,
        filename: path.basename(file.path),
        contentType: MediaType(mimeSplit[0], mimeSplit[1]),
      ),
    );

    if (caption.isNotEmpty) {
      request.fields['caption'] = caption;
    }

    // Send
    final response = await request.send();

    if (response.statusCode == 200) {
      final respStr = await response.stream.bytesToString();
      log("✅ Uploaded: $respStr");
      if (widget.toUserId!.isNotEmpty) {
        Provider.of<ChatHistoryProvider>(
          context,
          listen: false,
        ).fetchChatHistory(context: context, toUserId: widget.toUserId!);
      }
      if (widget.groupId!.isNotEmpty) {
        Provider.of<GroupProvider>(
          context,
          listen: false,
        ).fetchGroupChatHistory(context: context, groupId: widget.groupId!);
      }
    } else {
      log("❌ Upload failed: ${response.statusCode}");
    }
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
              // IconButton(
              //   icon: const Icon(
              //     Icons.emoji_emotions_outlined,
              //     color: Colors.grey,
              //   ),
              //   onPressed: _toggleEmojiKeyboard,
              // ),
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
                          decoration: InputDecoration(
                            contentPadding: EdgeInsets.only(left: 10, top: 12),
                            hintText: "Type a message",
                            border: InputBorder.none,
                            prefixIcon: IconButton(
                              icon: Icon(
                                Icons.emoji_emotions_outlined,
                                color: Colors.grey,
                              ),
                              onPressed: _toggleEmojiKeyboard,
                            ),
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

class FilePreviewScreen extends StatefulWidget {
  final File file;
  final Future<void> Function(String caption) onSend;

  const FilePreviewScreen({
    super.key,
    required this.file,
    required this.onSend,
  });

  @override
  State<FilePreviewScreen> createState() => _FilePreviewScreenState();
}

class _FilePreviewScreenState extends State<FilePreviewScreen> {
  final TextEditingController _captionController = TextEditingController();

  bool isImageFile(String path) {
    final ext = path.split('.').last.toLowerCase();
    return ["jpg", "jpeg", "png", "gif", "bmp", "webp"].contains(ext);
  }

  @override
  Widget build(BuildContext context) {
    final fileName = widget.file.path.split("/").last;
    final isImage = isImageFile(widget.file.path);

    return Scaffold(
      backgroundColor: AppColor.black,
      appBar: AppBar(
        backgroundColor: AppColor.black,
        iconTheme: IconThemeData(color: AppColor.white),
      ),
      body: Stack(
        children: [
          // 🔹 File preview
          Center(
            child: isImage
                ? Image.file(widget.file, fit: BoxFit.contain)
                : Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.insert_drive_file,
                          size: 40,
                          color: Colors.blue,
                        ),
                        const SizedBox(width: 12),
                        Flexible(
                          child: Text(
                            fileName,
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.black,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),

          // 🔹 Bottom caption + send button (WhatsApp style)
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              color: Colors.black.withOpacity(0.5),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Row(
                children: [
                  Expanded(
                    child: IgnorePointer(
                      ignoring: true,
                      child: TextField(
                        controller: _captionController,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          // hintText: "Add a caption...",
                          // hintStyle: TextStyle(color: Colors.white70),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.send, color: Colors.blue),
                    onPressed: () async {
                      await widget.onSend(_captionController.text);
                      Navigator.pop(context, true);
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
