import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Job Connect',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F766E),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F1EA),
        useMaterial3: true,
        fontFamily: 'Georgia',
      ),
      home: const JobConnectScreen(),
    );
  }
}

enum AccountType { candidate, poster }

enum AuthMode { signIn, signUp }

class JobConnectScreen extends StatefulWidget {
  const JobConnectScreen({super.key});

  @override
  State<JobConnectScreen> createState() => _JobConnectScreenState();
}

class _JobConnectScreenState extends State<JobConnectScreen> {
  AccountType _selectedType = AccountType.candidate;
  AuthMode _authMode = AuthMode.signUp;

  @override
  Widget build(BuildContext context) {
    final isCandidate = _selectedType == AccountType.candidate;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFF4F1EA),
              Color(0xFFE7F3EE),
              Color(0xFFD9E7F6),
            ],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 920;

              return SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1180),
                    child: isWide
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _HeroPanel(
                                  authMode: _authMode,
                                  accountType: _selectedType,
                                ),
                              ),
                              const SizedBox(width: 24),
                              Expanded(
                                child: _BuildPanel(
                                  authMode: _authMode,
                                  selectedType: _selectedType,
                                  onAuthModeChanged: (mode) {
                                    setState(() => _authMode = mode);
                                  },
                                  onTypeChanged: (type) {
                                    setState(() => _selectedType = type);
                                  },
                                ),
                              ),
                            ],
                          )
                        : Column(
                            children: [
                              _HeroPanel(
                                authMode: _authMode,
                                accountType: _selectedType,
                              ),
                              const SizedBox(height: 20),
                              _BuildPanel(
                                authMode: _authMode,
                                selectedType: _selectedType,
                                onAuthModeChanged: (mode) {
                                  setState(() => _authMode = mode);
                                },
                                onTypeChanged: (type) {
                                  setState(() => _selectedType = type);
                                },
                              ),
                            ],
                          ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
      bottomNavigationBar: isCandidate
          ? const _BottomHint(
              title: 'Candidate setup',
              subtitle:
                  'Create your profile with CV, specialties, location, and job preferences.',
            )
          : const _BottomHint(
              title: 'Poster setup',
              subtitle:
                  'Publish openings with company details, location, hiring domain, and contract type.',
            ),
    );
  }
}

class _HeroPanel extends StatelessWidget {
  const _HeroPanel({
    required this.authMode,
    required this.accountType,
  });

  final AuthMode authMode;
  final AccountType accountType;

