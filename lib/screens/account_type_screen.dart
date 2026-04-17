import 'package:flutter/material.dart';
import 'package:licence/models/app_flow.dart';
import 'package:licence/routes/app_routes.dart';
import 'package:licence/widgets/page_shell.dart';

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
    return PageShell(
      title: 'Type',
      headline: 'Pick account type.',
      description: 'Choose worker or employer.',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${widget.flowData.mode.title} done',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.flowData.mode == AuthMode.signUp
                ? 'After this step, complete the profile information.'
                : 'Enter the app with the selected role.',
            style: const TextStyle(
              fontSize: 14,
              height: 1.4,
              color: Color(0xFF6B7280),
            ),
          ),
          const SizedBox(height: 20),
          SegmentedButton<AccountType>(
            segments: const [
              ButtonSegment<AccountType>(
                value: AccountType.candidate,
                icon: Icon(Icons.person_search_outlined),
                label: Text('Worker'),
              ),
              ButtonSegment<AccountType>(
                value: AccountType.poster,
                icon: Icon(Icons.apartment_outlined),
                label: Text('Employer'),
              ),
            ],
            selected: {_selectedType},
            showSelectedIcon: false,
            onSelectionChanged: (selection) {
              setState(() => _selectedType = selection.first);
            },
          ),
          const SizedBox(height: 16),
          Text(
            _selectedType == AccountType.candidate
                ? 'Worker: profile, reviews, saved jobs.'
                : 'Employer: company info, hiring details, posts.',
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF6B7280),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () => _continue(context),
            style: FilledButton.styleFrom(
              minimumSize: const Size(double.infinity, 54),
              backgroundColor: const Color(0xFF111827),
            ),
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
