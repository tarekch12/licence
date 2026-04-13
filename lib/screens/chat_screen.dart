import 'package:flutter/material.dart';
import 'package:licence/models/social_models.dart';
import 'package:licence/theme/dz_theme.dart';
import 'package:licence/widgets/chat_input.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.conversation,
    required this.onBack,
    required this.onUserTap,
    required this.onSend,
    required this.onAttach,
  });

  final ConversationItem conversation;
  final VoidCallback onBack;
  final VoidCallback onUserTap;
  final ValueChanged<String> onSend;
  final ValueChanged<ChatAttachmentType> onAttach;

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

  String _formatTime(DateTime value) {
    final minute = value.minute.toString().padLeft(2, '0');
    return '${value.hour}:$minute';
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      return;
    }

    widget.onSend(text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final messages = widget.conversation.messages;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.92),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: DzColors.border),
          ),
          child: Row(
            children: [
              TextButton.icon(
                onPressed: widget.onBack,
                icon: const Icon(Icons.arrow_back_rounded),
                label: const Text('Back'),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: widget.onUserTap,
                borderRadius: BorderRadius.circular(999),
                child: CircleAvatar(
                  backgroundImage: NetworkImage(widget.conversation.peer.avatarUrl),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: InkWell(
                  onTap: widget.onUserTap,
                  borderRadius: BorderRadius.circular(14),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      widget.conversation.peer.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: DzColors.text,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: messages.isEmpty
              ? const Center(
                  child: Text(
                    'No messages yet.',
                    style: TextStyle(color: DzColors.muted),
                  ),
                )
              : ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.fromLTRB(0, 4, 0, 8),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[messages.length - 1 - index];
                    final align = message.isMine
                        ? CrossAxisAlignment.end
                        : CrossAxisAlignment.start;
                    final bubbleColor = message.isMine
                        ? DzColors.primaryDark
                        : Colors.white.withOpacity(0.95);

                    return Column(
                      crossAxisAlignment: align,
                      children: [
                        Container(
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.72,
                          ),
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: bubbleColor,
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(18),
                              topRight: const Radius.circular(18),
                              bottomLeft: Radius.circular(message.isMine ? 18 : 6),
                              bottomRight: Radius.circular(message.isMine ? 6 : 18),
                            ),
                            border: message.isMine
                                ? null
                                : Border.all(color: DzColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: align,
                            children: [
                              if (message.attachmentLabel != null)
                                Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: message.isMine
                                        ? Colors.white12
                                        : DzColors.softFill,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        message.attachmentType == ChatAttachmentType.image
                                            ? Icons.image_outlined
                                            : Icons.attach_file_rounded,
                                        size: 18,
                                        color: message.isMine
                                            ? Colors.white
                                            : DzColors.text,
                                      ),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: Text(
                                          message.attachmentLabel!,
                                          style: TextStyle(
                                            color: message.isMine
                                                ? Colors.white
                                                : DzColors.text,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              if (message.text.isNotEmpty)
                                Text(
                                  message.text,
                                  style: TextStyle(
                                    color: message.isMine ? Colors.white : DzColors.text,
                                    height: 1.4,
                                  ),
                                ),
                              const SizedBox(height: 6),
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
          padding: const EdgeInsets.fromLTRB(0, 8, 0, 16),
          child: ChatInput(
            controller: _controller,
            onSend: _submit,
            onAttach: widget.onAttach,
          ),
        ),
      ],
    );
  }
}
