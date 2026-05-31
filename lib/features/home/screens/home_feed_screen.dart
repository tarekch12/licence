import 'package:flutter/material.dart';
import 'package:khadamati/core/models/app_flow.dart';
import 'package:khadamati/core/models/job_application.dart';
import 'package:khadamati/core/models/social_models.dart';
import 'package:khadamati/core/providers/language_providers.dart';
import 'package:khadamati/core/theme/app_theme.dart';
import 'package:khadamati/features/location/widgets/map_location_link.dart';
import 'package:khadamati/features/home/widgets/notification_icon.dart';
import 'package:khadamati/features/home/widgets/post_card.dart';

class HomeFeedScreen extends StatefulWidget {
  const HomeFeedScreen({
    super.key,
    required this.posts,
    this.workerAccounts = const <AppUser>[],
    this.applications = const <JobApplication>[],
    required this.isLoading,
    this.isLoadingApplications = false,
    this.isLoadingWorkers = false,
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
    this.onEditPost,
    this.onDeletePost,
    this.onApplicantTap,
    this.onApplicantMessageTap,
    this.onAcceptApplication,
    this.onCompleteApplication,
    required this.currentUserId,
    required this.currentUserRole,
  });

  final List<JobPost> posts;
  final List<AppUser> workerAccounts;
  final List<JobApplication> applications;
  final bool isLoading;
  final bool isLoadingApplications;
  final bool isLoadingWorkers;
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
  final ValueChanged<JobPost>? onEditPost;
  final ValueChanged<JobPost>? onDeletePost;
  final ValueChanged<AppUser>? onApplicantTap;
  final ValueChanged<AppUser>? onApplicantMessageTap;
  final Future<void> Function(JobApplication)? onAcceptApplication;
  final Future<void> Function(JobApplication)? onCompleteApplication;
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
  _EmployerBrowseTarget _employerBrowseTarget = _EmployerBrowseTarget.posts;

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

