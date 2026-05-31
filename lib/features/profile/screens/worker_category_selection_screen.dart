import 'package:flutter/material.dart';
import 'package:khadamati/core/models/app_flow.dart';
import 'package:khadamati/core/providers/language_providers.dart';
import 'package:khadamati/core/routes/app_routes.dart';

class WorkerCategorySelectionScreen extends StatefulWidget {
  const WorkerCategorySelectionScreen({super.key, required this.flowData});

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
    'Securite',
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
    'Comptabilite',
    'Enseignement',
    'Sante',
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
    final strings = appStringsOf(context);
    final isSelected = _isSelected(category);

    if (!isSelected && _selectedCategories.length >= _maxSelection) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(strings.selectUpToFiveOnly)));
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
      AppRoutes.candidateProfile,
      arguments: widget.flowData.copyWith(
        selectedCategories: List<String>.unmodifiable(_selectedCategories),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedCount = _selectedCategories.length;
    final strings = appStringsOf(context);

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [colorScheme.primary, colorScheme.primaryContainer],
                ),
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(34),
                ),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 24, 4),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.maybePop(context),
                          icon: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: colorScheme.onPrimary,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            strings.selectCategories,
                            style: theme.textTheme.headlineMedium?.copyWith(
                              color: colorScheme.onPrimary,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.chooseUpToFiveServices,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onPrimary.withOpacity(0.88),
                            height: 1.35,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.onPrimary.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: colorScheme.onPrimary.withOpacity(0.20),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: colorScheme.onPrimary,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.check_rounded,
                                  color: colorScheme.primary,
                                  size: 16,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                strings.selectedCountLabel(
                                  selectedCount,
                                  _maxSelection,
                                ),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: GridView.builder(
                  padding: const EdgeInsets.only(bottom: 96),
                  itemCount: _categories.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.08,
                  ),
                  itemBuilder: (context, index) {
                    final category = _categories[index];
                    final isSelected = _isSelected(category);

                    return _CategoryCard(
                      label: strings.translateCategory(category),
                      icon: _categoryIcon(category),
                      selected: isSelected,
                      onTap: () => _toggleCategory(category),
                    );
                  },
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: selectedCount == 0
                      ? colorScheme.surfaceContainerHighest
                      : colorScheme.primary,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: colorScheme.primary.withOpacity(0.20),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: FilledButton(
                  onPressed: selectedCount == 0 ? null : _continue,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    disabledBackgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    minimumSize: const Size(double.infinity, 58),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        strings.continueLabel,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: selectedCount == 0
                              ? theme.textTheme.bodyLarge?.color
                              : colorScheme.onPrimary,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Icon(
                        Icons.arrow_forward_rounded,
                        color: selectedCount == 0
                            ? theme.textTheme.bodyLarge?.color
                            : colorScheme.onPrimary,
                        size: 24,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Restauration':
        return Icons.restaurant_rounded;
      case 'Commerce':
        return Icons.shopping_bag_rounded;
      case 'Artisanat':
        return Icons.architecture_rounded;
      case 'Livraison':
        return Icons.local_shipping_rounded;
      case 'Nettoyage':
        return Icons.cleaning_services_rounded;
      case 'Securite':
        return Icons.shield_rounded;
      case 'Construction':
        return Icons.handyman_rounded;
      case 'Agriculture':
        return Icons.yard_rounded;
      case 'Transport':
        return Icons.directions_car_rounded;
      case 'Maintenance':
        return Icons.build_rounded;
      case 'Cuisine':
        return Icons.soup_kitchen_rounded;
      case 'Vente':
        return Icons.point_of_sale_rounded;
      case 'Service client':
        return Icons.support_agent_rounded;
      case 'Informatique':
        return Icons.laptop_mac_rounded;
      case 'Design':
        return Icons.palette_rounded;
      case 'Marketing':
        return Icons.campaign_rounded;
      case 'Comptabilite':
        return Icons.calculate_rounded;
      case 'Enseignement':
        return Icons.menu_book_rounded;
      case 'Sante':
        return Icons.favorite_rounded;
      default:
        return Icons.category_rounded;
    }
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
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
      borderRadius: BorderRadius.circular(24),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        decoration: BoxDecoration(
          color: selected ? colorScheme.surface : theme.cardColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected ? colorScheme.primary : Colors.transparent,
            width: 1.6,
          ),
          boxShadow: [
            BoxShadow(
              color: theme.shadowColor.withOpacity(0.10),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: selected
                    ? colorScheme.primaryContainer
                    : colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: colorScheme.primary, size: 26),
            ),
            const SizedBox(height: 14),
            Text(
              label,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
