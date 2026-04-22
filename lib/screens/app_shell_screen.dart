import 'dart:async';

import 'package:flutter/material.dart';
import 'package:licence/models/app_flow.dart';
import 'package:licence/models/social_models.dart';
import 'package:licence/routes/app_routes.dart';
import 'package:licence/screens/chat_screen.dart';
import 'package:licence/screens/current_user_profile_screen.dart';
import 'package:licence/screens/home_feed_screen.dart';
import 'package:licence/screens/notifications_screen.dart';
import 'package:licence/screens/public_profile_screen.dart';
import 'package:licence/theme/dz_theme.dart';
import 'package:licence/widgets/app_scaffold.dart';
import 'package:licence/widgets/app_text_field.dart';
import 'package:licence/widgets/bottom_navbar.dart';
import 'package:licence/widgets/chat_item.dart';
import 'package:licence/widgets/notification_icon.dart';
import 'package:licence/widgets/profile_header.dart';
import 'package:licence/widgets/rating_stars.dart';

class AppShellScreen extends StatefulWidget {
  const AppShellScreen({
    super.key,
    required this.accountType,
  });

  final AccountType accountType;

  @override
  State<AppShellScreen> createState() => _AppShellScreenState();
}

class _AppShellScreenState extends State<AppShellScreen> {
  final GlobalKey<HomeFeedScreenState> _homeKey =
      GlobalKey<HomeFeedScreenState>();

  late AppUser _currentUser;
  late List<JobPost> _posts;
  late List<AppNotificationItem> _notifications;
  late List<ConversationItem> _conversations;
  late List<RatingReview> _reviews;

  int _currentIndex = 0;
  bool _isLoadingPosts = true;
  bool _isLoadingMorePosts = false;

  @override
  void initState() {
    super.initState();
    _currentUser = widget.accountType == AccountType.poster
        ? MockSocialData.currentEmployer
        : MockSocialData.currentWorker;
    _posts = [];
    _notifications = MockSocialData.buildNotifications();
    _conversations = MockSocialData.buildConversations(widget.accountType);
    _reviews = MockSocialData.buildReviews();
    _seedFeed();
  }

