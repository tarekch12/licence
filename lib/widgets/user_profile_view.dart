import 'package:flutter/material.dart';
import 'package:licence/models/app_flow.dart';
import 'package:licence/models/social_models.dart';
import 'package:licence/theme/dz_theme.dart';
import 'package:licence/widgets/apply_button.dart';
import 'package:licence/widgets/post_card.dart';
import 'package:licence/widgets/profile_header.dart';
import 'package:licence/widgets/profile_tabs.dart';
import 'package:licence/widgets/rating_stars.dart';

class UserProfileView extends StatefulWidget {
  const UserProfileView({
    super.key,
    required this.currentUser,
    required this.user,
    required this.posts,
    required this.savedPosts,
    required this.reviews,
    required this.onMessageTap,
    required this.onShareProfile,
    required this.onEditProfile,
    required this.onAddReview,
    required this.onUploadCv,
    required this.onViewCv,
    required this.onOpenUserProfile,
    required this.onLikePost,
    required this.onCommentPost,
    required this.onSavePost,
    required this.onSharePost,
    required this.onApplyToPost,
    required this.onOpenPostMenuMessage,
    required this.onReportPost,
  });

  final AppUser currentUser;
  final AppUser user;
  final List<JobPost> posts;
  final List<JobPost> savedPosts;
  final List<RatingReview> reviews;
  final VoidCallback onMessageTap;
  final VoidCallback onShareProfile;
  final VoidCallback onEditProfile;
  final void Function(int rating, String comment) onAddReview;
  final VoidCallback onUploadCv;
  final VoidCallback onViewCv;
  final ValueChanged<AppUser> onOpenUserProfile;
  final ValueChanged<JobPost> onLikePost;
  final ValueChanged<JobPost> onCommentPost;
  final ValueChanged<JobPost> onSavePost;
  final ValueChanged<JobPost> onSharePost;
  final ValueChanged<JobPost> onApplyToPost;
  final ValueChanged<JobPost> onOpenPostMenuMessage;
  final ValueChanged<JobPost> onReportPost;

  @override
  State<UserProfileView> createState() => _UserProfileViewState();
}

class _UserProfileViewState extends State<UserProfileView> {
  late String _selectedTab;

  bool get _isOwnProfile => widget.currentUser.id == widget.user.id;
  bool get _isEmployerViewer => widget.currentUser.role == AccountType.poster;
  bool get _isWorkerProfile => widget.user.role == AccountType.candidate;

  List<String> get _tabs => _isOwnProfile
      ? const ['Overview', 'Saved', 'Reviews']
      : const ['Overview', 'Reviews'];

  @override
  void initState() {
    super.initState();
    _selectedTab = _tabs.first;
  }

  @override
  void didUpdateWidget(covariant UserProfileView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user.id != widget.user.id) {
      _selectedTab = _tabs.first;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: PageStorageKey<String>('profile-view-${widget.user.id}'),
      children: [
        ProfileHeader(
          user: widget.user,
          isOwnProfile: _isOwnProfile,
          onMessageTap: widget.onMessageTap,
          onEditTap: widget.onEditProfile,
          onShareTap: widget.onShareProfile,
        ),
        const SizedBox(height: 16),
        ProfileTabs(
          tabs: _tabs,
          selectedTab: _selectedTab,
          onChanged: (value) => setState(() => _selectedTab = value),
        ),
        const SizedBox(height: 16),
        if (_selectedTab == 'Overview') ...[
          if (_isWorkerProfile) _CvSection(
            fileName: widget.user.cvFileName,
            canUpload: _isOwnProfile,
            canView: !_isOwnProfile && _isEmployerViewer && widget.user.cvFileName != null,
            onUploadTap: widget.onUploadCv,
            onViewTap: widget.onViewCv,
          ),
          if (_isWorkerProfile) const SizedBox(height: 16),
          if (widget.posts.isEmpty)
            const _EmptyCard(message: 'No posts yet.')
          else
            ...widget.posts.map(
              (post) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: PostCard(
                  post: post,
                  isWorkerView: widget.currentUser.role == AccountType.candidate,
                  onLike: () => widget.onLikePost(post),
                  onSave: () => widget.onSavePost(post),
                  onCommentTap: () => widget.onCommentPost(post),
                  onMessageTap: () => widget.onOpenPostMenuMessage(post),
                  onShareTap: () => widget.onSharePost(post),
                  onApplyTap: () => widget.onApplyToPost(post),
                  onReportTap: () => widget.onReportPost(post),
                  onEmployerTap: () => widget.onOpenUserProfile(post.employer),
                ),
              ),
            ),
        ],
        if (_selectedTab == 'Saved') ...[
          if (widget.savedPosts.isEmpty)
            const _EmptyCard(message: 'No saved posts yet.')
          else
            ...widget.savedPosts.map(
              (post) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: PostCard(
                  post: post,
                  isWorkerView: widget.currentUser.role == AccountType.candidate,
                  onLike: () => widget.onLikePost(post),
                  onSave: () => widget.onSavePost(post),
                  onCommentTap: () => widget.onCommentPost(post),
                  onMessageTap: () => widget.onOpenPostMenuMessage(post),
                  onShareTap: () => widget.onSharePost(post),
                  onApplyTap: () => widget.onApplyToPost(post),
                  onReportTap: () => widget.onReportPost(post),
                  onEmployerTap: () => widget.onOpenUserProfile(post.employer),
                ),
              ),
            ),
        ],
        if (_selectedTab == 'Reviews') ...[
          _ReviewComposer(onSubmit: widget.onAddReview),
          const SizedBox(height: 12),
          if (widget.reviews.isEmpty)
            const _EmptyCard(message: 'No reviews yet.')
          else
            ...widget.reviews.map(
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
      ],
    );
  }
}

class _CvSection extends StatelessWidget {
  const _CvSection({
    required this.fileName,
    required this.canUpload,
    required this.canView,
    required this.onUploadTap,
    required this.onViewTap,
  });

  final String? fileName;
  final bool canUpload;
  final bool canView;
  final VoidCallback onUploadTap;
  final VoidCallback onViewTap;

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
          Row(
            children: [
              const Icon(Icons.description_outlined, color: DzColors.text),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'CV',
                  style: TextStyle(
                    color: DzColors.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (canView)
                TextButton(
                  onPressed: onViewTap,
                  child: const Text('View CV'),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            fileName ?? 'No CV uploaded yet.',
            style: const TextStyle(color: DzColors.muted),
          ),
          if (canUpload) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onUploadTap,
              icon: const Icon(Icons.upload_file_outlined),
              label: Text(fileName == null ? 'Upload CV' : 'Replace CV'),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReviewComposer extends StatefulWidget {
  const _ReviewComposer({required this.onSubmit});

  final void Function(int rating, String comment) onSubmit;

  @override
  State<_ReviewComposer> createState() => _ReviewComposerState();
}

class _ReviewComposerState extends State<_ReviewComposer> {
  final TextEditingController _controller = TextEditingController();
  int _rating = 5;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    widget.onSubmit(_rating, _controller.text.trim());
    _controller.clear();
    setState(() => _rating = 5);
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
            'Add Review',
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
              hintText: 'Write a comment',
              prefixIcon: Icon(Icons.rate_review_outlined),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _submit,
            child: const Text('Add Review'),
          ),
        ],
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
