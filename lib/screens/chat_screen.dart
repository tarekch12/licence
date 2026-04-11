import 'package:flutter/material.dart';
import 'package:licence/models/social_models.dart';
import 'package:licence/theme/dz_theme.dart';
import 'package:licence/widgets/chat_input.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.conversation,
    required this.onSend,
    required this.onBlock,
    required this.onReport,
  });

  final ConversationItem conversation;
  final ValueChanged<String> onSend;
  final VoidCallback onBlock;
  final VoidCallback onReport;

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

  void _attach() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Attachment added to message draft.')),
    );
  }

  void _openMenu() {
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
                leading: const Icon(Icons.block_outlined),
                title: const Text('Block user'),
                onTap: () {
                  Navigator.pop(context);
                  widget.onBlock();
                },
              ),
              ListTile(
                leading: const Icon(Icons.flag_outlined),
                title: const Text('Report user'),
                onTap: () {
                  Navigator.pop(context);
                  widget.onReport();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatTime(DateTime value) {
    final minute = value.minute.toString().padLeft(2, '0');
    return '${value.hour}:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final messages = widget.conversation.messages;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          const DzBackground(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton.filledTonal(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                      ),
                      const SizedBox(width: 10),
                      CircleAvatar(
                        backgroundImage:
                            NetworkImage(widget.conversation.peer.avatarUrl),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          widget.conversation.peer.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: DzColors.text,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: _openMenu,
                        icon: const Icon(Icons.more_horiz_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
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
                            padding: const EdgeInsets.only(bottom: 8),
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
                                      maxWidth:
                                          MediaQuery.of(context).size.width * 0.72,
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
                                        bottomLeft:
                                            Radius.circular(message.isMine ? 18 : 6),
                                        bottomRight:
                                            Radius.circular(message.isMine ? 6 : 18),
                                      ),
                                      border: message.isMine
                                          ? null
                                          : Border.all(color: DzColors.border),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: align,
                                      children: [
                                        Text(
                                          message.text,
                                          style: TextStyle(
                                            color: message.isMine
                                                ? Colors.white
                                                : DzColors.text,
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
                  ChatInput(
                    controller: _controller,
                    onAttach: _attach,
                    onSend: _submit,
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