  Future<void> _seedFeed() async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) {
      return;
    }
    setState(() {
      _posts = MockSocialData.buildPosts();
      _isLoadingPosts = false;
    });
  }

  Future<void> _refreshPosts() async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!mounted) {
      return;
    }
    setState(() {
      final refreshed = MockSocialData.buildPosts();
      _posts = [refreshed.last, ..._posts];
    });
  }

  void _loadMorePosts() {
    if (_isLoadingMorePosts || _isLoadingPosts) {
      return;
    }

    setState(() => _isLoadingMorePosts = true);

    Timer(const Duration(milliseconds: 850), () {
      if (!mounted) {
        return;
      }
      final morePosts = MockSocialData.buildPosts().take(4).toList();
      final nextIndex = _posts.length;
      setState(() {
        _posts = [
          ..._posts,
          ...List<JobPost>.generate(morePosts.length, (index) {
            final source = morePosts[index];
            return JobPost(
              id: 'post-$nextIndex-$index',
              employer: source.employer,
              title: source.title,
              description: source.description,
              skills: source.skills,
              location: source.location,
              salary: source.salary,
              imageUrls: source.imageUrls,
              postedAtLabel: 'Now',
              commentCount: source.commentCount + index,
              likeCount: source.likeCount + index,
            );
          }),
        ];
        _isLoadingMorePosts = false;
      });
    });
  }

  int get _unreadNotifications =>
      _notifications.where((item) => !item.isRead).length;

  List<JobPost> get _savedPosts =>
      _posts.where((post) => post.isSaved).toList(growable: false);

  List<BottomNavbarItem> get _navItems {
    final items = <BottomNavbarItem>[
      const BottomNavbarItem(
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
        label: 'Home',
      ),
      const BottomNavbarItem(
        icon: Icons.chat_bubble_outline_rounded,
        activeIcon: Icons.chat_bubble_rounded,
        label: 'Messages',
      ),
    ];

    if (widget.accountType == AccountType.poster) {
      items.add(
        const BottomNavbarItem(
          icon: Icons.add_box_outlined,
          activeIcon: Icons.add_box_rounded,
          label: 'Add',
        ),
      );
    }

    items.addAll(const [
      BottomNavbarItem(
        icon: Icons.search_rounded,
        activeIcon: Icons.manage_search_rounded,
        label: 'Search',
      ),
      BottomNavbarItem(
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
        label: 'Profile',
      ),
    ]);

    return items;
  }

  Future<void> _openNotifications() async {
    setState(() {
      _notifications =
          _notifications.map((item) => item.copyWith(isRead: true)).toList();
    });

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NotificationsScreen(notifications: _notifications),
      ),
    );
  }

  void _toggleLike(JobPost post) {
    setState(() {
      _posts = _posts.map((item) {
        if (item.id != post.id) {
          return item;
        }
        final nextLiked = !item.isLiked;
        return item.copyWith(
          isLiked: nextLiked,
          likeCount: nextLiked ? item.likeCount + 1 : item.likeCount - 1,
        );
      }).toList();
    });
  }

  void _toggleSave(JobPost post) {
    setState(() {
      _posts = _posts.map((item) {
        if (item.id != post.id) {
          return item;
        }
        return item.copyWith(isSaved: !item.isSaved);
      }).toList();
    });
  }

  void _updateCurrentUser(AppUser user) {
    setState(() {
      _currentUser = user;
      _posts = _posts
          .map(
            (post) => post.employer.id == user.id
                ? post.copyWith(employer: user)
                : post,
          )
          .toList();
    });
  }

  void _openPublicProfile(AppUser user) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PublicProfileScreen(
          user: user,
          posts:
              _posts.where((post) => post.employer.id == user.id).toList(),
          reviews: _reviews,
          onMessageTap: () => _openConversationWithUser(user),
        ),
      ),
    );
  }

  void _showComments(JobPost post) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: DzShadows.floating,
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Comments', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                const _CommentRow(
                  name: 'Imane T.',
                  text: 'Is transport provided for this job?',
                ),
                const _CommentRow(
                  name: 'Nassim H.',
                  text: 'Available this weekend if still open.',
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: TextEditingController(),
                  label: 'Comment',
                  hint: 'Write a message...',
                  icon: Icons.mode_comment_outlined,
                ),
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    gradient: DzGradients.primary,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                    ),
                    child: const Text('Post comment'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openConversation(ConversationItem conversation) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ChatScreen(
          conversation: conversation,
          onSend: (text) => _sendMessage(conversation, text),
        ),
      ),
    );
  }

  void _openConversationWithUser(AppUser user) {
    final conversation = _conversations.firstWhere(
      (item) => item.peer.id == user.id,
      orElse: () => ConversationItem(
        id: 'new-${user.id}',
        peer: user,
        lastMessage: 'Start a conversation',
        lastMessageTime: 'Now',
        messages: const [],
      ),
    );
    _openConversation(conversation);
  }

  void _sendMessage(ConversationItem conversation, String text) {
    setState(() {
      _conversations = _conversations.map((item) {
        if (item.id != conversation.id) {
          return item;
        }
        final updatedMessages = [
          ...item.messages,
          ChatMessage(
            id: 'local-${DateTime.now().millisecondsSinceEpoch}',
            text: text,
            sentAt: DateTime.now(),
            isMine: true,
          ),
        ];
        return item.copyWith(
          messages: updatedMessages,
          lastMessage: text,
          lastMessageTime: 'Now',
          unreadCount: 0,
        );
      }).toList();
    });
  }

  void _navigateToMessagesWith(JobPost post) {
    final conversation = _conversations.firstWhere(
      (item) => item.peer.id == post.employer.id,
      orElse: () => ConversationItem(
        id: 'new-${post.employer.id}',
        peer: post.employer,
        lastMessage: 'Start a conversation',
        lastMessageTime: 'Now',
        messages: const [],
      ),
    );
    _openConversation(conversation);
  }

  void _createPost({
    required String title,
    required String description,
    required String skills,
    required String location,
    required String salary,
    required String images,
  }) {
    final imageList = images
        .split(',')
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();
    setState(() {
      _posts = [
        JobPost(
          id: 'created-${DateTime.now().millisecondsSinceEpoch}',
          employer: _currentUser,
          title: title,
          description: description,
          skills: skills
              .split(',')
              .map((item) => item.trim())
              .where((item) => item.isNotEmpty)
              .toList(),
          location: location,
          salary: salary.trim().isEmpty ? null : salary,
          imageUrls: imageList,
          postedAtLabel: 'Now',
          commentCount: 0,
          likeCount: 0,
        ),
        ..._posts,
      ];
      _currentIndex = 0;
    });
  }

  List<Widget> get _pages {
    final notification = NotificationIcon(
      unreadCount: _unreadNotifications,
      onTap: _openNotifications,
    );

    final pages = <Widget>[
      AppScaffold(
        title: 'DZ Service',
        subtitle: 'Discover and manage service opportunities',
        actions: [notification],
        body: HomeFeedScreen(
          key: _homeKey,
          posts: _posts,
          isLoading: _isLoadingPosts,
          isLoadingMore: _isLoadingMorePosts,
          onRefresh: _refreshPosts,
          onLoadMore: _loadMorePosts,
          onLike: _toggleLike,
          onSave: _toggleSave,
          onCommentTap: _showComments,
          onMessageTap: _navigateToMessagesWith,
          onEmployerTap: (post) => _openPublicProfile(post.employer),
        ),
      ),
      AppScaffold(
        title: 'Messages',
        subtitle: 'Real-time ready conversations',
        actions: [notification],
        body: _MessagesTab(
          conversations: _conversations,
          onOpenChat: _openConversation,
        ),
      ),
    ];

    if (widget.accountType == AccountType.poster) {
      pages.add(
        AppScaffold(
          title: 'Create Post',
          subtitle: 'Publish new service opportunities',
          actions: [notification],
          body: _CreatePostTab(onCreate: _createPost),
        ),
      );
    }

    pages.addAll([
      AppScaffold(
        title: 'Search',
        subtitle: 'Find jobs and workers faster',
        actions: [notification],
        body: _SearchTab(
          accountType: widget.accountType,
          posts: _posts,
          workers: MockSocialData.workers,
        ),
      ),
      AppScaffold(
        title: 'Profile',
        subtitle: 'Your activity, saved posts, and reviews',
        actions: [notification],
        body: CurrentUserProfileScreen(
          user: _currentUser,
          isEmployer: widget.accountType == AccountType.poster,
          posts:
              _posts.where((post) => post.employer.id == _currentUser.id).toList(),
          savedPosts: _savedPosts,
          reviews: _reviews,
          onUserChanged: _updateCurrentUser,
          onLogoutTap: _logoutToSignUp,
        ),
      ),
    ]);

    return pages;
  }

  void _handleNavTap(int index) {
    setState(() => _currentIndex = index);
  }

  void _handleNavDoubleTap(int index) {
    if (index == 0) {
      _homeKey.currentState?.refreshFeed();
    }
  }

  void _logoutToSignUp() {
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.authForm,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavbar(
        items: _navItems,
        currentIndex: _currentIndex,
        onTap: _handleNavTap,
        onCurrentItemDoubleTap: _handleNavDoubleTap,
      ),
    );
  }
}

