import 'package:flutter/material.dart';
import 'package:licence/models/app_flow.dart';
import 'package:licence/models/social_models.dart';
import 'package:licence/routes/app_routes.dart';
import 'package:licence/screens/chat_screen.dart';
import 'package:licence/screens/current_user_profile_screen.dart';
import 'package:licence/screens/home_feed_screen.dart';
import 'package:licence/screens/messages_screen.dart';
import 'package:licence/screens/notifications_screen.dart';
import 'package:licence/screens/public_profile_screen.dart';
import 'package:licence/services/auth_service.dart';
import 'package:licence/services/conversation_service.dart';
import 'package:licence/services/job_offer_service.dart';
import 'package:licence/services/storage_service.dart';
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
    _reviews = MockSocialData.buildReviews();
    _loadPosts();
  }

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  List<JobPost> _mergeCurrentUserIntoOwnPosts(List<JobPost> posts) {
    return posts
        .map(
          (post) => post.employer.id == _currentUser.id
              ? post.copyWith(employer: _currentUser)
              : post,
        )
        .toList(growable: false);
  }

  Future<void> _loadPosts() async {
    try {
      final posts = await JobOfferService.instance.fetchOffers();
      if (!mounted) {
        return;
      }
      setState(() {
        _posts = _mergeCurrentUserIntoOwnPosts(posts);
        _isLoadingPosts = false;
        _isLoadingMorePosts = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isLoadingPosts = false;
        _isLoadingMorePosts = false;
      });
      _showMessage('Unable to load job offers right now.');
    }
  }

  Future<void> _refreshPosts() async {
    await _loadPosts();
  }

  void _loadMorePosts() {}

  Future<bool> _createPost({
    required String title,
    required String description,
    required String category,
    required String skills,
    required String location,
    required String salary,
    required String images,
  }) async {
    final user = AuthService.instance.currentUser;
    if (user == null) {
      _showMessage('Your session has expired. Please sign in again.');
      return false;
    }

    try {
      final createdPost = await JobOfferService.instance.createOffer(
        user: user,
        employer: _currentUser,
        title: title,
        description: description,
        category: category,
        skills: skills,
        location: location,
        salary: salary,
        images: images,
      );
      if (!mounted) {
        return false;
      }
      setState(() {
        _posts = _mergeCurrentUserIntoOwnPosts([createdPost, ..._posts]);
        _currentIndex = 0;
      });
      return true;
    } on JobOfferValidationException catch (error) {
      _showMessage(error.message);
      return false;
    } catch (_) {
      _showMessage('Unable to publish the job post right now.');
      return false;
    }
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

    items.add(
      const BottomNavbarItem(
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
        label: 'Profile',
      ),
    );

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
          onMessageTap: () {
            _openConversationWithUser(user);
          },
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
                FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Post comment'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _openConversationWithUser(AppUser user) async {
    try {
      final conversationId = await ConversationService.instance.ensureConversation(
        currentUser: _currentUser,
        peer: user,
      );
      if (!mounted) {
        return;
      }
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ChatScreen(
            conversationId: conversationId,
            currentUser: _currentUser,
            peer: user,
          ),
        ),
      );
    } catch (_) {
      _showMessage('Unable to open this conversation right now.');
    }
  }

  void _navigateToMessagesWith(JobPost post) {
    _openConversationWithUser(post.employer);
  }

  List<Widget> get _pages {
    final notification = NotificationIcon(
      unreadCount: _unreadNotifications,
      onTap: _openNotifications,
    );

    final pages = <Widget>[
      HomeFeedScreen(
        key: _homeKey,
        posts: _posts,
        isLoading: _isLoadingPosts,
        isLoadingMore: _isLoadingMorePosts,
        unreadCount: _unreadNotifications,
        onNotificationTap: _openNotifications,
        onRefresh: _refreshPosts,
        onLoadMore: _loadMorePosts,
        onLike: _toggleLike,
        onSave: _toggleSave,
        onCommentTap: _showComments,
        onMessageTap: _navigateToMessagesWith,
        onEmployerTap: (post) => _openPublicProfile(post.employer),
      ),
      MessagesScreen(
        currentUser: _currentUser,
      ),
    ];

    if (widget.accountType == AccountType.poster) {
      pages.add(
        _CreatePostTab(
          onCreate: _createPost,
          onBack: () => setState(() => _currentIndex = 0),
        ),
      );
    }

    pages.add(
      CurrentUserProfileScreen(
        user: _currentUser,
        isEmployer: widget.accountType == AccountType.poster,
        posts: _posts.where((post) => post.employer.id == _currentUser.id).toList(),
        savedPosts: _savedPosts,
        reviews: _reviews,
        onUserChanged: _updateCurrentUser,
        onLogoutTap: () {
          _logoutToSignUp();
        },
      ),
    );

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

  Future<void> _logoutToSignUp() async {
    try {
      await AuthService.instance.signOut();
      if (!mounted) {
        return;
      }
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.sessionGate,
        (route) => false,
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Unable to log out right now.')),
        );
    }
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
        child: Text(
          'No messages yet.',
          style: TextStyle(color: DzColors.muted),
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
    required this.onBack,
  });

  final Future<bool> Function({
    required String title,
    required String description,
    required String category,
    required String skills,
    required String location,
    required String salary,
    required String images,
  }) onCreate;
  final VoidCallback onBack;

  @override
  State<_CreatePostTab> createState() => _CreatePostTabState();
}

