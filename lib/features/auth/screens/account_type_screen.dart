import 'package:flutter/material.dart';
import 'package:khadamati/core/models/app_flow.dart';
import 'package:khadamati/core/providers/language_providers.dart';
import 'package:khadamati/core/routes/app_routes.dart';
import 'package:khadamati/features/auth/services/auth_service.dart';

class AccountTypeScreen extends StatefulWidget {
  const AccountTypeScreen({super.key, required this.flowData});

  final OnboardingFlowData flowData;

  @override
  State<AccountTypeScreen> createState() => _AccountTypeScreenState();
}

class _AccountTypeScreenState extends State<AccountTypeScreen> {
  AccountType _selectedType = AccountType.candidate;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.flowData.accountType ?? AccountType.candidate;
  }

  void _continue(BuildContext context) {
    final flowData = widget.flowData.copyWith(accountType: _selectedType);

    if (flowData.mode == AuthMode.signUp) {
      Navigator.pushNamed(
        context,
        _selectedType == AccountType.candidate
            ? AppRoutes.workerCategories
            : AppRoutes.posterProfile,
        arguments: flowData,
      );
      return;
    }

    Navigator.pushNamed(context, AppRoutes.appShell, arguments: _selectedType);
  }

  _AccountTypeViewData get _content {
    final strings = appStringsOf(context);
    switch (_selectedType) {
      case AccountType.candidate:
        return _AccountTypeViewData(
          features: [
            _AccountFeature(
              icon: Icons.badge_outlined,
              title: strings.workerProfile,
              description: strings.showcaseSkillsCertificates,
            ),
            _AccountFeature(
              icon: Icons.star_rounded,
              title: strings.clientReviews,
              description: strings.buildTrustVerifiedRatings,
            ),
            _AccountFeature(
              icon: Icons.bookmark_rounded,
              title: strings.savedJobs,
              description: strings.trackInterestedOpportunities,
            ),
          ],
        );
      case AccountType.poster:
        return _AccountTypeViewData(
          features: [
            _AccountFeature(
              icon: Icons.apartment_rounded,
              title: strings.companyProfile,
              description: strings.presentBrandHiringIdentity,
            ),
            _AccountFeature(
              icon: Icons.groups_rounded,
              title: strings.candidatePipeline,
              description: strings.reviewWorkersManageConversations,
            ),
            _AccountFeature(
              icon: Icons.post_add_rounded,
              title: strings.activePosts,
              description: strings.publishRolesTrackHiringActivity,
            ),
          ],
        );
    }
  }

  String get _title {
    final strings = appStringsOf(context);
    return widget.flowData.mode == AuthMode.signUp
        ? strings.createAccountTitle
        : strings.chooseTypeTitle;
  }

  String get _stepLabel {
    final strings = appStringsOf(context);
    if (widget.flowData.mode == AuthMode.signUp) {
      return _selectedType == AccountType.candidate
          ? strings.step1Of3
          : strings.step1Of2;
    }
    return strings.selectYourRole;
  }

  String get _buttonLabel {
    final strings = appStringsOf(context);
    return widget.flowData.mode == AuthMode.signUp
        ? strings.continueToProfile
        : strings.continueLabel;
  }

  void _handleBack() async {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
      return;
    }

    await AuthService.instance.signOut();
    if (!mounted) {
      return;
    }

    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.authChoice,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final content = _content;
    final canPop =
        Navigator.of(context).canPop() ||
        widget.flowData.mode == AuthMode.signUp;
    final strings = appStringsOf(context);

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [colorScheme.primary, colorScheme.primaryContainer],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 10),
                child: Column(
                  children: [
                    _TopBar(
                      title: _title,
                      canPop: canPop,
                      onBack: canPop ? _handleBack : null,
                    ),
                    const SizedBox(height: 18),
                    Container(
                      width: 74,
                      height: 74,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: theme.cardColor,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: theme.shadowColor.withOpacity(0.14),
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          'assets/logo/image.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      strings.appName,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: colorScheme.onPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _stepLabel,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onPrimary.withOpacity(0.85),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(22, 20, 22, 16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(34),
                    ),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                strings.pickAccountType,
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  color: theme.colorScheme.onSurface,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                strings.chooseWorkerOrEmployer,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurface
                                      .withOpacity(0.72),
                                ),
                              ),
                              const SizedBox(height: 18),
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color:
                                      theme.colorScheme.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(22),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: _AccountTypeOption(
                                        label: strings.worker,
                                        icon: Icons.person_rounded,
                                        selected:
                                            _selectedType ==
                                            AccountType.candidate,
                                        onTap: () {
                                          setState(() {
                                            _selectedType =
                                                AccountType.candidate;
                                          });
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: _AccountTypeOption(
                                        label: strings.employer,
                                        icon: Icons.business_rounded,
                                        selected:
                                            _selectedType == AccountType.poster,
                                        onTap: () {
                                          setState(() {
                                            _selectedType = AccountType.poster;
                                          });
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 18),
                              ...content.features.map(
                                (feature) => Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: _FeatureTile(feature: feature),
                                ),
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF1258D4),
                                    borderRadius: BorderRadius.circular(18),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(0x291258D4),
                                        blurRadius: 18,
                                        offset: Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                  child: FilledButton(
                                    onPressed: () => _continue(context),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: Colors.transparent,
                                      shadowColor: Colors.transparent,
                                      minimumSize: const Size(
                                        double.infinity,
                                        60,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(18),
                                      ),
                                    ),
                                    child: Text(
                                      _buttonLabel,
                                      style: const TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.title, required this.canPop, this.onBack});

  final String title;
  final bool canPop;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Row(
      children: [
        SizedBox(
          width: 36,
          height: 36,
          child: canPop
              ? IconButton(
                  onPressed: onBack,
                  icon: Icon(
                    Icons.arrow_back_rounded,
                    color: colorScheme.onPrimary,
                    size: 28,
                  ),
                  padding: EdgeInsets.zero,
                )
              : const SizedBox.shrink(),
        ),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              color: colorScheme.onPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        // const SizedBox(
        //   width: 36,
        //   height: 36,
        //   child: Icon(
        //     Icons.notifications_rounded,
        //     color: Colors.white,
        //     size: 24,
        //   ),
        // ),
      ],
    );
  }
}

class _AccountTypeOption extends StatelessWidget {
  const _AccountTypeOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
        decoration: BoxDecoration(
          color: selected
              ? theme.cardColor
              : theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(18),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: theme.shadowColor.withOpacity(0.12),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Column(
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: selected
                    ? colorScheme.primaryContainer
                    : colorScheme.surface,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 28,
                color: selected
                    ? colorScheme.primary
                    : colorScheme.onSurface.withOpacity(0.78),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              label,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: selected
                    ? colorScheme.primary
                    : colorScheme.onSurface.withOpacity(0.88),
                fontSize: 17,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({required this.feature});

  final _AccountFeature feature;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Icon(feature.icon, color: colorScheme.primary, size: 22),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                feature.title,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                feature.description,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurface.withOpacity(0.7),
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AccountTypeViewData {
  const _AccountTypeViewData({required this.features});

  final List<_AccountFeature> features;
}

class _AccountFeature {
  const _AccountFeature({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;
}
