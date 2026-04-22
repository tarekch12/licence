import 'package:flutter/material.dart';
import 'package:licence/models/app_flow.dart';
import 'package:licence/models/social_models.dart';
import 'package:licence/routes/app_routes.dart';
import 'package:licence/theme/dz_theme.dart';
import 'package:licence/widgets/page_shell.dart';

class WorkerCvScreen extends StatefulWidget {
  const WorkerCvScreen({
    super.key,
    required this.flowData,
  });

  final OnboardingFlowData flowData;

  @override
  State<WorkerCvScreen> createState() => _WorkerCvScreenState();
}

class _WorkerCvScreenState extends State<WorkerCvScreen> {
  String? _selectedCvFile;

  Future<void> _pickPdf() async {
    final controller = TextEditingController(text: _selectedCvFile ?? '');

    final selectedFile = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Upload PDF'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'PDF file name',
              hintText: 'cv_worker.pdf',
              prefixIcon: Icon(Icons.picture_as_pdf_outlined),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final value = controller.text.trim();
                if (value.isEmpty || !value.toLowerCase().endsWith('.pdf')) {
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      const SnackBar(
                        content: Text('Please enter a valid PDF file'),
                      ),
                    );
                  return;
                }
                Navigator.of(context).pop(value);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (!mounted || selectedFile == null) {
      return;
    }

    setState(() => _selectedCvFile = selectedFile);
  }

  void _completeOnboarding({String? cvFile}) {
    MockSocialData.saveWorkerOnboardingProfile(
      categories: widget.flowData.selectedCategories,
      cvFile: cvFile,
    );

    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.appShell,
      (route) => false,
      arguments: AccountType.candidate,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PageShell(
      title: 'Worker CV',
      headline: 'Add your CV (optional)',
      description: 'Upload a PDF now or skip this step and continue.',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: DzGradients.soft,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Your selected categories stay attached to your worker profile.',
              style: TextStyle(
                color: DzColors.text,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (widget.flowData.selectedCategories.isNotEmpty) ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: widget.flowData.selectedCategories
                  .map((category) => Chip(label: Text(category)))
                  .toList(),
            ),
            const SizedBox(height: 16),
          ],
          OutlinedButton.icon(
            onPressed: _pickPdf,
            icon: const Icon(Icons.upload_file_outlined),
            label: Text(
              _selectedCvFile == null ? 'Upload PDF' : 'Change PDF',
            ),
          ),
          if (_selectedCvFile != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.96),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: DzColors.border),
                boxShadow: DzShadows.card,
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.picture_as_pdf_outlined,
                    color: Color(0xFF111827),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _selectedCvFile!,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF111827),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _selectedCvFile == null
                ? null
                : () => _completeOnboarding(cvFile: _selectedCvFile),
            icon: const Icon(Icons.check_circle_outline),
            label: const Text('Save CV and continue'),
          ),
          const SizedBox(height: 12),
          Center(
            child: TextButton(
              onPressed: () => _completeOnboarding(),
              child: const Text('Skip'),
            ),
          ),
        ],
      ),
    );
  }
}
