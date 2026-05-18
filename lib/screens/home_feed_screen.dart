import 'package:flutter/material.dart';
import 'package:licence/models/app_flow.dart';
import 'package:licence/models/job_application.dart';
import 'package:licence/models/social_models.dart';
import 'package:licence/providers/language_providers.dart';
import 'package:licence/theme/dz_theme.dart';
import 'package:licence/widgets/map_location_link.dart';
import 'package:licence/widgets/notification_icon.dart';
import 'package:licence/widgets/post_card.dart';

class HomeFeedScreen extends StatefulWidget {
  const HomeFeedScreen({
    super.key,
    required this.posts,
    this.applications = const <JobApplication>[],
    required this.isLoading,
    this.isLoadingApplications = false,
    required this.isLoadingMore,
    required this.unreadCount,
    required this.onNotificationTap,
    required this.onRefresh,
    required this.onLoadMore,
    required this.onLike,
    required this.onSave,
    required this.onApplyTap,
    required this.onCommentTap,
    required this.onMessageTap,
    required this.onEmployerTap,
    this.onApplicantTap,
    this.onApplicantMessageTap,
    required this.currentUserId,
    required this.currentUserRole,
  });

  final List<JobPost> posts;
  final List<JobApplication> applications;
  final bool isLoading;
  final bool isLoadingApplications;
  final bool isLoadingMore;
  final int unreadCount;
  final VoidCallback onNotificationTap;
  final Future<void> Function() onRefresh;
  final VoidCallback onLoadMore;
  final ValueChanged<JobPost> onLike;
  final ValueChanged<JobPost> onSave;
  final ValueChanged<JobPost> onApplyTap;
  final ValueChanged<JobPost> onCommentTap;
  final ValueChanged<JobPost> onMessageTap;
  final ValueChanged<JobPost> onEmployerTap;
  final ValueChanged<AppUser>? onApplicantTap;
  final ValueChanged<AppUser>? onApplicantMessageTap;
  final String currentUserId;
  final AccountType currentUserRole;

  @override
  State<HomeFeedScreen> createState() => HomeFeedScreenState();
}

