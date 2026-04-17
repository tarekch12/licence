import 'package:flutter/material.dart';
import 'package:licence/models/app_flow.dart';
import 'package:licence/routes/app_routes.dart';
import 'package:licence/theme/dz_theme.dart';
import 'package:licence/widgets/page_shell.dart';

class WorkerCategorySelectionScreen extends StatefulWidget {
  const WorkerCategorySelectionScreen({
    super.key,
    required this.flowData,
  });

  final OnboardingFlowData flowData;

  @override
  State<WorkerCategorySelectionScreen> createState() =>
      _WorkerCategorySelectionScreenState();
}

class _WorkerCategorySelectionScreenState
    extends State<WorkerCategorySelectionScreen> {
  static const int _maxSelection = 5;

  static const List<String> _categories = [
    'Restauration',
    'Commerce',
    'Artisanat',
    'Livraison',
    'Nettoyage',
    'Sécurité',
    'Construction',
    'Agriculture',
    'Transport',
    'Maintenance',
    'Cuisine',
    'Vente',
    'Service client',
    'Informatique',
    'Design',
    'Marketing',
    'Comptabilité',
    'Enseignement',
    'Santé',
    'Autre',
  ];

  late final List<String> _selectedCategories;

  @override
  void initState() {
    super.initState();
    _selectedCategories = List<String>.from(widget.flowData.selectedCategories);
  }

  bool _isSelected(String category) => _selectedCategories.contains(category);

  void _toggleCategory(String category) {
    final isSelected = _isSelected(category);

    if (!isSelected && _selectedCategories.length >= _maxSelection) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('You can select up to 5 categories only'),
          ),
        );
      return;
    }

    setState(() {
      if (isSelected) {
        _selectedCategories.remove(category);
      } else {
        _selectedCategories.add(category);
      }
    });
  }

  void _continue() {
    Navigator.pushNamed(
      context,
      AppRoutes.workerCv,
      arguments: widget.flowData.copyWith(
        selectedCategories: List<String>.unmodifiable(_selectedCategories),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedCount = _selectedCategories.length;

    return PageShell(
      title: 'Worker Categories',
      headline: 'Choose your categories.',
      description: 'Select up to 5 categories that match your work profile.',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Pick the services you want to be matched with.',
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: Text(
                  '$selectedCount / $_maxSelection selected',
                  key: ValueKey<int>(selectedCount),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: DzColors.text,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: _categories.map((category) {
              final isSelected = _isSelected(category);
              return AnimatedScale(
                scale: isSelected ? 1.0 : 0.98,
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0x142563EB)
                        : Colors.white.withOpacity(0.94),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected ? DzColors.primary : DzColors.border,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x120F172A),
                        blurRadius: 24,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => _toggleCategory(category),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 180),
                            child: Icon(
                              isSelected
                                  ? Icons.check_circle_rounded
                                  : Icons.add_circle_outline_rounded,
                              key: ValueKey<bool>(isSelected),
                              size: 18,
                              color:
                                  isSelected ? DzColors.primary : DzColors.muted,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            category,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? DzColors.primaryDark
                                  : DzColors.text,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 22),
          FilledButton(
            onPressed: selectedCount == 0 ? null : _continue,
            style: FilledButton.styleFrom(
              minimumSize: const Size(double.infinity, 54),
              backgroundColor: const Color(0xFF111827),
            ),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }
}