class _CreatePostTabState extends State<_CreatePostTab> {
  static const List<String> _categories = [
    'Construction',
    'Maintenance',
    'Cleaning',
    'Delivery',
    'Security',
    'Hospitality',
    'Technology',
    'Other',
  ];

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _skillsController;
  late final TextEditingController _locationController;
  late final TextEditingController _salaryController;
  late final TextEditingController _imagesController;
  String? _selectedCategory;
  bool _isSubmitting = false;
  bool _isUploadingImages = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _descriptionController = TextEditingController();
    _skillsController = TextEditingController();
    _locationController = TextEditingController();
    _salaryController = TextEditingController();
    _imagesController = TextEditingController();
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

  Future<void> _submit() async {
    if (_isSubmitting || _isUploadingImages) {
      return;
    }

    final skills = <String>[
      _skillsController.text.trim(),
    ].where((value) => value.isNotEmpty).join(', ');

    setState(() => _isSubmitting = true);

    final isCreated = await widget.onCreate(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      category: (_selectedCategory ?? '').trim(),
      skills: skills,
      location: _locationController.text.trim(),
      salary: _salaryController.text.trim(),
      images: _imagesController.text.trim(),
    );

    if (!mounted) {
      return;
    }

    if (isCreated) {
      _titleController.clear();
      _descriptionController.clear();
      _skillsController.clear();
      _locationController.clear();
      _salaryController.clear();
      _imagesController.clear();
      setState(() {
        _selectedCategory = null;
        _isSubmitting = false;
      });
      return;
    }

    setState(() => _isSubmitting = false);
  }

