import 'package:flutter/material.dart';
import 'package:licence/models/app_flow.dart';
import 'package:licence/routes/app_routes.dart';
import 'package:licence/widgets/page_shell.dart';
import 'package:licence/widgets/type_option_card.dart';

class AccountTypeScreen extends StatefulWidget {
  const AccountTypeScreen({
    super.key,
    required this.flowData,
  });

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

    Navigator.pushNamed(
      context,
      AppRoutes.appShell,
      arguments: _selectedType,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWorker = _selectedType == AccountType.candidate;

    return PageShell(
      title: 'Type',
      headline: 'Choose your account type.',
      description: 'Keep the same functionality, now with a clearer onboarding choice.',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${widget.flowData.mode.title} done',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            widget.flowData.mode == AuthMode.signUp
                ? 'After this step, complete the profile information.'
                : 'Enter the app with the selected role.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          TypeOptionCard(
            title: 'Worker',
            subtitle: 'Find jobs, build your profile, receive reviews, and save opportunities.',
            icon: Icons.person_search_outlined,
            selected: isWorker,
            onTap: () => setState(() => _selectedType = AccountType.candidate),
          ),
          const SizedBox(height: 16),
          TypeOptionCard(
            title: 'Employer',
            subtitle: 'Publish jobs, manage hiring needs, and connect with available workers.',
            icon: Icons.apartment_outlined,
            selected: !isWorker,
            onTap: () => setState(() => _selectedType = AccountType.poster),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () => _continue(context),
            child: Text(
              widget.flowData.mode == AuthMode.signUp
                  ? 'Continue to profile'
                  : 'Continue',
            ),
          ),
        ],
      ),
    );
  }
}
