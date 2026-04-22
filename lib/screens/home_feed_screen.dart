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
    required this.onEmployerTap,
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
  final ValueChanged<JobPost> onEmployerTap;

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
        itemBuilder: (context, index) => DzSurfaceCard(
          margin: const EdgeInsets.only(bottom: 16),
          borderRadius: 26,
          child: Container(
            height: 320,
            decoration: BoxDecoration(
              color: DzColors.softFill,
              borderRadius: BorderRadius.circular(22),
            ),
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
            SizedBox(height: 120),
            DzSurfaceCard(
              child: Column(
                children: [
                  Icon(
                    Icons.work_outline_rounded,
                    size: 36,
                    color: DzColors.primary,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'No posts yet.',
                    style: TextStyle(
                      color: DzColors.text,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Pull to refresh and check again soon.',
                    style: TextStyle(color: DzColors.muted),
                  ),
                ],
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
            onEmployerTap: () => widget.onEmployerTap(post),
          );
        },
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}
