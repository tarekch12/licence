import 'package:flutter/material.dart';
import 'package:licence/models/social_models.dart';

class ChatInput extends StatelessWidget {
  const ChatInput({
    super.key,
    required this.controller,
    required this.onSend,
    required this.onAttach,
  });

  final TextEditingController controller;
  final VoidCallback onSend;
  final ValueChanged<ChatAttachmentType> onAttach;

  void _showAttachMenu(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.image_outlined),
                title: const Text('Send image'),
                onTap: () {
                  Navigator.pop(context);
                  onAttach(ChatAttachmentType.image);
                },
              ),
              ListTile(
                leading: const Icon(Icons.attach_file_rounded),
                title: const Text('Send file'),
                onTap: () {
                  Navigator.pop(context);
                  onAttach(ChatAttachmentType.file);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            minLines: 1,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'Message...',
              prefixIcon: const Icon(Icons.chat_bubble_outline_rounded),
              suffixIcon: IconButton(
                onPressed: () => _showAttachMenu(context),
                icon: const Icon(Icons.attach_file_rounded),
              ),
            ),
            onSubmitted: (_) => onSend(),
          ),
        ),
        const SizedBox(width: 10),
        FilledButton(
          onPressed: onSend,
          style: FilledButton.styleFrom(
            minimumSize: const Size(54, 54),
            padding: EdgeInsets.zero,
          ),
          child: const Icon(Icons.send_rounded),
        ),
      ],
    );
  }
}
