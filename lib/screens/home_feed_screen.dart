import 'package:flutter/material.dart';
import 'package:licence/models/social_models.dart';
import 'package:licence/theme/dz_theme.dart';
import 'package:licence/widgets/notification_icon.dart';
import 'package:licence/widgets/post_card.dart';

class HomeFeedScreen extends StatefulWidget {
  const HomeFeedScreen({
    super.key,
    required this.posts,
    required this.isLoading,
    required this.isLoadingMore,
    required this.unreadCount,
    required this.onNotificationTap,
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
  final int unreadCount;
  final VoidCallback onNotificationTap;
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
  final TextEditingController _queryController = TextEditingController();
  String _selectedSkill = 'All';
  String _selectedLocation = 'All';
  String _sortMode = 'Newest';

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
    _queryController.dispose();
    super.dispose();
  }

  void _handleScroll() {
    if (_scrollController.position.pixels >
        _scrollController.position.maxScrollExtent - 320) {
      widget.onLoadMore();
    }
  }

  Future<void> refreshFeed() {
    return widget.onRefresh();
  }

  List<String> get _skills {
    if (widget.posts.isEmpty) {
      return const <String>['All'];
    }
    final items = <String>{'All'};
    for (final post in widget.posts) {
      items.addAll(post.skills.where((skill) => skill.trim().isNotEmpty));
    }
    return items.take(12).toList(growable: false);
  }

  List<String> get _locations {
    if (widget.posts.isEmpty) {
      return const <String>['All'];
    }
    final items = <String>{'All'};
    for (final post in widget.posts) {
      final location = post.location.trim();
      if (location.isNotEmpty) {
        items.add(location);
      }
    }
    return items.toList(growable: false);
  }

  List<JobPost> get _visiblePosts {
    final query = _queryController.text.trim().toLowerCase();

    final posts = widget.posts.where((post) {
      final matchesQuery = query.isEmpty ||
          '${post.title} ${post.description} ${post.location} ${post.skills.join(' ')} ${post.employer.name}'
              .toLowerCase()
              .contains(query);
      final matchesSkill = _selectedSkill == 'All' ||
          post.skills.any(
            (skill) => skill.toLowerCase() == _selectedSkill.toLowerCase(),
          );
      final matchesLocation = _selectedLocation == 'All' ||
          post.location.toLowerCase() == _selectedLocation.toLowerCase();
      return matchesQuery && matchesSkill && matchesLocation;
    }).toList(growable: false);

    if (_sortMode == 'Budget') {
      posts.sort((a, b) => _salaryValue(b.salary).compareTo(_salaryValue(a.salary)));
    }

    return posts;
  }

  bool get _hasActiveFilters {
    return _selectedSkill != 'All' ||
        _selectedLocation != 'All' ||
        _sortMode != 'Newest';
  }

  int _salaryValue(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 0;
    }
    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(digits) ?? 0;
  }

