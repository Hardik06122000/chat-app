import 'package:chat_app/app/core/constants/app_color.dart';
import 'package:chat_app/app/modules/user/provider/chat_history_provider.dart';
import 'package:flutter/material.dart';
import 'package:chat_app/app/core/constants/disappear_time.dart';
import 'package:provider/provider.dart';

class DisappearingMessagesScreen extends StatefulWidget {
  final DisappearTime selectedTime;
  final String toUserId;
  final Function(DisappearTime) onSelected;

  const DisappearingMessagesScreen({
    super.key,
    required this.selectedTime,
    required this.onSelected,
    required this.toUserId,
  });

  @override
  State<DisappearingMessagesScreen> createState() =>
      _DisappearingMessagesScreenState();
}

class _DisappearingMessagesScreenState
    extends State<DisappearingMessagesScreen> {
  late DisappearTime _currentSelection;

  @override
  void initState() {
    super.initState();

    _currentSelection = widget.selectedTime;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = Provider.of<ChatHistoryProvider>(context, listen: false);

      await provider.fetchDisappearSetting(
        context: context,
        toUserId: widget.toUserId,
      );
      if (mounted)
        setState(() {
          _currentSelection = DisappearTime.values[provider.days];
        });
    });
  }

  Future<bool> _handleBack() async {
    await Provider.of<ChatHistoryProvider>(
      context,
      listen: false,
    ).updateDisappearSetting(
      context: context,
      toUserId: widget.toUserId,
      expiryDays: _currentSelection.index,
    );

    Navigator.pop(context, true);

    return false;
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ChatHistoryProvider>(context, listen: false);
    return WillPopScope(
      onWillPop: _handleBack,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            "Disappearing Messages",
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: AppColor.primaryColor,
          iconTheme: IconThemeData(color: Colors.white),
        ),
        body: ListView(
          children: DisappearTime.values.map((time) {
            return RadioListTile<DisappearTime>(
              title: Text(time.label),
              value: time,
              groupValue: _currentSelection,
              onChanged: (value) {
                if (value != null) {
                  if (mounted)
                    setState(() {
                      _currentSelection = value;
                      provider.updateDisappearSetting(
                        context: context,
                        toUserId: widget.toUserId,
                        expiryDays: _currentSelection.index,
                      );
                    });
                  widget.onSelected(value);
                }
              },
            );
          }).toList(),
        ),
      ),
    );
  }
}