class _MessagesTab extends StatelessWidget {
  const _MessagesTab({
    required this.conversations,
    required this.onOpenChat,
  });

  final List<ConversationItem> conversations;
  final ValueChanged<ConversationItem> onOpenChat;

  @override
  Widget build(BuildContext context) {
    if (conversations.isEmpty) {
      return const Center(
        child: DzSurfaceCard(
          child: Text(
            'No messages yet.',
            style: TextStyle(color: DzColors.muted),
          ),
        ),
      );
    }

    return ListView.separated(
      key: const PageStorageKey<String>('messages-tab'),
      itemCount: conversations.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final conversation = conversations[index];
        return ChatItem(
          conversation: conversation,
          onTap: () => onOpenChat(conversation),
        );
      },
    );
  }
}

class _CreatePostTab extends StatefulWidget {
  const _CreatePostTab({
    required this.onCreate,
  });

  final void Function({
    required String title,
    required String description,
    required String skills,
    required String location,
    required String salary,
    required String images,
  }) onCreate;

  @override
  State<_CreatePostTab> createState() => _CreatePostTabState();
}

class _CreatePostTabState extends State<_CreatePostTab> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _skillsController;
  late final TextEditingController _locationController;
  late final TextEditingController _salaryController;
  late final TextEditingController _imagesController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _descriptionController = TextEditingController();
    _skillsController = TextEditingController();
    _locationController = TextEditingController();
    _salaryController = TextEditingController();
    _imagesController = TextEditingController(
      text:
          'https://picsum.photos/seed/newpost1/900/700, https://picsum.photos/seed/newpost2/900/700',
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _skillsController.dispose();
    _locationController.dispose();
    _salaryController.dispose();
    _imagesController.dispose();
    super.dispose();
  }

  void _submit() {
    widget.onCreate(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      skills: _skillsController.text.trim(),
      location: _locationController.text.trim(),
      salary: _salaryController.text.trim(),
      images: _imagesController.text.trim(),
    );
    _titleController.clear();
    _descriptionController.clear();
    _skillsController.clear();
    _locationController.clear();
    _salaryController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const PageStorageKey<String>('create-post-tab'),
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: DzGradients.soft,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Text(
            'Publish the same post flow with a more polished visual layout.',
            style: TextStyle(
              color: DzColors.text,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: _titleController,
          label: 'Job title',
          hint: 'Weekend electrician needed',
          icon: Icons.work_outline_rounded,
        ),
        const SizedBox(height: 12),
        AppTextField(
          controller: _descriptionController,
          label: 'Description',
          hint: 'Describe the mission and timing',
          icon: Icons.description_outlined,
          maxLines: 4,
        ),
        const SizedBox(height: 12),
        AppTextField(
          controller: _skillsController,
          label: 'Skills',
          hint: 'Electrical, Repair, Safety',
          icon: Icons.workspace_premium_outlined,
        ),
        const SizedBox(height: 12),
        AppTextField(
          controller: _locationController,
          label: 'Location',
          hint: 'Algiers',
          icon: Icons.location_on_outlined,
        ),
        const SizedBox(height: 12),
        AppTextField(
          controller: _salaryController,
          label: 'Salary',
          hint: '20k DZD',
          icon: Icons.payments_outlined,
        ),
        const SizedBox(height: 12),
        AppTextField(
          controller: _imagesController,
          label: 'Images',
          hint: 'Comma-separated image URLs',
          icon: Icons.image_outlined,
          maxLines: 3,
        ),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: _submit,
          icon: const Icon(Icons.publish_rounded),
          label: const Text('Publish post'),
        ),
      ],
    );
  }
}

