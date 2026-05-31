import 'package:flutter/material.dart';
import 'package:khadamati/core/models/firestore_conversation.dart';
import 'package:khadamati/core/models/social_models.dart';
import 'package:khadamati/core/providers/language_providers.dart';
import 'package:khadamati/features/messages/screens/chat_screen.dart';
import 'package:khadamati/features/messages/services/conversation_service.dart';
import 'package:khadamati/core/theme/app_theme.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key, required this.currentUser});

  final AppUser currentUser;

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<FirestoreConversation> _filterConversations(
    List<FirestoreConversation> conversations,
  ) {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) {
      return conversations;
    }

    return conversations
        .where((conversation) {
          final haystack =
              '${conversation.peer.name} ${conversation.lastMessage} ${conversation.peer.location}'
                  .toLowerCase();
          return haystack.contains(query);
        })
        .toList(growable: false);
  }

  void _openConversation(FirestoreConversation conversation) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ChatScreen(
          conversationId: conversation.id,
          currentUser: widget.currentUser,
          peer: conversation.peer,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = appStringsOf(context);
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color ?? DzColors.text;
    final secondaryColor = theme.textTheme.bodyMedium?.color ?? DzColors.muted;
    final surfaceColor = theme.cardColor;
    final searchBackground = theme.colorScheme.surfaceContainerHighest;
    final onPrimary = theme.colorScheme.onPrimary;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Stack(
        children: [
          Container(
            height: 210,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  theme.colorScheme.primary,
                  theme.colorScheme.primaryContainer,
                ],
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Image.asset(
                          'assets/logo/image.png',
                          width: 42,
                          height: 42,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          strings.messages,
                          style: TextStyle(
                            color: onPrimary,
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: onPrimary.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(
                          Icons.search_rounded,
                          color: onPrimary,
                          size: 30,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: surfaceColor,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(40),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(22, 22, 22, 0),
                      child: Column(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: searchBackground,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: TextField(
                              controller: _searchController,
                              onChanged: (_) => setState(() {}),
                              decoration: InputDecoration(
                                hintText: strings.searchConversations,
                                hintStyle: TextStyle(
                                  color: secondaryColor,
                                  fontSize: 16,
                                ),
                                prefixIcon: Icon(
                                  Icons.search_rounded,
                                  color: secondaryColor,
                                  size: 30,
                                ),
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 20,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 26),
                          Expanded(
                            child: StreamBuilder<List<FirestoreConversation>>(
                              stream: ConversationService.instance
                                  .watchConversations(widget.currentUser.id),
                              builder: (context, snapshot) {
                                final items = _filterConversations(
                                  snapshot.data ??
                                      const <FirestoreConversation>[],
                                );

                                if (items.isEmpty) {
                                  return const SizedBox.shrink();
                                }

                                return ListView.separated(
                                  key: const PageStorageKey<String>(
                                    'firestore-messages-list',
                                  ),
                                  itemCount: items.length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(height: 28),
                                  itemBuilder: (context, index) {
                                    final conversation = items[index];
                                    return _ConversationRow(
                                      conversation: conversation,
                                      onTap: () =>
                                          _openConversation(conversation),
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ConversationRow extends StatelessWidget {
  const _ConversationRow({required this.conversation, required this.onTap});

  final FirestoreConversation conversation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final strings = appStringsOf(context);
    final hasUnread = conversation.unreadCount > 0;
    final messageStyle = TextStyle(
      color: const Color(0xFF1A1F2B),
      fontSize: 15,
      fontWeight: hasUnread ? FontWeight.w700 : FontWeight.w400,
      height: 1.25,
    );

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _ConversationAvatar(
            imageUrl: conversation.peer.avatarUrl,
            name: conversation.peer.name,
            showOnlineDot: conversation.isPeerOnline,
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        conversation.peer.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color:
                              theme.textTheme.titleMedium?.color ??
                              theme.textTheme.bodyLarge?.color,
                          fontSize: 19,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    if (conversation.timeLabel.isNotEmpty)
                      Text(
                        strings.translateTimeLabel(conversation.timeLabel),
                        style: TextStyle(
                          color: hasUnread
                              ? theme.colorScheme.primary
                              : theme.textTheme.bodyMedium?.color,
                          fontSize: 17,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        conversation.lastMessage,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: messageStyle,
                      ),
                    ),
                    if (hasUnread) ...[
                      const SizedBox(width: 12),
                      Container(
                        width: 34,
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${conversation.unreadCount}',
                          style: TextStyle(
                            color: theme.colorScheme.onPrimary,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ConversationAvatar extends StatelessWidget {
  const _ConversationAvatar({
    required this.imageUrl,
    required this.name,
    required this.showOnlineDot,
  });

  final String imageUrl;
  final String name;
  final bool showOnlineDot;

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 74,
          height: 74,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFFEAF0FF),
          ),
          child: ClipOval(
            child: imageUrl.trim().isEmpty
                ? Center(
                    child: Text(
                      initial,
                      style: const TextStyle(
                        color: DzColors.primary,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
                : Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Center(
                      child: Text(
                        initial,
                        style: const TextStyle(
                          color: DzColors.primary,
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
          ),
        ),
        if (showOnlineDot)
          Positioned(
            right: -1,
            bottom: -1,
            child: Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: const Color(0xFF21C75B),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          ),
      ],
    );
  }
}
