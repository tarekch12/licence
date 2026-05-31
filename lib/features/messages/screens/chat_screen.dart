import 'package:flutter/material.dart';
import 'package:khadamati/core/models/social_models.dart';
import 'package:khadamati/core/providers/language_providers.dart';
import 'package:khadamati/features/messages/services/conversation_service.dart';
import 'package:khadamati/core/theme/app_theme.dart';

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
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final surfaceColor = theme.cardColor;
    final textColor =
        theme.textTheme.bodyLarge?.color ??
        (isDark ? DzColors.textDark : DzColors.text);
    final mutedColor =
        theme.textTheme.bodyMedium?.color ??
        (isDark ? DzColors.mutedDark : DzColors.muted);
    final secondaryColor =
        theme.textTheme.bodySmall?.color ??
        (isDark ? DzColors.mutedDark : DzColors.muted);
    final strings = appStringsOf(context);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: surfaceColor,
              backgroundImage: widget.peer.avatarUrl.trim().isEmpty
                  ? null
                  : NetworkImage(widget.peer.avatarUrl),
              child: widget.peer.avatarUrl.trim().isEmpty
                  ? Text(
                      widget.peer.name.trim().isEmpty
                          ? '?'
                          : widget.peer.name.trim()[0].toUpperCase(),
                      style: TextStyle(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                widget.peer.name,
                style: TextStyle(fontWeight: FontWeight.w700, color: textColor),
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
                            ? theme.colorScheme.primary
                            : surfaceColor;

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
                                    : Border.all(color: theme.dividerColor),
                              ),
                              child: Column(
                                crossAxisAlignment: align,
                                children: [
                                  Text(
                                    message.text,
                                    style: TextStyle(
                                      color: message.isMine
                                          ? theme.colorScheme.onPrimary
                                          : textColor,
                                      height: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    _formatTime(message.sentAt),
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: message.isMine
                                          ? theme.colorScheme.onPrimary
                                                .withOpacity(0.72)
                                          : mutedColor,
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
                          prefixIcon: Icon(
                            Icons.chat_bubble_outline_rounded,
                            color: secondaryColor,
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
                      child: Icon(
                        Icons.send_rounded,
                        color: theme.colorScheme.onPrimary,
                      ),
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