class _SearchTab extends StatefulWidget {
  const _SearchTab({
    required this.accountType,
    required this.posts,
    required this.workers,
  });

  final AccountType accountType;
  final List<JobPost> posts;
  final List<AppUser> workers;

  @override
  State<_SearchTab> createState() => _SearchTabState();
}

class _SearchTabState extends State<_SearchTab>
    with AutomaticKeepAliveClientMixin {
  final TextEditingController _queryController = TextEditingController();
  String _skill = 'All';
  String _experience = 'All';
  String _location = 'All';

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  List<SearchResultItem> get _results {
    final query = _queryController.text.trim().toLowerCase();
    final list = widget.accountType == AccountType.poster
        ? widget.workers.map(SearchResultItem.worker).toList()
        : widget.posts.map(SearchResultItem.job).toList();

    return list.where((item) {
      final haystack = item.type == SearchResultType.job
          ? '${item.post!.title} ${item.post!.description} ${item.post!.location} ${item.post!.skills.join(' ')}'
          : '${item.user!.name} ${item.user!.location} ${item.user!.experience} ${item.user!.skills.join(' ')}';
      final normalized = haystack.toLowerCase();
      final matchesQuery = query.isEmpty || normalized.contains(query);
      final matchesSkill =
          _skill == 'All' || normalized.contains(_skill.toLowerCase());
      final matchesExperience =
          _experience == 'All' || normalized.contains(_experience.toLowerCase());
      final matchesLocation =
          _location == 'All' || normalized.contains(_location.toLowerCase());

      return matchesQuery &&
          matchesSkill &&
          matchesExperience &&
          matchesLocation;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final results = _results;
    final theme = Theme.of(context);

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.96),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: DzColors.border),
            boxShadow: DzShadows.card,
          ),
          child: Column(
            children: [
              TextField(
                controller: _queryController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  hintText: 'Search jobs or workers',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _FilterDropdown(
                      label: 'Skills',
                      value: _skill,
                      options: const [
                        'All',
                        'Electrical',
                        'Repair',
                        'Events',
                        'Cleaning'
                      ],
                      onChanged: (value) => setState(() => _skill = value),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _FilterDropdown(
                      label: 'Experience',
                      value: _experience,
                      options: const ['All', '3 years', '4 years', '6 years'],
                      onChanged: (value) => setState(() => _experience = value),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _FilterDropdown(
                      label: 'Location',
                      value: _location,
                      options: const [
                        'All',
                        'Algiers',
                        'Oran',
                        'Constantine',
                        'Setif'
                      ],
                      onChanged: (value) => setState(() => _location = value),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Expanded(
          child: results.isEmpty
              ? const Center(
                  child: DzSurfaceCard(
                    child: Text(
                      'No search results.',
                      style: TextStyle(color: DzColors.muted),
                    ),
                  ),
                )
              : ListView.separated(
                  key: const PageStorageKey<String>('search-tab'),
                  itemCount: results.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final result = results[index];
                    return Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.96),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: DzColors.border),
                        boxShadow: DzShadows.card,
                      ),
                      child: result.type == SearchResultType.job
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  result.post!.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleMedium,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  result.post!.location,
                                  style: theme.textTheme.bodyMedium,
                                ),
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: result.post!.skills
                                      .map((skill) => Chip(label: Text(skill)))
                                      .toList(),
                                ),
                              ],
                            )
                          : Row(
                              children: [
                                CircleAvatar(
                                  radius: 25,
                                  backgroundImage:
                                      NetworkImage(result.user!.avatarUrl),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        result.user!.name,
                                        style: theme.textTheme.titleMedium,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${result.user!.location} · ${result.user!.experience}',
                                        style: theme.textTheme.bodyMedium,
                                      ),
                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: result.user!.skills
                                            .map((skill) => Chip(label: Text(skill)))
                                            .toList(),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  @override
  bool get wantKeepAlive => true;
}

class _ProfileTab extends StatelessWidget {
  const _ProfileTab({
    required this.user,
    required this.isEmployer,
    required this.posts,
    required this.savedPosts,
    required this.reviews,
    required this.onMessageTap,
    required this.onLogoutTap,
  });

  final AppUser user;
  final bool isEmployer;
  final List<JobPost> posts;
  final List<JobPost> savedPosts;
  final List<RatingReview> reviews;
  final VoidCallback onMessageTap;
  final VoidCallback onLogoutTap;

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const PageStorageKey<String>('profile-tab'),
      children: [
        ProfileHeader(user: user, onMessageTap: onMessageTap),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: onLogoutTap,
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Logout'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(double.infinity, 52),
          ),
        ),
        const SizedBox(height: 16),
        if (isEmployer) ...[
          const _SectionTitle(title: 'Posts'),
          const SizedBox(height: 10),
          if (posts.isEmpty)
            const _EmptyCard(message: 'No posts published yet.')
          else
            ...posts.take(3).map((post) => _MiniPostCard(post: post)),
          const SizedBox(height: 16),
        ],
        const _SectionTitle(title: 'Saved Posts'),
        const SizedBox(height: 10),
        if (savedPosts.isEmpty)
          const _EmptyCard(message: 'No saved posts yet.')
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: savedPosts.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.05,
            ),
            itemBuilder: (context, index) {
              final post = savedPosts[index];
              final imageUrl = post.imageUrls.isEmpty
                  ? 'https://picsum.photos/seed/fallback$index/500/500'
                  : post.imageUrls.first;
              return ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(imageUrl, fit: BoxFit.cover),
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Color(0xAA111827)],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: 12,
                      child: Text(
                        post.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        const SizedBox(height: 16),
        const _SectionTitle(title: 'Reviews'),
        const SizedBox(height: 10),
        const _RatingComposer(),
        const SizedBox(height: 12),
        ...reviews.map(
          (review) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.94),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: DzColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      review.author,
                      style: const TextStyle(
                        color: DzColors.text,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      review.dateLabel,
                      style: const TextStyle(
                        color: DzColors.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                RatingStars(value: review.rating.toDouble()),
                const SizedBox(height: 10),
                Text(
                  review.comment,
                  style: const TextStyle(
                    color: DzColors.muted,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: DzColors.text,
      ),
    );
  }
}

class _MiniPostCard extends StatelessWidget {
  const _MiniPostCard({required this.post});

  final JobPost post;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.94),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: DzColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            post.title,
            style: const TextStyle(
              color: DzColors.text,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(post.location, style: const TextStyle(color: DzColors.muted)),
        ],
      ),
    );
  }
}

