import 'package:flutter/material.dart';
import 'package:licence/models/social_models.dart';
import 'package:licence/providers/language_providers.dart';
import 'package:licence/services/conversation_service.dart';
import 'package:licence/theme/app_theme.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.conversationId,
    required this.currentUser,
    required this.peer,
  });

  final String conversationId;
  final AppUser currentUser;
  final AppUser peer;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    ConversationService.instance.markConversationRead(
      conversationId: widget.conversationId,
      currentUserId: widget.currentUser.id,
    );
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

    ConversationService.instance.sendMessage(
      conversationId: widget.conversationId,
      currentUser: widget.currentUser,
      peer: widget.peer,
      text: text,
    );
    _controller.clear();
  }

  String _formatTime(DateTime value) {
    final minute = value.minute.toString().padLeft(2, '0');
    return '${value.hour}:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final strings = appStringsOf(context);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: const Color(0xFFEAF0FF),
              backgroundImage: widget.peer.avatarUrl.trim().isEmpty
                  ? null
                  : NetworkImage(widget.peer.avatarUrl),
              child: widget.peer.avatarUrl.trim().isEmpty
                  ? Text(
                      widget.peer.name.trim().isEmpty
                          ? '?'
                          : widget.peer.name.trim()[0].toUpperCase(),
                      style: const TextStyle(
                        color: DzColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                widget.peer.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: DzColors.text,
                ),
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
                child: StreamBuilder<List<ChatMessage>>(
                  stream: ConversationService.instance.watchMessages(
                    widget.conversationId,
                    widget.currentUser.id,
                  ),
                  builder: (context, snapshot) {
                    final messages = snapshot.data ?? const <ChatMessage>[];
                    return ListView.builder(
                      reverse: true,
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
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
                                  bottomLeft: Radius.circular(
                                    message.isMine ? 18 : 6,
                                  ),
                                  bottomRight: Radius.circular(
                                    message.isMine ? 6 : 18,
                                  ),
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
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        decoration: InputDecoration(
                          hintText: strings.messageHint,
                          prefixIcon: const Icon(
                            Icons.chat_bubble_outline_rounded,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilledButton(
                      onPressed: _submit,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(54, 54),
                        padding: EdgeInsets.zero,
                      ),
                      child: const Icon(Icons.send_rounded),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
