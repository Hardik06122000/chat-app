import 'package:flutter/material.dart';
import 'package:chat_app/app/core/constants/disappear_time.dart';

class DisappearingMessagesScreen extends StatelessWidget {
  final DisappearTime selectedTime;
  final Function(DisappearTime) onSelected;

  const DisappearingMessagesScreen({
    super.key,
    required this.selectedTime,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Disappearing Messages")),
      body: ListView(
        children: DisappearTime.values.map((time) {
          return RadioListTile<DisappearTime>(
            title: Text(time.label),
            value: time,
            groupValue: selectedTime,
            onChanged: (value) {
              if (value != null) {
                onSelected(value);
                Navigator.pop(context); // go back with selection
              }
            },
          );
        }).toList(),
      ),
    );
  }
}
