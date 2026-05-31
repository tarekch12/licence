import 'dart:async';

import 'package:flutter/material.dart';
import 'package:khadamati/core/models/app_flow.dart';
import 'package:khadamati/core/models/firebase_user_profile.dart';
import 'package:khadamati/core/models/job_application.dart';
import 'package:khadamati/core/models/social_models.dart';
import 'package:khadamati/core/providers/language_providers.dart';
import 'package:khadamati/core/routes/app_routes.dart';
import 'package:khadamati/features/messages/screens/chat_screen.dart';
import 'package:khadamati/features/profile/screens/current_user_profile_screen.dart';
import 'package:khadamati/features/home/screens/home_feed_screen.dart';
import 'package:khadamati/features/messages/screens/messages_screen.dart';
import 'package:khadamati/features/notifications/screens/notifications_screen.dart';
import 'package:khadamati/features/home/screens/post_detail_screen.dart';
import 'package:khadamati/features/profile/screens/public_profile_screen.dart';
import 'package:khadamati/features/home/services/application_service.dart';
import 'package:khadamati/features/auth/services/auth_service.dart';
import 'package:khadamati/features/messages/services/conversation_service.dart';
import 'package:khadamati/features/home/services/job_offer_service.dart';
import 'package:khadamati/features/notifications/services/notification_service.dart';
import 'package:khadamati/features/notifications/services/push_notification_service.dart';
import 'package:khadamati/features/profile/services/storage_service.dart';
import 'package:khadamati/features/profile/services/user_profile_service.dart';
import 'package:khadamati/core/theme/app_theme.dart';
import 'package:khadamati/shared/widgets/app_text_field.dart';
import 'package:khadamati/features/shell/widgets/bottom_navbar.dart';
import 'package:khadamati/features/messages/widgets/chat_item.dart';
import 'package:khadamati/features/location/widgets/location_autocomplete_field.dart';
import 'package:khadamati/features/location/widgets/map_location_link.dart';
import 'package:khadamati/features/profile/widgets/profile_header.dart';
import 'package:khadamati/features/profile/widgets/rating_stars.dart';

class AppShellScreen extends StatefulWidget {
  const AppShellScreen({super.key, required this.accountType});

  final AccountType accountType;

  @override
  State<AppShellScreen> createState() => _AppShellScreenState();
}

class _AppShellScreenState extends State<AppShellScreen> {
  final GlobalKey<HomeFeedScreenState> _homeKey =
      GlobalKey<HomeFeedScreenState>();

  late AppUser _currentUser;
  late List<JobPost> _posts;
  late List<JobApplication> _applications;
  late List<AppUser> _workerAccounts;
  late List<AppNotificationItem> _notifications;
  late List<RatingReview> _reviews;
  StreamSubscription<List<AppNotificationItem>>? _notificationsSubscription;

  int _currentIndex = 0;
  bool _isLoadingPosts = true;
  bool _isLoadingApplications = true;
  bool _isLoadingWorkers = true;
  bool _isLoadingMorePosts = false;

  @override
  void initState() {
    super.initState();
    _currentUser = widget.accountType == AccountType.poster
        ? MockSocialData.currentEmployer
        : MockSocialData.currentWorker;
    _posts = [];
    _applications = [];
    _workerAccounts = [];
    _notifications = [];
    _reviews = MockSocialData.buildReviews();
    _notificationsSubscription = NotificationService.instance
        .watchNotifications(_currentUser.id)
        .listen((notifications) {
          if (!mounted) {
            return;
          }
          setState(() => _notifications = notifications);
        });
    _loadPosts();
    _loadApplications();
    if (widget.accountType == AccountType.poster) {
      _loadWorkerAccounts();
    } else {
      _isLoadingWorkers = false;
    }
  }