  Future<void> _pickAndUploadImages() async {
    if (_isUploadingImages) {
      return;
    }

    final user = AuthService.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Your session has expired. Please sign in again.'),
          ),
        );
      return;
    }

    setState(() => _isUploadingImages = true);

    try {
      final uploadedUrls = await StorageService.instance.pickAndUploadImages(
        userId: user.uid,
        folder: 'job_visuals',
        allowMultiple: true,
      );

      if (!mounted || uploadedUrls.isEmpty) {
        return;
      }

      final existingUrls = _imagesController.text
          .split(',')
          .map((value) => value.trim())
          .where((value) => value.isNotEmpty)
          .toList(growable: true);

      existingUrls.addAll(uploadedUrls);

      setState(() {
        _imagesController.text = existingUrls.join(', ');
      });
    } on StorageUploadException catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error.message)));
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Unable to upload images right now.'),
          ),
        );
    } finally {
      if (mounted) {
        setState(() => _isUploadingImages = false);
      }
    }
  }

  int get _imageCount => _imagesController.text
      .split(',')
      .map((value) => value.trim())
      .where((value) => value.isNotEmpty)
      .length;

  InputDecoration _fieldDecoration(String hintText) {
    return InputDecoration(
      hintText: hintText,
      filled: true,
      fillColor: const Color(0xFFF3F6FB),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: DzColors.primary,
          width: 1.3,
        ),
      ),
      hintStyle: const TextStyle(
        color: Color(0xFFB3BAC7),
        fontSize: 15,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom + 108;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FC),
      body: Column(
        children: [
          SafeArea(
            bottom: false,
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(8, 10, 20, 10),
              child: Row(
                children: [
                  IconButton(
                    onPressed: widget.onBack,
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: DzColors.primary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Expanded(
                    child: Text(
                      'Post a Job',
                      style: TextStyle(
                        color: Color(0xFF161B24),
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              key: const PageStorageKey<String>('create-post-tab'),
              padding: EdgeInsets.only(bottom: bottomPadding),
              child: Stack(
                children: [
                  Container(
                    height: 184,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF155EEA), Color(0xFF1BB7F0)],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 26, 18, 0),
                    child: Column(
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(18, 22, 18, 20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x140F172A),
                                blurRadius: 24,
                                offset: Offset(0, 12),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _CreatePostSection(
                                label: 'Job Title',
                                icon: Icons.title_rounded,
                                child: TextField(
                                  controller: _titleController,
                                  decoration: _fieldDecoration(
                                    'e.g. Senior Mason or Electrician',
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              _CreatePostSection(
                                label: 'Job Description',
                                icon: Icons.description_outlined,
                                child: TextField(
                                  controller: _descriptionController,
                                  minLines: 4,
                                  maxLines: 5,
                                  decoration: _fieldDecoration(
                                    'Describe the responsibilities and requirements...',
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              _CreatePostSection(
                                label: 'Category',
                                icon: Icons.category_outlined,
                                child: DropdownButtonFormField<String>(
                                  value: _selectedCategory,
                                  decoration: _fieldDecoration('Choose a category'),
                                  icon: const Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    color: Color(0xFF667085),
                                  ),
                                  dropdownColor: Colors.white,
                                  hint: const Text(
                                    'Choose a category',
                                    style: TextStyle(
                                      color: Color(0xFFB3BAC7),
                                      fontSize: 15,
                                    ),
                                  ),
                                  items: _categories
                                      .map(
                                        (item) => DropdownMenuItem<String>(
                                          value: item,
                                          child: Text(item),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (value) {
                                    setState(() => _selectedCategory = value);
                                  },
                                ),
                              ),
                              const SizedBox(height: 16),
                              _CreatePostSection(
                                label: 'Required Skills',
                                icon: Icons.workspace_premium_outlined,
                                child: TextField(
                                  controller: _skillsController,
                                  decoration: _fieldDecoration(
                                    'e.g. Plumbing, Fast Typing',
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              _CreatePostSection(
                                label: 'Location',
                                icon: Icons.location_on_outlined,
                                child: TextField(
                                  controller: _locationController,
                                  decoration: _fieldDecoration('Algiers, Algeria'),
                                ),
                              ),
                              const SizedBox(height: 16),
                              _CreatePostSection(
                                label: 'Salary Range (DA)',
                                icon: Icons.payments_outlined,
                                child: TextField(
                                  controller: _salaryController,
                                  keyboardType: TextInputType.number,
                                  decoration: _fieldDecoration('e.g. 40,000 - 60,000'),
                                ),
                              ),
                              const SizedBox(height: 16),
                              _CreatePostSection(
                                label: 'Job Visuals (Optional)',
                                icon: Icons.image_outlined,
                                child: _UploadVisualsCard(
                                  imageCount: _imageCount,
                                  onTap: _pickAndUploadImages,
                                  isUploading: _isUploadingImages,
                                ),
                              ),
                              const SizedBox(height: 22),
                              FilledButton(
                                onPressed: _isSubmitting ? null : _submit,
                                style: FilledButton.styleFrom(
                                  backgroundColor: DzColors.primary,
                                  minimumSize: const Size(double.infinity, 56),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                ),
                                child: _isSubmitting
                                    ? const SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.2,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                            Colors.white,
                                          ),
                                        ),
                                      )
                                    : const Text(
                                        'Publish Job Post',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                              ),
                              if (_isSubmitting) ...[
                                const SizedBox(height: 10),
                                const Text(
                                  'Saving to Firebase...',
                                  style: TextStyle(
                                    color: Color(0xFF7E8798),
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 14),
                              const Center(
                                child: Text.rich(
                                  TextSpan(
                                    text: 'By posting, you agree to our ',
                                    style: TextStyle(
                                      color: Color(0xFF7E8798),
                                      fontSize: 13,
                                      height: 1.4,
                                    ),
                                    children: [
                                      TextSpan(
                                        text: 'Employer Terms of Service.',
                                        style: TextStyle(
                                          color: DzColors.primary,
                                          fontWeight: FontWeight.w500,
                                          decoration: TextDecoration.underline,
                                        ),
                                      ),
                                    ],
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        const _EmployerTipCard(),
                      ],
                    ),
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

class _CreatePostSection extends StatelessWidget {
  const _CreatePostSection({
    required this.label,
    required this.icon,
    required this.child,
  });

  final String label;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: const Color(0xFF2D3442),
            ),
            const SizedBox(width: 10),
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFF202532),
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        child,
      ],
    );
  }
}

class _UploadVisualsCard extends StatelessWidget {
  const _UploadVisualsCard({
    required this.imageCount,
    required this.onTap,
    required this.isUploading,
  });

  final int imageCount;
  final VoidCallback onTap;
  final bool isUploading;

  @override
  Widget build(BuildContext context) {
    final subtitle = imageCount == 0
        ? 'Open your files and upload images'
        : '$imageCount image${imageCount == 1 ? '' : 's'} uploaded';

    return InkWell(
      onTap: isUploading ? null : onTap,
      borderRadius: BorderRadius.circular(20),
      child: CustomPaint(
        painter: _DashedBorderPainter(),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 28),
          decoration: BoxDecoration(
            color: const Color(0xFFFBFDFF),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: const BoxDecoration(
                  color: Color(0xFFE7EEFF),
                  shape: BoxShape.circle,
                ),
                child: isUploading
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            DzColors.primary,
                          ),
                        ),
                      )
                    : const Icon(
                        Icons.cloud_upload_rounded,
                        color: DzColors.primary,
                        size: 26,
                      ),
              ),
              const SizedBox(height: 14),
              Text(
                isUploading
                    ? 'Uploading images...'
                    : imageCount == 0
                        ? 'Click to upload images'
                        : 'Add more images',
                style: const TextStyle(
                  color: Color(0xFF202532),
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF8B94A7),
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmployerTipCard extends StatelessWidget {
  const _EmployerTipCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F6FF),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFD4E0FF)),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.lightbulb_rounded,
              color: DzColors.primary,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Employer Tip',
                  style: TextStyle(
                    color: DzColors.primary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Posts with detailed descriptions and images get more qualified applicants.',
                  style: TextStyle(
                    color: Color(0xFF495264),
                    fontSize: 14,
                    height: 1.45,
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

class _DashedBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const borderColor = Color(0xFFB9CAF7);
    const strokeWidth = 1.4;
    const dashWidth = 7.0;
    const dashSpace = 5.0;
    const radius = 20.0;

    final paint = Paint()
      ..color = borderColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final rect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(radius),
    );
    final path = Path()..addRRect(rect);

    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final next = distance + dashWidth;
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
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

    return Column(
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
                options: const ['All', 'Algiers', 'Oran', 'Constantine', 'Setif'],
                onChanged: (value) => setState(() => _location = value),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Expanded(
          child: results.isEmpty
              ? const Center(
                  child: Text(
                    'No search results.',
                    style: TextStyle(color: DzColors.muted),
                  ),
                )
              : ListView.separated(
                  key: const PageStorageKey<String>('search-tab'),
                  itemCount: results.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final result = results[index];
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.94),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: DzColors.border),
                      ),
                      child: result.type == SearchResultType.job
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  result.post!.title,
                                  style: const TextStyle(
                                    color: DzColors.text,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  result.post!.location,
                                  style: const TextStyle(color: DzColors.muted),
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
                                        style: const TextStyle(
                                          color: DzColors.text,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${result.user!.location} · ${result.user!.experience}',
                                        style: const TextStyle(
                                          color: DzColors.muted,
                                          fontSize: 13,
                                        ),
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
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.94),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: DzColors.border),
      ),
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