  @override
  Widget build(BuildContext context) {
    final isCandidate = accountType == AccountType.candidate;

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        color: const Color(0xFF12343B),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 30,
            offset: Offset(0, 18),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFECFDF5).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Text(
              'Job Connect',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            isCandidate
                ? 'Search roles, build your CV profile, and apply faster.'
                : 'Create offers, describe your company, and reach qualified talent.',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 38,
              height: 1.08,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            authMode == AuthMode.signUp
                ? 'One entry flow for both sides of the hiring process. Choose your type, authenticate, then complete the profile that matches your role.'
                : 'Return to your workspace, continue recruiting, or keep tracking your next opportunity.',
            style: const TextStyle(
              color: Color(0xFFD8E6E2),
              fontSize: 16,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 28),
          Wrap(
            spacing: 14,
            runSpacing: 14,
            children: [
              _MetricCard(
                value: '2',
                label: 'Account roles',
                icon: isCandidate ? Icons.person_search : Icons.business_center,
              ),
              const _MetricCard(
                value: '24h',
                label: 'Fast onboarding',
                icon: Icons.bolt,
              ),
              _MetricCard(
                value: isCandidate ? 'CV' : 'Offer',
                label: isCandidate ? 'Profile ready' : 'Publish ready',
                icon: isCandidate ? Icons.description : Icons.campaign,
              ),
            ],
          ),
          const SizedBox(height: 28),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                _FeatureTile(
                  icon: Icons.verified_user,
                  title: 'Dual authentication',
                  subtitle:
                      'Separate sign in / sign up experience for candidates and offer posters.',
                ),
                const Divider(height: 28),
                _FeatureTile(
                  icon: Icons.tune,
                  title: 'Profile matching',
                  subtitle: isCandidate
                      ? 'Show specialties, experience level, preferred contract, and uploaded CV.'
                      : 'Show company name, place, domain, and open position details.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BuildPanel extends StatelessWidget {
  const _BuildPanel({
    required this.authMode,
    required this.selectedType,
    required this.onAuthModeChanged,
    required this.onTypeChanged,
  });

  final AuthMode authMode;
  final AccountType selectedType;
  final ValueChanged<AuthMode> onAuthModeChanged;
  final ValueChanged<AccountType> onTypeChanged;

  @override
  Widget build(BuildContext context) {
    final isCandidate = selectedType == AccountType.candidate;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: const Color(0xFFE1DDD4)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 22,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Build your access',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1D2A30),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Choose the account type first, then complete the authentication and profile fields.',
            style: TextStyle(
              fontSize: 15,
              height: 1.5,
              color: Color(0xFF55646C),
            ),
          ),
          const SizedBox(height: 20),
          _SectionLabel(label: 'Authentication'),
          const SizedBox(height: 10),
          SegmentedButton<AuthMode>(
            segments: const [
              ButtonSegment<AuthMode>(
                value: AuthMode.signUp,
                label: Text('Sign up'),
                icon: Icon(Icons.app_registration),
              ),
              ButtonSegment<AuthMode>(
                value: AuthMode.signIn,
                label: Text('Sign in'),
                icon: Icon(Icons.login),
              ),
            ],
            selected: {authMode},
            onSelectionChanged: (selection) {
              onAuthModeChanged(selection.first);
            },
          ),
          const SizedBox(height: 20),
          _SectionLabel(label: 'Select type'),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _TypeCard(
                  title: 'User',
                  subtitle: 'Search jobs and build a personal CV profile.',
                  icon: Icons.person_outline,
                  selected: isCandidate,
                  onTap: () => onTypeChanged(AccountType.candidate),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _TypeCard(
                  title: 'Poster',
                  subtitle: 'Post offers with place, company, and domain.',
                  icon: Icons.apartment_outlined,
                  selected: !isCandidate,
                  onTap: () => onTypeChanged(AccountType.poster),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: isCandidate
                ? _CandidateForm(authMode: authMode)
                : _PosterForm(authMode: authMode),
          ),
        ],
      ),
    );
  }
}

class _CandidateForm extends StatelessWidget {
  const _CandidateForm({required this.authMode});

  final AuthMode authMode;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey('candidate-form'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FormTitle(
          title:
              authMode == AuthMode.signUp ? 'Candidate registration' : 'Candidate login',
          subtitle: authMode == AuthMode.signUp
              ? 'Add your identity, specialties, CV, and preferences.'
              : 'Enter your email and password to continue your job search.',
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 14,
          runSpacing: 14,
          children: const [
            _InputTile(
              label: 'Full name',
              hint: 'Aboubakr Boulahya',
              icon: Icons.badge_outlined,
            ),
            _InputTile(
              label: 'Email',
              hint: 'candidate@email.com',
              icon: Icons.alternate_email,
            ),
            _InputTile(
              label: 'Password',
              hint: 'Create a secure password',
              icon: Icons.lock_outline,
            ),
            _InputTile(
              label: 'Phone',
              hint: '+213 555 12 34 56',
              icon: Icons.call_outlined,
            ),
            _InputTile(
              label: 'Specialties',
              hint: 'Flutter, UI Design, Firebase',
              icon: Icons.workspace_premium_outlined,
            ),
            _InputTile(
              label: 'Experience',
              hint: 'Junior / Mid / Senior',
              icon: Icons.trending_up,
            ),
            _InputTile(
              label: 'Preferred domain',
              hint: 'Mobile development',
              icon: Icons.cases_outlined,
            ),
            _InputTile(
              label: 'Upload CV',
              hint: 'Resume_2026.pdf',
              icon: Icons.description_outlined,
            ),
          ],
        ),
        const SizedBox(height: 18),
        const _ActionRow(
          primaryLabel: 'Create candidate account',
          secondaryLabel: 'Import LinkedIn CV',
        ),
      ],
    );
  }
}