class _RatingComposer extends StatefulWidget {
  const _RatingComposer();

  @override
  State<_RatingComposer> createState() => _RatingComposerState();
}

class _RatingComposerState extends State<_RatingComposer> {
  int _rating = 5;
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DzSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Rate recent work',
            style: TextStyle(
              color: DzColors.text,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          RatingStars(
            value: _rating.toDouble(),
            onChanged: (value) => setState(() => _rating = value),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Optional comment',
              prefixIcon: Icon(Icons.rate_review_outlined),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(onPressed: () {}, child: const Text('Submit rating')),
        ],
      ),
    );
  }
}

class _FilterDropdown extends StatelessWidget {
  const _FilterDropdown({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(labelText: label),
      dropdownColor: Colors.white,
      items: options
          .map(
            (item) => DropdownMenuItem<String>(
              value: item,
              child: Text(item, overflow: TextOverflow.ellipsis),
            ),
          )
          .toList(),
      onChanged: (value) {
        if (value != null) {
          onChanged(value);
        }
      },
    );
  }
}

class _CommentRow extends StatelessWidget {
  const _CommentRow({
    required this.name,
    required this.text,
  });

  final String name;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(
            color: DzColors.muted,
            fontSize: 14,
            height: 1.4,
          ),
          children: [
            TextSpan(
              text: '$name  ',
              style: const TextStyle(
                color: DzColors.text,
                fontWeight: FontWeight.w700,
              ),
            ),
            TextSpan(text: text),
          ],
        ),
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.94),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: DzColors.border),
      ),
      child: Text(
        message,
        style: const TextStyle(
          color: DzColors.muted,
          fontSize: 14,
        ),
      ),
    );
  }
}
