import 'package:flutter/material.dart';
import 'package:licence/models/social_models.dart';
import 'package:licence/theme/dz_theme.dart';
import 'package:licence/widgets/post_card.dart';

class HomeFeedScreen extends StatefulWidget {
  const HomeFeedScreen({
    super.key,
    required this.posts,
    required this.isLoading,
    required this.isLoadingMore,
    required this.onRefresh,
    required this.onLoadMore,
    required this.onLike,
    required this.onSave,
    required this.onCommentTap,
    required this.onMessageTap,
    required this.onShareTap,
    required this.onApplyTap,
    required this.onReportTap,
    required this.onEmployerTap,
    required this.isWorkerView,
  });

  final List<JobPost> posts;
  final bool isLoading;
  final bool isLoadingMore;
  final Future<void> Function() onRefresh;
  final VoidCallback onLoadMore;
  final ValueChanged<JobPost> onLike;
  final ValueChanged<JobPost> onSave;
  final ValueChanged<JobPost> onCommentTap;
  final ValueChanged<JobPost> onMessageTap;
  final ValueChanged<JobPost> onShareTap;
  final ValueChanged<JobPost> onApplyTap;
  final ValueChanged<JobPost> onReportTap;
  final ValueChanged<JobPost> onEmployerTap;
  final bool isWorkerView;

  @override
  State<HomeFeedScreen> createState() => HomeFeedScreenState();
}

class HomeFeedScreenState extends State<HomeFeedScreen>
    with AutomaticKeepAliveClientMixin {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_handleScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_handleScroll)
      ..dispose();
    super.dispose();
  }

  void _handleScroll() {
    if (_scrollController.position.pixels >
        _scrollController.position.maxScrollExtent - 400) {
      widget.onLoadMore();
    }
  }

  Future<void> refreshFeed() {
    return widget.onRefresh();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    if (widget.isLoading && widget.posts.isEmpty) {
      return ListView.builder(
        key: const PageStorageKey<String>('home-feed-skeleton'),
        itemCount: 4,
        itemBuilder: (context, index) => Container(
          height: 320,
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9),
            borderRadius: BorderRadius.circular(24),
          ),
        ),
      );
    }

    if (widget.posts.isEmpty) {
      return RefreshIndicator(
        onRefresh: widget.onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 180),
            Center(
              child: Text(
                'No posts yet.',
                style: TextStyle(color: DzColors.muted),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: ListView.builder(
        key: const PageStorageKey<String>('home-feed'),
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: widget.posts.length + 1,
        itemBuilder: (context, index) {
          if (index == widget.posts.length) {
            return widget.isLoadingMore
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child:
                        Center(child: CircularProgressIndicator(strokeWidth: 2)),
                  )
                : const SizedBox(height: 24);
          }

          final post = widget.posts[index];
          return PostCard(
            post: post,
            onLike: () => widget.onLike(post),
            onSave: () => widget.onSave(post),
            onCommentTap: () => widget.onCommentTap(post),
            onMessageTap: () => widget.onMessageTap(post),
            onShareTap: () => widget.onShareTap(post),
            onApplyTap: () => widget.onApplyTap(post),
            onReportTap: () => widget.onReportTap(post),
            onEmployerTap: () => widget.onEmployerTap(post),
            isWorkerView: widget.isWorkerView,
          );
        },
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}