class _PosterForm extends StatelessWidget {
  const _PosterForm({required this.authMode});

  final AuthMode authMode;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey('poster-form'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FormTitle(
          title: authMode == AuthMode.signUp ? 'Poster registration' : 'Poster login',
          subtitle: authMode == AuthMode.signUp
              ? 'Set the company identity, location, domain, and offer details.'
              : 'Access your dashboard to manage openings and applicants.',
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 14,
          runSpacing: 14,
          children: const [
            _InputTile(
              label: 'Company / poster name',
              hint: 'North Gate Studio',
              icon: Icons.business_outlined,
            ),
            _InputTile(
              label: 'Email',
              hint: 'hr@company.com',
              icon: Icons.alternate_email,
            ),
            _InputTile(
              label: 'Password',
              hint: 'Create a secure password',
              icon: Icons.lock_outline,
            ),
            _InputTile(
              label: 'Place',
              hint: 'Algiers, Algeria',
              icon: Icons.location_on_outlined,
            ),
            _InputTile(
              label: 'Domain',
              hint: 'Technology / Healthcare / Finance',
              icon: Icons.domain_verification_outlined,
            ),
            _InputTile(
              label: 'Job title',
              hint: 'Flutter Developer',
              icon: Icons.work_outline,
            ),
            _InputTile(
              label: 'Contract type',
              hint: 'Full time / Remote / Internship',
              icon: Icons.schedule_outlined,
            ),
            _InputTile(
              label: 'Offer summary',
              hint: 'Describe the position and requirements',
              icon: Icons.edit_note,
            ),
          ],
        ),
        const SizedBox(height: 18),
        const _ActionRow(
          primaryLabel: 'Create poster account',
          secondaryLabel: 'Preview job offer',
        ),
      ],
    );
  }
}

class _FormTitle extends StatelessWidget {
  const _FormTitle({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1A252B),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: const TextStyle(
            color: Color(0xFF65757C),
            height: 1.45,
          ),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: const TextStyle(
        color: Color(0xFF0F766E),
        letterSpacing: 1.2,
        fontWeight: FontWeight.w700,
        fontSize: 12,
      ),
    );
  }
}

class _TypeCard extends StatelessWidget {
  const _TypeCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          color: selected ? const Color(0xFF12343B) : const Color(0xFFF7F4EE),
          border: Border.all(
            color: selected ? const Color(0xFF12343B) : const Color(0xFFE6E0D5),
            width: 1.2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: selected ? Colors.white : const Color(0xFF12343B),
              size: 28,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : const Color(0xFF1A252B),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: TextStyle(
                color: selected ? const Color(0xFFD1E5DE) : const Color(0xFF6B777D),
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InputTile extends StatelessWidget {
  const _InputTile({
    required this.label,
    required this.hint,
    required this.icon,
  });

  final String label;
  final String hint;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF8F5EF),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE7E1D8)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: const Color(0xFF0F766E)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF23333A),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              hint,
              style: const TextStyle(
                color: Color(0xFF718087),
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.primaryLabel,
    required this.secondaryLabel,
  });

  final String primaryLabel;
  final String secondaryLabel;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        FilledButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.arrow_forward),
          label: Text(primaryLabel),
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF0F766E),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          ),
        ),
        OutlinedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.remove_red_eye_outlined),
          label: Text(secondaryLabel),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF12343B),
            side: const BorderSide(color: Color(0xFFCAD4CD)),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          ),
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.value,
    required this.label,
    required this.icon,
  });

  final String value;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: const Color(0xFF1E4A52),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white70),
          const SizedBox(height: 16),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(color: Color(0xFFCEE2DD), height: 1.35),
          ),
        ],
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFE7F4EE),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(icon, color: const Color(0xFF0F766E)),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A252B),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  color: Color(0xFF5E6D74),
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BottomHint extends StatelessWidget {
  const _BottomHint({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      color: const Color(0xFF12343B),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          children: [
            const Icon(Icons.travel_explore, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Color(0xFFD1E5DE),
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
