import 'package:flutter/material.dart';
import 'package:licence/models/social_models.dart';
import 'package:licence/theme/dz_theme.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.conversation,
    required this.onSend,
  });

  final ConversationItem conversation;
  final ValueChanged<String> onSend;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      return;
    }

    widget.onSend(text);
    _controller.clear();
  }

  String _formatTime(DateTime value) {
    final minute = value.minute.toString().padLeft(2, '0');
    return '${value.hour}:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final messages = widget.conversation.messages;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                gradient: DzGradients.primary,
                borderRadius: BorderRadius.circular(999),
              ),
              child: CircleAvatar(
                backgroundImage: NetworkImage(widget.conversation.peer.avatarUrl),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.conversation.peer.name,
                    style: theme.textTheme.titleMedium,
                  ),
                  Text(
                    'Conversation',
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Stack(
        children: [
          const DzBackground(),
          Column(
            children: [
              Expanded(
                child: ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[messages.length - 1 - index];
                    final align = message.isMine
                        ? CrossAxisAlignment.end
                        : CrossAxisAlignment.start;
                    final bubbleDecoration = BoxDecoration(
                      gradient: message.isMine ? DzGradients.primary : null,
                      color: message.isMine ? null : Colors.white.withOpacity(0.96),
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(22),
                        topRight: const Radius.circular(22),
                        bottomLeft: Radius.circular(message.isMine ? 22 : 8),
                        bottomRight: Radius.circular(message.isMine ? 8 : 22),
                      ),
                      border: message.isMine
                          ? null
                          : Border.all(color: DzColors.border),
                      boxShadow: DzShadows.card,
                    );

                    return Column(
                      crossAxisAlignment: align,
                      children: [
                        Container(
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.75,
                          ),
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: bubbleDecoration,
                          child: Column(
                            crossAxisAlignment: align,
                            children: [
                              Text(
                                message.text,
                                style: TextStyle(
                                  color: message.isMine ? Colors.white : DzColors.text,
                                  height: 1.45,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _formatTime(message.sentAt),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: message.isMine
                                      ? Colors.white70
                                      : DzColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.98),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: DzColors.border),
                    boxShadow: DzShadows.floating,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          decoration: const InputDecoration(
                            hintText: 'Write a message',
                            prefixIcon:
                                Icon(Icons.chat_bubble_outline_rounded),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        decoration: BoxDecoration(
                          gradient: DzGradients.primary,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: FilledButton(
                          onPressed: _submit,
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            minimumSize: const Size(52, 52),
                            padding: EdgeInsets.zero,
                          ),
                          child: const Icon(Icons.send_rounded),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