  String _normalizeLocation(String location) {
    return location.trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  String _provinceFromLocation(String location) {
    final normalized = _normalizeLocation(location);
    return normalized.split(',').first.trim();
  }

  static const List<String> _algerianProvinces = [
    'Adrar',
    'Chlef',
    'Laghouat',
    'Oum El Bouaghi',
    'Batna',
    'Béjaïa',
    'Biskra',
    'Béchar',
    'Blida',
    'Bouira',
    'Tamanrasset',
    'Tébessa',
    'Tlemcen',
    'Tiaret',
    'Tizi Ouzou',
    'Algiers',
    'Djelfa',
    'Jijel',
    'Sétif',
    'Saïda',
    'Skikda',
    'Sidi Bel Abbès',
    'Annaba',
    'Guelma',
    'Constantine',
    'Médéa',
    'Mostaganem',
    "M'Sila",
    'Mascara',
    'Ouargla',
    'El Bayadh',
    'Illizi',
    'Bordj Bou Arréridj',
    'Boumerdès',
    'El Tarf',
    'Tindouf',
    'Tissemsilt',
    'El Oued',
    'Khenchela',
    'Souk Ahras',
    'Tipaza',
    'Mila',
    'Aïn Defla',
    'Naâma',
    'Aïn Témouchent',
    'Ghardaïa',
    'Relizane',
    "El M'Ghair",
    'El Meniaa',
    'Ouled Djellal',
    'Boughezoul',
    'Béni Abbès',
    'Timimoun',
    'Bordj Badji Mokhtar',
    'In Salah',
    'In Guezzam',
    'Touggourt',
    'Djanet',
  ];

  List<String> get _locations {
    final locationsList = <String>['All'];
    locationsList.addAll(_algerianProvinces);
    return locationsList;
  }

  List<JobPost> get _visiblePosts {
    final query = _queryController.text.trim().toLowerCase();
    final sourcePosts = widget.posts;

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
          final normalizedPostProvince = _provinceFromLocation(
            post.location,
          ).toLowerCase();
          final normalizedSelectedLocation = _normalizeLocation(
            _selectedLocation,
          ).toLowerCase();
          final matchesLocation =
              _selectedLocation == 'All' ||
              normalizedPostProvince == normalizedSelectedLocation;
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

  List<AppUser> get _visibleWorkers {
    final query = _queryController.text.trim().toLowerCase();

    return widget.workerAccounts
        .where((worker) {
          final matchesQuery =
              query.isEmpty ||
              '${worker.name} ${worker.location} ${worker.categories.join(' ')} ${worker.skills.join(' ')}'
                  .toLowerCase()
                  .contains(query);
          final matchesCategory =
              _selectedCategory == 'All' ||
              worker.categories.any(
                (category) =>
                    category.toLowerCase() == _selectedCategory.toLowerCase(),
              ) ||
              worker.skills.any(
                (skill) =>
                    skill.toLowerCase() == _selectedCategory.toLowerCase(),
              );
          final normalizedWorkerProvince = _provinceFromLocation(
            worker.location,
          ).toLowerCase();
          final normalizedSelectedLocation = _normalizeLocation(
            _selectedLocation,
          ).toLowerCase();
          final matchesLocation =
              _selectedLocation == 'All' ||
              normalizedWorkerProvince == normalizedSelectedLocation;
          return matchesQuery && matchesCategory && matchesLocation;
        })
        .toList(growable: false);
  }

  List<_ApplicationGroup> get _applicationGroups {
    final query = _queryController.text.trim().toLowerCase();
    final groups = <String, List<JobApplication>>{};
    final ownPosts = widget.posts
        .where((post) => post.employer.id == widget.currentUserId)
        .toList(growable: false);
    final titles = <String, String>{
      for (final post in ownPosts) post.id: post.title,
    };

    for (final application in widget.applications) {
      groups
          .putIfAbsent(application.offerId, () => <JobApplication>[])
          .add(application);
      titles[application.offerId] =
          titles[application.offerId]?.trim().isNotEmpty == true
          ? titles[application.offerId]!
          : application.offerTitle;
    }

    final orderedOfferIds = <String>[
      ...ownPosts.map((post) => post.id),
      ...groups.keys.where(
        (offerId) => ownPosts.every((post) => post.id != offerId),
      ),
    ];

    final results = orderedOfferIds
        .map(
          (offerId) => _ApplicationGroup(
            offerId: offerId,
            offerTitle: titles[offerId] ?? '',
            applications: groups[offerId] ?? const <JobApplication>[],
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
      final aLatest = a.applications.isEmpty
          ? 0
          : a.applications.first.createdAtMs;
      final bLatest = b.applications.isEmpty
          ? 0
          : b.applications.first.createdAtMs;
      return bLatest.compareTo(aLatest);
    });
    return results;
  }

  Map<String, JobApplication> get _applicationsByOfferId {
    if (widget.currentUserRole != AccountType.candidate) {
      return const <String, JobApplication>{};
    }

    final applicationsByOfferId = <String, JobApplication>{};
    for (final application in widget.applications) {
      applicationsByOfferId[application.offerId] = application;
    }
    return applicationsByOfferId;
  }

  bool get _hasActiveFilters {
    return (widget.currentUserRole == AccountType.poster &&
            _employerBrowseTarget == _EmployerBrowseTarget.workers) ||
        _selectedCategory != 'All' ||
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
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final surfaceColor = theme.cardColor;
    final fillColor = isDark ? DzColors.softFillDark : DzColors.softFill;
    final borderColor = isDark ? DzColors.borderDark : DzColors.border;
    final textColor =
        theme.textTheme.bodyLarge?.color ??
        (isDark ? DzColors.textDark : DzColors.text);
    var draftBrowseTarget = _employerBrowseTarget;
    var draftCategory = _selectedCategory;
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
                    color: surfaceColor,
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
                            color: borderColor,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        strings.filters,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (widget.currentUserRole == AccountType.poster &&
                          _employerTabIndex == 0) ...[
                        _HomeFilterDropdown(
                          label: strings.filterWhat,
                          value:
                              draftBrowseTarget == _EmployerBrowseTarget.posts
                              ? 'posts'
                              : 'workers',
                          options: const ['posts', 'workers'],
                          onChanged: (value) {
                            setSheetState(() {
                              draftBrowseTarget = value == 'workers'
                                  ? _EmployerBrowseTarget.workers
                                  : _EmployerBrowseTarget.posts;
                            });
                          },
                          optionLabelBuilder: (value) => value == 'workers'
                              ? strings.showWorkers
                              : strings.showPosts,
                        ),
                        const SizedBox(height: 12),
                      ],
                      _HomeFilterDropdown(
                        label: strings.category,
                        value: draftCategory,
                        options: _builtInCategories,
                        onChanged: (value) {
                          setSheetState(() => draftCategory = value);
                        },
                        optionLabelBuilder: strings.translateCanonicalValue,
                      ),
                      const SizedBox(height: 12),
                      _HomeFilterDropdown(
                        label: strings.location,
                        value: draftLocation,
                        options: _locations,
                        onChanged: (value) {
                          setSheetState(() => draftLocation = value);
                        },
                        optionLabelBuilder: strings.translateCanonicalValue,
                      ),
                      if (!(widget.currentUserRole == AccountType.poster &&
                          draftBrowseTarget ==
                              _EmployerBrowseTarget.workers)) ...[
                        const SizedBox(height: 12),
                        _HomeFilterDropdown(
                          label: strings.sort,
                          value: draftSort,
                          options: const ['Newest', 'Budget'],
                          onChanged: (value) {
                            setSheetState(() => draftSort = value);
                          },
                          optionLabelBuilder: strings.translateCanonicalValue,
                        ),
                      ],
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                setState(() {
                                  _employerBrowseTarget =
                                      _EmployerBrowseTarget.posts;
                                  _selectedCategory = 'All';
                                  _selectedLocation = 'All';
                                  _sortMode = 'Newest';
                                });
                                Navigator.of(context).pop();
                              },
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(double.infinity, 52),
                                side: BorderSide(color: borderColor),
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
                                  _employerBrowseTarget = draftBrowseTarget;
                                  _selectedCategory = draftCategory;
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
    final visibleWorkers = _visibleWorkers;
    final applicationGroups = _applicationGroups;
    final applicationsByOfferId = _applicationsByOfferId;
    final strings = appStringsOf(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final backgroundColor = theme.scaffoldBackgroundColor;
    final surfaceColor = theme.cardColor;
    final fillColor = isDark ? DzColors.softFillDark : DzColors.softFill;
    final borderColor = isDark ? DzColors.borderDark : DzColors.border;
    final textColor =
        theme.textTheme.bodyLarge?.color ??
        (isDark ? DzColors.textDark : DzColors.text);
    final mutedColor =
        theme.textTheme.bodyMedium?.color ??
        (isDark ? DzColors.mutedDark : DzColors.muted);
    final showingEmployerWorkers =
        widget.currentUserRole == AccountType.poster &&
        _employerTabIndex == 0 &&
        _employerBrowseTarget == _EmployerBrowseTarget.workers;

    return Scaffold(
      backgroundColor: backgroundColor,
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
                                color: textColor,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              strings.homeTagline,
                              style: TextStyle(
                                color: mutedColor,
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
                                : surfaceColor,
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
                                : mutedColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: surfaceColor,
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
                              prefixIcon: Icon(
                                Icons.search_rounded,
                                color: mutedColor,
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
                        color: fillColor,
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
                          onAcceptApplication: widget.onAcceptApplication,
                          onCompleteApplication: widget.onCompleteApplication,
                        ),
                      ),
                    ] else ...[
                      _EmptyStateCard(message: strings.noPostsToShowYet),
                    ],
                  ] else if (showingEmployerWorkers &&
                      widget.isLoadingWorkers &&
                      widget.workerAccounts.isEmpty) ...[
                    const SizedBox(height: 24),
                    const _HomeSectionHeader(sortMode: 'Newest'),
                    const SizedBox(height: 14),
                    const _HomeCardSkeleton(),
                  ] else if (showingEmployerWorkers &&
                      visibleWorkers.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    _HomeSectionHeader(
                      sortMode: _sortMode,
                      title: strings.workerAccounts,
                    ),
                    const SizedBox(height: 14),
                    ...visibleWorkers.map(
                      (worker) => _WorkerAccountCard(
                        worker: worker,
                        onViewProfile: widget.onApplicantTap == null
                            ? null
                            : () => widget.onApplicantTap!(worker),
                        onMessage: widget.onApplicantMessageTap == null
                            ? null
                            : () => widget.onApplicantMessageTap!(worker),
                      ),
                    ),
                  ] else if (showingEmployerWorkers) ...[
                    const SizedBox(height: 24),
                    _HomeSectionHeader(
                      sortMode: _sortMode,
                      title: strings.workerAccounts,
                    ),
                    const SizedBox(height: 14),
                    _EmptyStateCard(message: strings.noWorkersToShowYet),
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
                        viewerApplicationStatus:
                            applicationsByOfferId[post.id]?.applicationStatus,
                        onLike: () => widget.onLike(post),
                        onSave: () => widget.onSave(post),
                        onApplyTap: () => widget.onApplyTap(post),
                        onCommentTap: () => widget.onCommentTap(post),
                        onMessageTap: () => widget.onMessageTap(post),
                        onEmployerTap: () => widget.onEmployerTap(post),
                        onEditTap: widget.onEditPost == null
                            ? null
                            : () => widget.onEditPost!(post),
                        onDeleteTap: widget.onDeletePost == null
                            ? null
                            : () => widget.onDeletePost!(post),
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
    final textColor =
        Theme.of(context).textTheme.bodyLarge?.color ??
        (Theme.of(context).brightness == Brightness.dark
            ? DzColors.textDark
            : DzColors.text);
    return Text(
      title ?? strings.latestOpportunities,
      style: TextStyle(
        color: textColor,
        fontSize: 18,
        fontWeight: FontWeight.w800,
      ),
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
            color: selected
                ? Colors.white
                : Theme.of(context).textTheme.bodyMedium?.color ??
                      DzColors.muted,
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

enum _EmployerBrowseTarget { posts, workers }

class _ApplicationGroupCard extends StatelessWidget {
  const _ApplicationGroupCard({
    required this.group,
    required this.onApplicantTap,
    required this.onApplicantMessageTap,
    this.onAcceptApplication,
    this.onCompleteApplication,
  });

  final _ApplicationGroup group;
  final ValueChanged<AppUser>? onApplicantTap;
  final ValueChanged<AppUser>? onApplicantMessageTap;
  final Future<void> Function(JobApplication)? onAcceptApplication;
  final Future<void> Function(JobApplication)? onCompleteApplication;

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
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final surfaceColor = theme.cardColor;
    final fillColor = isDark ? DzColors.softFillDark : DzColors.softFill;
    final textColor =
        theme.textTheme.bodyLarge?.color ??
        (isDark ? DzColors.textDark : DzColors.text);
    final mutedColor =
        theme.textTheme.bodyMedium?.color ??
        (isDark ? DzColors.mutedDark : DzColors.muted);
    final strings = appStringsOf(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: surfaceColor,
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
            style: TextStyle(
              color: textColor,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            strings.applicantsCount(group.applications.length),
            style: TextStyle(
              color: mutedColor,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 14),
          if (group.applications.isEmpty)
            _EmptyStateCard(message: strings.noApplicationsForPostYet)
          else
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
                color: fillColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: fillColor,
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
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: textColor,
                              ),
                            ),
                            const SizedBox(height: 4),
                            MapLocationLink(
                              location: applicant.location,
                              mainAxisSize: MainAxisSize.max,
                              maxWidth: double.infinity,
                              maxLines: isArabic ? 3 : 2,
                              textStyle: TextStyle(
                                color: mutedColor,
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
                        icon: Icons.star_outline_rounded,
                        label: strings.ratingSummary(
                          applicant.averageRating,
                          applicant.ratingCount,
                        ),
                      ),
                      _MiniInfoChip(
                        icon: Icons.assignment_turned_in_outlined,
                        label: strings.completedJobsValue(
                          applicant.completedJobs,
                        ),
                      ),
                      _MiniInfoChip(
                        icon: Icons.picture_as_pdf_outlined,
                        label: _cvLabel(context, applicant.cvFile),
                      ),
                      _MiniInfoChip(
                        icon: Icons.info_outline,
                        label:
                            application.applicationStatus ==
                                ApplicationStatus.completed
                            ? strings.completedStatus
                            : application.applicationStatus ==
                                  ApplicationStatus.accepted
                            ? strings.acceptedStatus
                            : strings.pendingStatus,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (application.applicationStatus ==
                      ApplicationStatus.pending)
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: onAcceptApplication == null
                            ? null
                            : () => onAcceptApplication!(application),
                        child: Text(strings.accept),
                      ),
                    )
                  else if (application.applicationStatus ==
                      ApplicationStatus.accepted)
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: onCompleteApplication == null
                            ? null
                            : () => onCompleteApplication!(application),
                        child: Text(strings.endWork),
                      ),
                    )
                  else
                    const SizedBox.shrink(),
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
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final surfaceColor = theme.cardColor;
    final borderColor = isDark ? DzColors.borderDark : DzColors.border;
    final mutedColor =
        theme.textTheme.bodyMedium?.color ??
        (isDark ? DzColors.mutedDark : DzColors.muted);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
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

class _WorkerAccountCard extends StatelessWidget {
  const _WorkerAccountCard({
    required this.worker,
    this.onViewProfile,
    this.onMessage,
  });

  final AppUser worker;
  final VoidCallback? onViewProfile;
  final VoidCallback? onMessage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final surfaceColor = theme.cardColor;
    final fillColor = isDark ? DzColors.softFillDark : DzColors.softFill;
    final textColor =
        theme.textTheme.bodyLarge?.color ??
        (isDark ? DzColors.textDark : DzColors.text);
    final mutedColor =
        theme.textTheme.bodyMedium?.color ??
        (isDark ? DzColors.mutedDark : DzColors.muted);
    final strings = appStringsOf(context);
    final displayTags =
        (worker.categories.isNotEmpty ? worker.categories : worker.skills)
            .take(4)
            .toList(growable: false);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: surfaceColor,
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
          Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: fillColor,
                foregroundImage: worker.avatarUrl.trim().isNotEmpty
                    ? NetworkImage(worker.avatarUrl)
                    : null,
                child: worker.avatarUrl.trim().isEmpty
                    ? const Icon(Icons.person_rounded, color: DzColors.primary)
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      worker.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    MapLocationLink(
                      location: worker.location,
                      mainAxisSize: MainAxisSize.max,
                      maxWidth: double.infinity,
                      textStyle: TextStyle(color: mutedColor, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _MiniInfoChip(
                  icon: Icons.star_outline_rounded,
                  label: strings.ratingSummary(
                    worker.averageRating,
                    worker.ratingCount,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MiniInfoChip(
                  icon: Icons.work_history_outlined,
                  label: strings.completedJobsValue(worker.completedJobs),
                ),
              ),
            ],
          ),
          if (displayTags.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: displayTags
                  .map(
                    (tag) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: fillColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        strings.translateCanonicalValue(tag),
                        style: const TextStyle(
                          color: DzColors.primary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onViewProfile,
                  child: Text(strings.viewProfile),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: onMessage,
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
  }
}

class _EmptyStateCard extends StatelessWidget {
  const _EmptyStateCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final surfaceColor = theme.cardColor;
    final mutedColor =
        theme.textTheme.bodyMedium?.color ??
        (isDark ? DzColors.mutedDark : DzColors.muted);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x120F172A),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Text(message, style: TextStyle(color: mutedColor, fontSize: 14)),
    );
  }
}

class _HomeCardSkeleton extends StatelessWidget {
  const _HomeCardSkeleton();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final surfaceColor = theme.cardColor;
    return Container(
      height: 360,
      decoration: BoxDecoration(
        color: surfaceColor,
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
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final surfaceColor = theme.cardColor;
    final borderColor = isDark ? DzColors.borderDark : DzColors.border;
    final mutedColor =
        theme.textTheme.bodyMedium?.color ??
        (isDark ? DzColors.mutedDark : DzColors.muted);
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
            color: selected ? DzColors.primary : surfaceColor,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? DzColors.primary : borderColor,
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
              color: selected ? Colors.white : mutedColor,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeFilterAutocomplete extends StatelessWidget {
  const _HomeFilterAutocomplete({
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
    final theme = Theme.of(context);
    final surfaceColor = theme.cardColor;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x120F172A),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Autocomplete<String>(
        initialValue: TextEditingValue(text: value),
        optionsBuilder: (TextEditingValue textEditingValue) {
          final query = textEditingValue.text.trim().toLowerCase();
          if (query.isEmpty) {
            return options;
          }
          return options.where(
            (option) => option.toLowerCase().contains(query),
          );
        },
        displayStringForOption: (option) => option,
        onSelected: onChanged,
        fieldViewBuilder:
            (context, textEditingController, focusNode, onFieldSubmitted) {
              if (textEditingController.text != value) {
                textEditingController.text = value;
              }
              return TextField(
                controller: textEditingController,
                focusNode: focusNode,
                onChanged: onChanged,
                decoration: InputDecoration(
                  labelText: label,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                ),
              );
            },
        optionsViewBuilder: (context, onSelected, options) {
          return Material(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(18),
            elevation: 8,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 200),
              child: ListView.builder(
                padding: EdgeInsets.zero,
                itemCount: options.length,
                itemBuilder: (context, index) {
                  final option = options.elementAt(index);
                  return InkWell(
                    onTap: () => onSelected(option),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Text(
                        strings.translateCanonicalValue(option),
                        style: TextStyle(
                          fontSize: 16,
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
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
    this.optionLabelBuilder,
  });

  final String label;
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;
  final String Function(String value)? optionLabelBuilder;

  @override
  Widget build(BuildContext context) {
    final strings = appStringsOf(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final surfaceColor = theme.cardColor;
    final textColor =
        theme.textTheme.bodyLarge?.color ??
        (isDark ? DzColors.textDark : DzColors.text);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: surfaceColor,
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
        dropdownColor: surfaceColor,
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
                  optionLabelBuilder?.call(item) ??
                      strings.translateCanonicalValue(item),
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: textColor),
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