  @override
  void dispose() {
    _notificationsSubscription?.cancel();
    super.dispose();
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
      _showMessage(appStringsOf(context).unableLoadOffers);
    }
  }

  Future<void> _loadApplications() async {
    try {
      final applications = widget.accountType == AccountType.poster
          ? await ApplicationService.instance.fetchEmployerApplications(
              _currentUser.id,
            )
          : await ApplicationService.instance.fetchApplicantApplications(
              _currentUser.id,
            );
      if (!mounted) {
        return;
      }
      setState(() {
        _applications = applications;
        _isLoadingApplications = false;
      });
      await _refreshCurrentUserProfile();
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() => _isLoadingApplications = false);
      _showMessage(appStringsOf(context).unableLoadApplicationsNow);
    }
  }

  AppUser _mapCandidateProfileToUser(
    FirebaseUserProfile profile, {
    String fallbackAvatarUrl = '',
  }) {
    final avatarUrl = profile.avatarUrl.trim().isEmpty
        ? fallbackAvatarUrl.trim()
        : profile.avatarUrl.trim();
    final categories = List<String>.unmodifiable(profile.categories);
    return AppUser(
      id: profile.uid,
      name: profile.displayName.trim().isEmpty
          ? appStringsOf(context).worker
          : profile.displayName.trim(),
      role: AccountType.candidate,
      avatarUrl: avatarUrl,
      location: profile.location,
      skills: categories,
      experience: profile.experience.trim().isEmpty
          ? appStringsOf(context).professional
          : profile.experience.trim(),
      age: profile.age ?? 0,
      averageRating: profile.averageRating,
      ratingCount: profile.ratingCount,
      completedJobs: profile.completedJobs,
      likes: profile.likes,
      dislikes: profile.dislikes,
      categories: categories,
      cvFile: profile.cvFile,
      email: profile.email,
      phone: profile.phone,
    );
  }

  Future<void> _loadWorkerAccounts() async {
    if (widget.accountType != AccountType.poster) {
      return;
    }

    try {
      final profiles = await UserProfileService.instance
          .fetchCandidateProfiles();
      if (!mounted) {
        return;
      }

      final workers = profiles
          .map(_mapCandidateProfileToUser)
          .toList(growable: false);

      setState(() {
        _workerAccounts = workers;
        _isLoadingWorkers = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() => _isLoadingWorkers = false);
    }
  }

  Future<void> _refreshCurrentUserProfile() async {
    final authUser = AuthService.instance.currentUser;
    if (authUser == null) {
      return;
    }

    final profile = await UserProfileService.instance.fetchProfile(
      authUser.uid,
    );
    if (!mounted || profile == null) {
      return;
    }

    MockSocialData.syncFromFirebaseProfile(
      profile,
      fallbackAvatarUrl: authUser.photoURL ?? '',
    );
    final syncedUser = widget.accountType == AccountType.poster
        ? MockSocialData.currentEmployer
        : MockSocialData.currentWorker;

    setState(() {
      _currentUser = syncedUser;
      _posts = _mergeCurrentUserIntoOwnPosts(_posts);
    });
  }

  Future<void> _refreshPosts() async {
    await _loadPosts();
    await _loadApplications();
    if (widget.accountType == AccountType.poster) {
      await _loadWorkerAccounts();
    }
  }

  void _loadMorePosts() {}

  Future<bool> _createPost({
    required String title,
    required String description,
    required String category,
    required List<String> skills,
    required String location,
    required String salary,
    required String images,
  }) async {
    final strings = appStringsOf(context);
    final user = AuthService.instance.currentUser;
    if (user == null) {
      _showMessage(strings.sessionExpired);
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
      _showMessage(strings.translateJobOfferValidationMessage(error.message));
      return false;
    } catch (_) {
      _showMessage(strings.unablePublishPost);
      return false;
    }
  }

  Future<JobPost?> _updatePost({
    required JobPost post,
    required String title,
    required String description,
    required String category,
    required List<String> skills,
    required String location,
    required String salary,
    required String images,
  }) async {
    final strings = appStringsOf(context);
    final user = AuthService.instance.currentUser;
    if (user == null) {
      _showMessage(strings.sessionExpired);
      return null;
    }

    try {
      final updatedPost = await JobOfferService.instance.updateOffer(
        user: user,
        employer: _currentUser,
        post: post,
        title: title,
        description: description,
        category: category,
        skills: skills,
        location: location,
        salary: salary,
        images: images,
      );
      if (!mounted) {
        return null;
      }
      setState(() {
        _posts = _mergeCurrentUserIntoOwnPosts(
          _posts
              .map((item) => item.id == post.id ? updatedPost : item)
              .toList(growable: false),
        );
      });
      return updatedPost;
    } on JobOfferValidationException catch (error) {
      _showMessage(strings.translateJobOfferValidationMessage(error.message));
      return null;
    } catch (_) {
      _showMessage(strings.unableUpdatePost);
      return null;
    }
  }

  Future<void> _openEditPostSheet(JobPost post) async {
    if (widget.accountType != AccountType.poster ||
        post.employer.id != _currentUser.id) {
      return;
    }

    final titleController = TextEditingController(text: post.title);
    final descriptionController = TextEditingController(text: post.description);
    final locationController = TextEditingController(text: post.location);
    final salaryController = TextEditingController(text: post.salary ?? '');
    final imagesController = TextEditingController(
      text: post.imageUrls.join(', '),
    );
    final skillsController = TextEditingController(
      text: post.skills.skip(1).join(', '),
    );
    var selectedCategory = post.skills.isNotEmpty ? post.skills.first : '';
    var isSaving = false;

    try {
      final updatedPost = await showModalBottomSheet<JobPost>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) {
          return StatefulBuilder(
            builder: (context, setSheetState) {
              final strings = appStringsOf(context);
              final theme = Theme.of(context);
              final textColor =
                  theme.textTheme.bodyLarge?.color ?? DzColors.text;
              final categories = _CreatePostTabState._categories;

              InputDecoration fieldDecoration(String hintText) {
                return InputDecoration(
                  hintText: hintText,
                  filled: true,
                  fillColor: theme.colorScheme.surfaceContainerHighest,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: theme.colorScheme.primary,
                      width: 1.3,
                    ),
                  ),
                );
              }

              Future<void> save() async {
                if (isSaving) {
                  return;
                }
                setSheetState(() => isSaving = true);
                final updated = await _updatePost(
                  post: post,
                  title: titleController.text.trim(),
                  description: descriptionController.text.trim(),
                  category: selectedCategory.trim(),
                  skills: skillsController.text
                      .split(',')
                      .map((item) => item.trim())
                      .where((item) => item.isNotEmpty)
                      .toList(growable: false),
                  location: locationController.text.trim(),
                  salary: salaryController.text.trim(),
                  images: imagesController.text.trim(),
                );
                if (!context.mounted) {
                  return;
                }
                if (updated == null) {
                  setSheetState(() => isSaving = false);
                  return;
                }
                Navigator.of(context).pop(updated);
              }

              return SafeArea(
                top: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    0,
                    16,
                    MediaQuery.of(context).viewInsets.bottom + 16,
                  ),
                  child: Container(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(context).size.height * 0.9,
                    ),
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: theme.cardColor,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  strings.editPost,
                                  style: TextStyle(
                                    color: textColor,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: isSaving
                                    ? null
                                    : () => Navigator.of(context).pop(),
                                icon: const Icon(Icons.close_rounded),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: titleController,
                            decoration: fieldDecoration(strings.jobTitleHint),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: descriptionController,
                            minLines: 4,
                            maxLines: 5,
                            decoration: fieldDecoration(
                              strings.jobDescriptionHint,
                            ),
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            initialValue: categories.contains(selectedCategory)
                                ? selectedCategory
                                : null,
                            decoration: fieldDecoration(
                              strings.chooseCategory,
                            ),
                            items: categories
                                .map(
                                  (item) => DropdownMenuItem<String>(
                                    value: item,
                                    child: Text(
                                      strings.translateCategory(item),
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: isSaving
                                ? null
                                : (value) => setSheetState(
                                      () => selectedCategory = value ?? '',
                                    ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: skillsController,
                            decoration: fieldDecoration(
                              strings.requiredSkillsHint,
                            ),
                          ),
                          const SizedBox(height: 12),
                          LocationAutocompleteField(
                            controller: locationController,
                            label: strings.location,
                            hint: strings.cityCountry,
                            icon: Icons.location_on_outlined,
                            showLabel: false,
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: salaryController,
                            keyboardType: TextInputType.number,
                            decoration: fieldDecoration(
                              strings.salaryRangeHint,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: imagesController,
                            minLines: 2,
                            maxLines: 3,
                            decoration: fieldDecoration(
                              strings.openFilesUploadImages,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: isSaving
                                      ? null
                                      : () => Navigator.of(context).pop(),
                                  style: OutlinedButton.styleFrom(
                                    minimumSize:
                                        const Size(double.infinity, 52),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  child: Text(strings.cancel),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: FilledButton(
                                  onPressed: isSaving ? null : save,
                                  style: FilledButton.styleFrom(
                                    minimumSize:
                                        const Size(double.infinity, 52),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  child: isSaving
                                      ? SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                              theme.colorScheme.onPrimary,
                                            ),
                                          ),
                                        )
                                      : Text(strings.updatePost),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      );

      if (updatedPost != null) {
        _showMessage(appStringsOf(context).postUpdated);
      }
    } finally {
      titleController.dispose();
      descriptionController.dispose();
      locationController.dispose();
      salaryController.dispose();
      imagesController.dispose();
      skillsController.dispose();
    }
  }

  Future<void> _deletePost(JobPost post) async {
    if (widget.accountType != AccountType.poster ||
        post.employer.id != _currentUser.id) {
      return;
    }

    final strings = appStringsOf(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.deletePost),
        content: Text(strings.confirmDeletePost),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: DzColors.danger),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(strings.deletePost),
          ),
        ],
      ),
    );

    if (confirmed != true) {
      return;
    }

    final user = AuthService.instance.currentUser;
    if (user == null) {
      _showMessage(strings.sessionExpired);
      return;
    }

    try {
      await JobOfferService.instance.deleteOffer(user: user, post: post);
      if (!mounted) {
        return;
      }
      setState(() {
        _posts = _posts
            .where((item) => item.id != post.id)
            .toList(growable: false);
        _applications = _applications
            .where((application) => application.offerId != post.id)
            .toList(growable: false);
      });
      _showMessage(strings.postDeleted);
    } on JobOfferValidationException catch (error) {
      _showMessage(strings.translateJobOfferValidationMessage(error.message));
    } catch (_) {
      _showMessage(strings.unableDeletePost);
    }
  }

  int get _unreadNotifications =>
      _notifications.where((item) => !item.isRead).length;

  List<JobPost> get _savedPosts =>
      _posts.where((post) => post.isSaved).toList(growable: false);

  List<BottomNavbarItem> get _navItems {
    final strings = appStringsOf(context);
    final items = <BottomNavbarItem>[
      BottomNavbarItem(
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
        label: strings.homeNav,
      ),
      BottomNavbarItem(
        icon: Icons.chat_bubble_outline_rounded,
        activeIcon: Icons.chat_bubble_rounded,
        label: strings.messagesNav,
      ),
    ];

    if (widget.accountType == AccountType.poster) {
      items.add(
        BottomNavbarItem(
          icon: Icons.add_box_outlined,
          activeIcon: Icons.add_box_rounded,
          label: strings.addNav,
        ),
      );
    }

    items.add(
      BottomNavbarItem(
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
        label: strings.profileNav,
      ),
    );

    return items;
  }

  Future<void> _openNotifications() async {
    await NotificationService.instance.markAllRead(_currentUser.id);

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NotificationsScreen(notifications: _notifications),
      ),
    );
  }

  void _toggleLike(JobPost post) {
    if (widget.accountType != AccountType.candidate ||
        post.employer.id == _currentUser.id) {
      return;
    }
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
    if (widget.accountType != AccountType.candidate ||
        post.employer.id == _currentUser.id) {
      return;
    }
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
    if (user.id == _currentUser.id) {
      setState(() => _currentIndex = _navItems.length - 1);
      return;
    }

    final canMessage =
        widget.accountType == AccountType.candidate &&
        user.id != _currentUser.id;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PublicProfileScreen(
          user: user,
          posts: _posts.where((post) => post.employer.id == user.id).toList(),
          reviews: _reviews,
          onMessageTap: canMessage
              ? () => _openConversationWithUser(user)
              : null,
        ),
      ),
    );
  }

  Future<void> _acceptApplicant(JobApplication application) async {
    try {
      await ApplicationService.instance.acceptApplication(application);
      if (!mounted) {
        return;
      }
      _showMessage(appStringsOf(context).applicationAccepted);
      await _loadApplications();
    } catch (_) {
      if (!mounted) {
        return;
      }
      _showMessage(appStringsOf(context).unableLoadApplicationsNow);
    }
  }

  Future<void> _endWorkForApplicant(JobApplication application) async {
    final strings = appStringsOf(context);
    final recommended = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(strings.recommendWorker),
          content: Text(strings.recommendWorkerSubtitle),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(strings.doNotRecommend),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(strings.recommend),
            ),
          ],
        );
      },
    );

    if (recommended == null) {
      return;
    }

    try {
      await ApplicationService.instance.completeApplication(
        application: application,
        recommended: recommended,
      );
      if (!mounted) {
        return;
      }
      _showMessage(strings.applicationCompleted);
      await _loadApplications();
    } catch (_) {
      if (!mounted) {
        return;
      }
      _showMessage(strings.unableLoadApplicationsNow);
    }
  }

  void _openPostDetail(JobPost post) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => PostDetailScreen(post: post)),
    );
  }

  void _showComments(JobPost post) {
    final strings = appStringsOf(context);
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
                Text(
                  strings.comments,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                _CommentRow(
                  name: 'Imane T.',
                  text: strings.commentSampleQuestion,
                ),
                _CommentRow(
                  name: 'Nassim H.',
                  text: strings.commentSampleAvailability,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: TextEditingController(),
                  label: strings.comment,
                  hint: strings.writeMessage,
                  icon: Icons.mode_comment_outlined,
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(strings.postComment),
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
      final conversationId = await ConversationService.instance
          .ensureConversation(currentUser: _currentUser, peer: user);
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
      _showMessage(appStringsOf(context).unableOpenConversation);
    }
  }

  void _navigateToMessagesWith(JobPost post) {
    if (widget.accountType != AccountType.candidate ||
        post.employer.id == _currentUser.id) {
      return;
    }
    _openConversationWithUser(post.employer);
  }

  Future<void> _applyToPost(JobPost post) async {
    if (widget.accountType != AccountType.candidate ||
        post.employer.id == _currentUser.id) {
      return;
    }

    try {
      await ApplicationService.instance.submitApplication(
        post: post,
        applicant: _currentUser,
      );
      await _loadApplications();
      final conversationId = await ConversationService.instance
          .ensureConversation(currentUser: _currentUser, peer: post.employer);
      final strings = appStringsOf(context);
      final applyMessage = strings.isArabic
          ? 'مرحبا، أريد التقدم لهذه الوظيفة: "${post.title}".'
          : 'Hello, I want to apply for "${post.title}".';

      await ConversationService.instance.sendMessage(
        conversationId: conversationId,
        currentUser: _currentUser,
        peer: post.employer,
        text: applyMessage,
      );

      if (!mounted) {
        return;
      }

      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ChatScreen(
            conversationId: conversationId,
            currentUser: _currentUser,
            peer: post.employer,
          ),
        ),
      );
    } catch (_) {
      _showMessage(appStringsOf(context).unableOpenConversation);
    }
  }

  List<Widget> get _pages {
    final pages = <Widget>[
      HomeFeedScreen(
        key: _homeKey,
        posts: _posts,
        workerAccounts: _workerAccounts,
        applications: _applications,
        isLoading: _isLoadingPosts,
        isLoadingApplications: _isLoadingApplications,
        isLoadingWorkers: _isLoadingWorkers,
        isLoadingMore: _isLoadingMorePosts,
        unreadCount: _unreadNotifications,
        currentUserId: _currentUser.id,
        currentUserRole: widget.accountType,
        onNotificationTap: _openNotifications,
        onRefresh: _refreshPosts,
        onLoadMore: _loadMorePosts,
        onLike: _toggleLike,
        onSave: _toggleSave,
        onApplyTap: _applyToPost,
        onCommentTap: _showComments,
        onMessageTap: _navigateToMessagesWith,
        onEmployerTap: (post) => _openPublicProfile(post.employer),
        onEditPost: _openEditPostSheet,
        onDeletePost: _deletePost,
        onApplicantTap: _openPublicProfile,
        onApplicantMessageTap: _openConversationWithUser,
        onAcceptApplication: _acceptApplicant,
        onCompleteApplication: _endWorkForApplicant,
      ),
      MessagesScreen(currentUser: _currentUser),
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
        posts: _posts
            .where((post) => post.employer.id == _currentUser.id)
            .toList(),
        savedPosts: _savedPosts,
        reviews: _reviews,
        onUserChanged: _updateCurrentUser,
        onLogoutTap: () {
          _logoutToSignUp();
        },
        onSavedPostTap: _openPostDetail,
      ),
    );

    return pages;
  }

  void _handleNavTap(int index) {
    setState(() => _currentIndex = index);
    if (index == 0) {
      _loadApplications();
    }
  }

  void _handleNavDoubleTap(int index) {
    if (index == 0) {
      _homeKey.currentState?.refreshFeed();
    }
  }

  Future<void> _logoutToSignUp() async {
    try {
      await PushNotificationService.instance.removeCurrentToken();
      await AuthService.instance.signOut();
      if (!mounted) {
        return;
      }
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(AppRoutes.sessionGate, (route) => false);
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(appStringsOf(context).unableLogoutNow)),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: _currentIndex, children: _pages),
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
  const _MessagesTab({required this.conversations, required this.onOpenChat});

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
  const _CreatePostTab({required this.onCreate, required this.onBack});

  final Future<bool> Function({
    required String title,
    required String description,
    required String category,
    required List<String> skills,
    required String location,
    required String salary,
    required String images,
  })
  onCreate;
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

  static const Map<String, List<String>> _skillOptionsByCategory = {
    'Construction': [
      'Electrical',
      'Safety',
      'Welding',
      'Painting',
      'Finishing',
      'Repair',
    ],
    'Maintenance': [
      'Maintenance',
      'Repair',
      'Troubleshooting',
      'Electrical',
      'Plumbing',
    ],
    'Cleaning': ['Cleaning', 'Housekeeping', 'Laundry', 'Customer Service'],
    'Delivery': ['Delivery', 'Transport', 'Customer Service', 'Teamwork'],
    'Security': ['Security', 'Safety', 'Teamwork', 'Site Ops'],
    'Hospitality': ['Hospitality', 'Events', 'Customer Service', 'Teamwork'],
    'Technology': ['Technology', 'Design', 'Marketing', 'Troubleshooting'],
    'Other': ['Customer Service', 'Teamwork', 'Transport', 'Design'],
  };

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _locationController;
  late final TextEditingController _salaryController;
  late final TextEditingController _imagesController;
  String? _selectedCategory;
  final Set<String> _selectedSkills = <String>{};
  bool _isSubmitting = false;
  bool _isUploadingImages = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _descriptionController = TextEditingController();
    _locationController = TextEditingController();
    _salaryController = TextEditingController();
    _imagesController = TextEditingController();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _salaryController.dispose();
    _imagesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting || _isUploadingImages) {
      return;
    }

    setState(() => _isSubmitting = true);

    final isCreated = await widget.onCreate(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      category: (_selectedCategory ?? '').trim(),
      skills: _selectedSkills.toList(growable: false),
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
      _locationController.clear();
      _salaryController.clear();
      _imagesController.clear();
      setState(() {
        _selectedCategory = null;
        _selectedSkills.clear();
        _isSubmitting = false;
      });
      return;
    }

    setState(() => _isSubmitting = false);
  }

  Future<void> _pickAndUploadImages() async {
    final strings = appStringsOf(context);
    if (_isUploadingImages) {
      return;
    }

    final user = AuthService.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(strings.sessionExpired)));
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
        ..showSnackBar(
          SnackBar(
            content: Text(strings.translateStorageMessage(error.message)),
          ),
        );
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(strings.unableUploadImagesNow)));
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

  List<String> get _skillOptions {
    return _skillOptionsByCategory[_selectedCategory] ?? const <String>[];
  }

  InputDecoration _fieldDecoration(String hintText) {
    final theme = Theme.of(context);
    final fillColor = theme.colorScheme.surfaceContainerHighest;
    final hintColor = theme.textTheme.bodyMedium?.color ?? DzColors.muted;

    return InputDecoration(
      hintText: hintText,
      filled: true,
      fillColor: fillColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
        borderSide: BorderSide(color: theme.colorScheme.primary, width: 1.3),
      ),
      hintStyle: TextStyle(color: hintColor, fontSize: 15),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom + 108;
    final strings = appStringsOf(context);
    final theme = Theme.of(context);
    final scaffoldBg = theme.scaffoldBackgroundColor;
    final topGradientStart = theme.colorScheme.primary;
    final topGradientEnd = theme.colorScheme.primaryContainer;
    final cardColor = theme.cardColor;
    final cardBorder = theme.dividerColor;
    final titleColor =
        theme.textTheme.titleLarge?.color ?? theme.textTheme.bodyLarge?.color;

    return Scaffold(
      backgroundColor: scaffoldBg,
      body: Column(
        children: [
          SafeArea(
            bottom: false,
            child: Container(
              color: cardColor,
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
                  Expanded(
                    child: Text(
                      strings.postAJob,
                      style: TextStyle(
                        color: titleColor,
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
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [topGradientStart, topGradientEnd],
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
                            color: cardColor,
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
                                label: strings.jobTitle,
                                icon: Icons.title_rounded,
                                child: TextField(
                                  controller: _titleController,
                                  decoration: _fieldDecoration(
                                    strings.jobTitleHint,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              _CreatePostSection(
                                label: strings.jobDescription,
                                icon: Icons.description_outlined,
                                child: TextField(
                                  controller: _descriptionController,
                                  minLines: 4,
                                  maxLines: 5,
                                  decoration: _fieldDecoration(
                                    strings.jobDescriptionHint,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              _CreatePostSection(
                                label: strings.category,
                                icon: Icons.category_outlined,
                                child: DropdownButtonFormField<String>(
                                  initialValue: _selectedCategory,
                                  decoration: _fieldDecoration(
                                    strings.chooseCategory,
                                  ),
                                  icon: Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    color:
                                        theme.textTheme.bodyMedium?.color
                                            ?.withOpacity(0.8) ??
                                        DzColors.muted,
                                  ),
                                  dropdownColor: cardColor,
                                  hint: Text(
                                    strings.chooseCategory,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.textTheme.bodyMedium?.color
                                          ?.withOpacity(0.7),
                                      fontSize: 15,
                                    ),
                                  ),
                                  items: _categories
                                      .map(
                                        (item) => DropdownMenuItem<String>(
                                          value: item,
                                          child: Text(
                                            strings.translateCategory(item),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (value) {
                                    setState(() {
                                      _selectedCategory = value;
                                      _selectedSkills.clear();
                                    });
                                  },
                                ),
                              ),
                              const SizedBox(height: 16),
                              _CreatePostSection(
                                label: strings.requiredSkills,
                                icon: Icons.workspace_premium_outlined,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      strings.selectedCountLabel(
                                        _selectedSkills.length,
                                        5,
                                      ),
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: theme
                                                .textTheme
                                                .bodySmall
                                                ?.color
                                                ?.withOpacity(0.8),
                                            fontSize: 13,
                                          ),
                                    ),
                                    const SizedBox(height: 10),
                                    if (_selectedCategory == null)
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          color: theme
                                              .colorScheme
                                              .surfaceContainerHighest,
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                        ),
                                        child: Text(
                                          strings.chooseCategory,
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                                color: theme
                                                    .textTheme
                                                    .bodyMedium
                                                    ?.color
                                                    ?.withOpacity(0.7),
                                                fontSize: 15,
                                              ),
                                        ),
                                      )
                                    else
                                      Wrap(
                                        spacing: 10,
                                        runSpacing: 10,
                                        children: _skillOptions.map((skill) {
                                          final isSelected = _selectedSkills
                                              .contains(skill);
                                          return FilterChip(
                                            label: Text(
                                              strings.translateCanonicalValue(
                                                skill,
                                              ),
                                            ),
                                            selected: isSelected,
                                            onSelected: (selected) {
                                              setState(() {
                                                if (selected) {
                                                  if (_selectedSkills.length >=
                                                      5) {
                                                    ScaffoldMessenger.of(
                                                        context,
                                                      )
                                                      ..hideCurrentSnackBar()
                                                      ..showSnackBar(
                                                        SnackBar(
                                                          content: Text(
                                                            strings
                                                                .selectUpToFiveOnly,
                                                          ),
                                                        ),
                                                      );
                                                    return;
                                                  }
                                                  _selectedSkills.add(skill);
                                                } else {
                                                  _selectedSkills.remove(skill);
                                                }
                                              });
                                            },
                                          );
                                        }).toList(),
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              _CreatePostSection(
                                label: strings.location,
                                icon: Icons.location_on_outlined,
                                child: LocationAutocompleteField(
                                  controller: _locationController,
                                  label: strings.location,
                                  hint: strings.cityCountry,
                                  icon: Icons.location_on_outlined,
                                  showLabel: false,
                                ),
                              ),
                              const SizedBox(height: 16),
                              _CreatePostSection(
                                label: strings.salaryRangeDa,
                                icon: Icons.payments_outlined,
                                child: TextField(
                                  controller: _salaryController,
                                  keyboardType: TextInputType.number,
                                  decoration: _fieldDecoration(
                                    strings.salaryRangeHint,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              _CreatePostSection(
                                label: strings.jobVisualsOptional,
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
                                  backgroundColor: theme.colorScheme.primary,
                                  minimumSize: const Size(double.infinity, 56),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                ),
                                child: _isSubmitting
                                    ? SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.2,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                theme.colorScheme.onPrimary,
                                              ),
                                        ),
                                      )
                                    : Text(
                                        strings.publishJobPost,
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w700,
                                              color:
                                                  theme.colorScheme.onPrimary,
                                            ),
                                      ),
                              ),
                              if (_isSubmitting) ...[
                                const SizedBox(height: 10),
                                Text(
                                  strings.savingToFirebase,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.textTheme.bodySmall?.color
                                        ?.withOpacity(0.7),
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        // const SizedBox(height: 24),
                        // const _EmployerTipCard(),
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
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: theme.iconTheme.color),
            const SizedBox(width: 10),
            Text(
              label,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.textTheme.bodyLarge?.color,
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
    final theme = Theme.of(context);
    final strings = appStringsOf(context);
    final subtitle = imageCount == 0
        ? strings.openFilesUploadImages
        : strings.imageCountUploaded(imageCount);

    return InkWell(
      onTap: isUploading ? null : onTap,
      borderRadius: BorderRadius.circular(20),
      child: CustomPaint(
        painter: _DashedBorderPainter(borderColor: theme.dividerColor),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 28),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: isUploading
                    ? Padding(
                        padding: const EdgeInsets.all(12),
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            theme.colorScheme.primary,
                          ),
                        ),
                      )
                    : Icon(
                        Icons.cloud_upload_rounded,
                        color: theme.colorScheme.primary,
                        size: 26,
                      ),
              ),
              const SizedBox(height: 14),
              Text(
                isUploading
                    ? strings.uploadingImages
                    : imageCount == 0
                    ? strings.clickToUploadImages
                    : strings.addMoreImages,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.textTheme.titleMedium?.color,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.textTheme.bodySmall?.color?.withOpacity(0.7),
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
    final theme = Theme.of(context);
    final strings = appStringsOf(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.lightbulb_rounded,
              color: theme.colorScheme.primary,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.employerTipTitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  strings.employerTipBody,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.textTheme.bodyMedium?.color?.withOpacity(0.8),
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
  const _DashedBorderPainter({required this.borderColor});

  final Color borderColor;

  @override
  void paint(Canvas canvas, Size size) {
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
          _experience == 'All' ||
          normalized.contains(_experience.toLowerCase());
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
                  'Cleaning',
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
                  'Setif',
                ],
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
                                  backgroundImage: NetworkImage(
                                    result.user!.avatarUrl,
                                  ),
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
                                            .map(
                                              (skill) =>
                                                  Chip(label: Text(skill)),
                                            )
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
                  style: const TextStyle(color: DzColors.muted, height: 1.4),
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
          MapLocationLink(
            location: post.location,
            textStyle: const TextStyle(color: DzColors.muted),
          ),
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
            style: TextStyle(color: DzColors.text, fontWeight: FontWeight.w700),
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
      initialValue: value,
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
  const _CommentRow({required this.name, required this.text});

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
        style: const TextStyle(color: DzColors.muted, fontSize: 14),
      ),
    );
  }
}