class HomeFeedScreenState extends State<HomeFeedScreen>
    with AutomaticKeepAliveClientMixin {
  static const List<String> _builtInCategories = <String>[
    'All',
    'Delivery',
    'Maintenance',
    'Electrical',
    'Construction',
    'Cleaning',
    'Security',
    'Hospitality',
    'Technology',
    'Plumbing',
    'Transport',
    'Design',
  ];

  late final ScrollController _scrollController;
  final TextEditingController _queryController = TextEditingController();
  String _selectedCategory = 'All';
  String _selectedLocation = 'All';
  String _sortMode = 'Newest';
  int _employerTabIndex = 0;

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
    final sourcePosts = widget.currentUserRole == AccountType.poster
        ? widget.posts
              .where((post) => post.employer.id == widget.currentUserId)
              .toList(growable: false)
        : widget.posts;

    final posts = sourcePosts
        .where((post) {
          final matchesQuery =
              query.isEmpty ||
              '${post.title} ${post.description} ${post.location} ${post.skills.join(' ')} ${post.employer.name}'
                  .toLowerCase()
                  .contains(query);
          final matchesCategory =
              _selectedCategory == 'All' ||
              post.skills.any(
                (skill) =>
                    skill.toLowerCase() == _selectedCategory.toLowerCase(),
              );
          final matchesLocation =
              _selectedLocation == 'All' ||
              post.location.toLowerCase() == _selectedLocation.toLowerCase();
          return matchesQuery && matchesCategory && matchesLocation;
        })
        .toList(growable: false);

    if (_sortMode == 'Budget') {
      posts.sort(
        (a, b) => _salaryValue(b.salary).compareTo(_salaryValue(a.salary)),
      );
    }

    return posts;
  }

  List<_ApplicationGroup> get _applicationGroups {
    final query = _queryController.text.trim().toLowerCase();
    final groups = <String, List<JobApplication>>{};
    final titles = <String, String>{};

    for (final application in widget.applications) {
      groups
          .putIfAbsent(application.offerId, () => <JobApplication>[])
          .add(application);
      titles[application.offerId] = application.offerTitle;
    }

    final results = groups.entries
        .map(
          (entry) => _ApplicationGroup(
            offerId: entry.key,
            offerTitle: titles[entry.key] ?? '',
            applications: entry.value,
          ),
        )
        .where((group) {
          if (query.isEmpty) {
            return true;
          }
          final haystack = [
            group.offerTitle,
            ...group.applications.map(
              (application) => application.applicant.name,
            ),
            ...group.applications.map(
              (application) => application.applicant.location,
            ),
          ].join(' ').toLowerCase();
          return haystack.contains(query);
        })
        .toList(growable: false);

    results.sort((a, b) {
      final aLatest = a.applications.first.createdAtMs;
      final bLatest = b.applications.first.createdAtMs;
      return bLatest.compareTo(aLatest);
    });
    return results;
  }

  bool get _hasActiveFilters {
    return _selectedCategory != 'All' ||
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
    final strings = appStringsOf(context);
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
                      Text(
                        strings.filters,
                        style: TextStyle(
                          color: Color(0xFF171C23),
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _HomeFilterDropdown(
                        label: strings.location,
                        value: draftLocation,
                        options: _locations,
                        onChanged: (value) {
                          setSheetState(() => draftLocation = value);
                        },
                      ),
                      const SizedBox(height: 12),
                      _HomeFilterDropdown(
                        label: strings.sort,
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
                                  _selectedCategory = 'All';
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
                              child: Text(strings.reset),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton(
                              onPressed: () {
                                setState(() {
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
                              child: Text(strings.apply),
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
    final applicationGroups = _applicationGroups;
    final strings = appStringsOf(context);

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
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              strings.appName,
                              style: TextStyle(
                                color: Color(0xFF171C23),
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              strings.homeTagline,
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
                      const SizedBox(width: 10),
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
                            decoration: InputDecoration(
                              hintText: strings.searchJobsServices,
                              prefixIcon: const Icon(
                                Icons.search_rounded,
                                color: Color(0xFF7A8395),
                              ),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 18,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (widget.currentUserRole == AccountType.poster) ...[
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF0FB),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _EmployerTabButton(
                              label: strings.activePosts,
                              selected: _employerTabIndex == 0,
                              onTap: () =>
                                  setState(() => _employerTabIndex = 0),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _EmployerTabButton(
                              label: strings.demandsTab,
                              selected: _employerTabIndex == 1,
                              onTap: () =>
                                  setState(() => _employerTabIndex = 1),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  SizedBox(
                    height: 46,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _builtInCategories.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final category = _builtInCategories[index];
                        return _CategoryChip(
                          label: strings.translateCanonicalValue(category),
                          selected: category == _selectedCategory,
                          onTap: () {
                            setState(() => _selectedCategory = category);
                          },
                        );
                      },
                    ),
                  ),
                  if (widget.currentUserRole == AccountType.poster &&
                      _employerTabIndex == 1) ...[
                    const SizedBox(height: 24),
                    _HomeSectionHeader(
                      sortMode: strings.newest,
                      title: strings.applicantsTitle,
                    ),
                    const SizedBox(height: 14),
                    if (widget.isLoadingApplications) ...[
                      const _HomeCardSkeleton(),
                    ] else if (applicationGroups.isNotEmpty) ...[
                      ...applicationGroups.map(
                        (group) => _ApplicationGroupCard(
                          group: group,
                          onApplicantTap: widget.onApplicantTap,
                          onApplicantMessageTap: widget.onApplicantMessageTap,
                        ),
                      ),
                    ],
                  ] else if (widget.isLoading && widget.posts.isEmpty) ...[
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
                        viewerId: widget.currentUserId,
                        viewerRole: widget.currentUserRole,
                        onLike: () => widget.onLike(post),
                        onSave: () => widget.onSave(post),
                        onApplyTap: () => widget.onApplyTap(post),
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
  const _HomeSectionHeader({required this.sortMode, this.title});

  final String sortMode;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final strings = appStringsOf(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            title ?? strings.latestOpportunities,
            style: TextStyle(
              color: Color(0xFF171C23),
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Text(
          strings.sortBy(sortMode),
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

class _EmployerTabButton extends StatelessWidget {
  const _EmployerTabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? DzColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          boxShadow: selected
              ? const [
                  BoxShadow(
                    color: Color(0x261B66F2),
                    blurRadius: 16,
                    offset: Offset(0, 8),
                  ),
                ]
              : const [],
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: selected ? Colors.white : const Color(0xFF3D4657),
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _ApplicationGroup {
  const _ApplicationGroup({
    required this.offerId,
    required this.offerTitle,
    required this.applications,
  });

  final String offerId;
  final String offerTitle;
  final List<JobApplication> applications;
}

class _ApplicationGroupCard extends StatelessWidget {
  const _ApplicationGroupCard({
    required this.group,
    required this.onApplicantTap,
    required this.onApplicantMessageTap,
  });

  final _ApplicationGroup group;
  final ValueChanged<AppUser>? onApplicantTap;
  final ValueChanged<AppUser>? onApplicantMessageTap;

  String _cvLabel(BuildContext context, String? value) {
    final strings = appStringsOf(context);
    final normalizedValue = value?.trim() ?? '';
    if (normalizedValue.isEmpty) {
      return strings.noCvUploadedYet;
    }
    final rawPath = normalizedValue.split('?').first;
    final lastSegment = rawPath.split('/').last;
    return _safeDecodeUriComponent(
      lastSegment,
    ).replaceAll('%2F', '/').replaceAll('%2f', '/').split('/').last;
  }

  String _safeDecodeUriComponent(String value) {
    try {
      return Uri.decodeComponent(value);
    } on FormatException {
      return value;
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = appStringsOf(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x120F172A),
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            group.offerTitle,
            style: const TextStyle(
              color: Color(0xFF171C23),
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            strings.applicantsCount(group.applications.length),
            style: const TextStyle(
              color: Color(0xFF7A8395),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 14),
          ...group.applications.map((application) {
            final applicant = application.applicant;
            final applicantAvatarUrl = applicant.avatarUrl.trim();
            final hasApplicantAvatar =
                applicantAvatarUrl.isNotEmpty &&
                Uri.tryParse(applicantAvatarUrl)?.hasAbsolutePath == true;

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F7FC),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: const Color(0xFFEAF2FF),
                        foregroundImage: hasApplicantAvatar
                            ? NetworkImage(applicantAvatarUrl)
                            : null,
                        onForegroundImageError: (exception, stackTrace) {},
                        child: !hasApplicantAvatar
                            ? const Icon(
                                Icons.person_rounded,
                                size: 22,
                                color: DzColors.primary,
                              )
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              applicant.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF171C23),
                              ),
                            ),
                            const SizedBox(height: 4),
                            MapLocationLink(
                              location: applicant.location,
                              mainAxisSize: MainAxisSize.max,
                              maxWidth: double.infinity,
                              maxLines: isArabic ? 3 : 2,
                              textStyle: const TextStyle(
                                color: Color(0xFF7A8395),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _MiniInfoChip(
                        icon: Icons.work_history_outlined,
                        label: strings.translateCanonicalValue(
                          applicant.experience,
                        ),
                      ),
                      _MiniInfoChip(
                        icon: Icons.picture_as_pdf_outlined,
                        label: _cvLabel(context, applicant.cvFile),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (isArabic)
                    Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: onApplicantTap == null
                                ? null
                                : () => onApplicantTap!(applicant),
                            child: Text(
                              strings.viewProfile,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: onApplicantMessageTap == null
                                ? null
                                : () => onApplicantMessageTap!(applicant),
                            style: FilledButton.styleFrom(
                              backgroundColor: DzColors.primary,
                            ),
                            child: Text(
                              strings.sendMessage,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    )
                  else
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: onApplicantTap == null
                                ? null
                                : () => onApplicantTap!(applicant),
                            child: Text(strings.viewProfile),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton(
                            onPressed: onApplicantMessageTap == null
                                ? null
                                : () => onApplicantMessageTap!(applicant),
                            style: FilledButton.styleFrom(
                              backgroundColor: DzColors.primary,
                            ),
                            child: Text(strings.sendMessage),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _MiniInfoChip extends StatelessWidget {
  const _MiniInfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E6F0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: DzColors.primary),
          const SizedBox(width: 6),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: isArabic ? 120 : 180),
            child: Text(
              label,
              maxLines: isArabic ? 2 : 1,
              overflow: TextOverflow.ellipsis,
              textAlign: isArabic ? TextAlign.right : TextAlign.start,
              style: const TextStyle(
                color: Color(0xFF3D4657),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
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

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            color: selected ? DzColors.primary : Colors.white,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? DzColors.primary : const Color(0xFFE3E8F2),
            ),
            boxShadow: selected
                ? const [
                    BoxShadow(
                      color: Color(0x261B66F2),
                      blurRadius: 18,
                      offset: Offset(0, 8),
                    ),
                  ]
                : const [],
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : const Color(0xFF2C3340),
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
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
    final strings = appStringsOf(context);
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
        initialValue: options.contains(value) ? value : options.first,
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
                  strings.translateCanonicalValue(item),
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