  Future<void> _openFiltersSheet() async {
    var draftSkill = _selectedSkill;
    var draftLocation = _selectedLocation;
    var draftSort = _sortMode;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  14,
                  0,
                  14,
                  MediaQuery.of(context).viewInsets.bottom + 14,
                ),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x1A0F172A),
                        blurRadius: 28,
                        offset: Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 42,
                          height: 4,
                          decoration: BoxDecoration(
                            color: const Color(0xFFD6DDEA),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Filters',
                        style: TextStyle(
                          color: Color(0xFF171C23),
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _HomeFilterDropdown(
                        label: 'Skill',
                        value: draftSkill,
                        options: _skills,
                        onChanged: (value) {
                          setSheetState(() => draftSkill = value);
                        },
                      ),
                      const SizedBox(height: 12),
                      _HomeFilterDropdown(
                        label: 'Location',
                        value: draftLocation,
                        options: _locations,
                        onChanged: (value) {
                          setSheetState(() => draftLocation = value);
                        },
                      ),
                      const SizedBox(height: 12),
                      _HomeFilterDropdown(
                        label: 'Sort',
                        value: draftSort,
                        options: const ['Newest', 'Budget'],
                        onChanged: (value) {
                          setSheetState(() => draftSort = value);
                        },
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                setState(() {
                                  _selectedSkill = 'All';
                                  _selectedLocation = 'All';
                                  _sortMode = 'Newest';
                                });
                                Navigator.of(context).pop();
                              },
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(double.infinity, 52),
                                side: const BorderSide(
                                  color: Color(0xFFD8E0EE),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                              child: const Text('Reset'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton(
                              onPressed: () {
                                setState(() {
                                  _selectedSkill = draftSkill;
                                  _selectedLocation = draftLocation;
                                  _sortMode = draftSort;
                                });
                                Navigator.of(context).pop();
                              },
                              style: FilledButton.styleFrom(
                                backgroundColor: DzColors.primary,
                                minimumSize: const Size(double.infinity, 52),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                              child: const Text('Apply'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final visiblePosts = _visiblePosts;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FC),
      body: Stack(
        children: [
          Positioned(
            top: -120,
            right: -40,
            child: Container(
              width: 220,
              height: 220,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Color(0x1A2563EB), Color(0x052563EB)],
                ),
              ),
            ),
          ),
          SafeArea(
            child: RefreshIndicator(
              onRefresh: widget.onRefresh,
              child: ListView(
                key: const PageStorageKey<String>('home-feed'),
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 120),
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  Row(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x222563EB),
                              blurRadius: 20,
                              offset: Offset(0, 10),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Image.asset(
                            'assets/logo/image.png',
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Khadamati',
                              style: TextStyle(
                                color: Color(0xFF171C23),
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'Discover and manage service opportunities',
                              style: TextStyle(
                                color: Color(0xFF7A8395),
                                fontSize: 13,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                      NotificationIcon(
                        unreadCount: widget.unreadCount,
                        onTap: widget.onNotificationTap,
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x120F172A),
                                blurRadius: 20,
                                offset: Offset(0, 8),
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: _queryController,
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(
                              hintText: 'Search jobs, services...',
                              prefixIcon: Icon(
                                Icons.search_rounded,
                                color: Color(0xFF7A8395),
                              ),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(vertical: 18),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      InkWell(
                        onTap: _openFiltersSheet,
                        borderRadius: BorderRadius.circular(22),
                        child: Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            color: _hasActiveFilters
                                ? DzColors.primary
                                : Colors.white,
                            borderRadius: BorderRadius.circular(22),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x120F172A),
                                blurRadius: 20,
                                offset: Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.tune_rounded,
                            color: _hasActiveFilters
                                ? Colors.white
                                : const Color(0xFF4D5668),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (widget.isLoading && widget.posts.isEmpty) ...[
                    const SizedBox(height: 24),
                    const _HomeSectionHeader(sortMode: 'Newest'),
                    const SizedBox(height: 14),
                    const _HomeCardSkeleton(),
                    const SizedBox(height: 16),
                    const _HomeCardSkeleton(),
                  ] else if (visiblePosts.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    _HomeSectionHeader(sortMode: _sortMode),
                    const SizedBox(height: 14),
                    ...visiblePosts.map(
                      (post) => PostCard(
                        post: post,
                        onLike: () => widget.onLike(post),
                        onSave: () => widget.onSave(post),
                        onCommentTap: () => widget.onCommentTap(post),
                        onMessageTap: () => widget.onMessageTap(post),
                        onEmployerTap: () => widget.onEmployerTap(post),
                      ),
                    ),
                    if (widget.isLoadingMore)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}

class _HomeSectionHeader extends StatelessWidget {
  const _HomeSectionHeader({
    required this.sortMode,
  });

  final String sortMode;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Latest Opportunities',
            style: TextStyle(
              color: Color(0xFF171C23),
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Text(
          'Sort by: $sortMode',
          style: const TextStyle(
            color: Color(0xFF7A8395),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _HomeCardSkeleton extends StatelessWidget {
  const _HomeCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 360,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x120F172A),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
    );
  }
}

class _HomeFilterDropdown extends StatelessWidget {
  const _HomeFilterDropdown({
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x120F172A),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: DropdownButtonFormField<String>(
        value: options.contains(value) ? value : options.first,
        decoration: InputDecoration(
          labelText: label,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 8),
        ),
        icon: const Icon(Icons.keyboard_arrow_down_rounded),
        items: options
            .map(
              (item) => DropdownMenuItem<String>(
                value: item,
                child: Text(
                  item,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            )
            .toList(growable: false),
        onChanged: (nextValue) {
          if (nextValue != null) {
            onChanged(nextValue);
          }
        },
      ),
    );
  }
}
