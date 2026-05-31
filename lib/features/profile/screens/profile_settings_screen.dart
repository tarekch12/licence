import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khadamati/core/models/social_models.dart';
import 'package:khadamati/core/providers/language_providers.dart';
import 'package:khadamati/core/providers/theme_providers.dart';
import 'package:khadamati/core/theme/app_theme.dart';
import 'package:khadamati/shared/widgets/language_toggle_button.dart';

class ProfileSettingsScreen extends ConsumerStatefulWidget {
  const ProfileSettingsScreen({
    super.key,
    required this.user,
    required this.notificationsEnabled,
    required this.profileVisible,
    required this.availableNow,
    required this.onNotificationsChanged,
    required this.onProfileVisibleChanged,
    required this.onAvailableNowChanged,
    required this.onLogoutTap,
  });

  final AppUser user;
  final bool notificationsEnabled;
  final bool profileVisible;
  final bool availableNow;
  final ValueChanged<bool> onNotificationsChanged;
  final ValueChanged<bool> onProfileVisibleChanged;
  final ValueChanged<bool> onAvailableNowChanged;
  final VoidCallback onLogoutTap;

  @override
  ConsumerState<ProfileSettingsScreen> createState() =>
      _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends ConsumerState<ProfileSettingsScreen> {
  late bool _notificationsEnabled;
  late bool _profileVisible;
  late bool _availableNow;

  @override
  void initState() {
    super.initState();
    _notificationsEnabled = widget.notificationsEnabled;
    _profileVisible = widget.profileVisible;
    _availableNow = widget.availableNow;
  }

  Future<void> _confirmLogout() async {
    final strings = ref.read(appStringsProvider);
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.signOut),
        content: Text(strings.confirmSignOut),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(strings.signOut),
          ),
        ],
      ),
    );
    if (result == true) widget.onLogoutTap();
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final themeMode = ref.watch(appThemeModeProvider);
    final isDarkTheme =
        themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system &&
            MediaQuery.platformBrightnessOf(context) == Brightness.dark);
    final bottom = MediaQuery.of(context).padding.bottom + 24;
    final headerGradientColors = [
      colorScheme.primary,
      colorScheme.primaryContainer,
    ];
    final topControlBackground = isDarkTheme
        ? Colors.white12
        : const Color(0x1FFFFFFF);
    final sectionCardBackground = theme.cardColor;
    final rowTitleStyle =
        textTheme.titleMedium?.copyWith(
          fontSize: 18,
          fontWeight: FontWeight.w500,
        ) ??
        TextStyle(
          color: colorScheme.onSurface,
          fontSize: 18,
          fontWeight: FontWeight.w500,
        );
    final rowSubtitleStyle =
        textTheme.bodyMedium?.copyWith(fontSize: 14) ??
        TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 14);
    final appVersionStyle =
        textTheme.bodySmall?.copyWith(
          color: textTheme.bodySmall?.color?.withOpacity(0.75),
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ) ??
        TextStyle(
          color: colorScheme.onSurfaceVariant,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        );
    final logoutBackground = DzColors.danger.withOpacity(
      isDarkTheme ? 0.16 : 0.18,
    );

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SingleChildScrollView(
        padding: EdgeInsets.only(bottom: bottom),
        child: Stack(
          children: [
            Container(
              height: 330,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: headerGradientColors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            color: topControlBackground,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Text(
                          strings.settings,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                strings.proLabel,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFFC8D8FF),
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                widget.user.name,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        _SmallAvatar(imageUrl: widget.user.avatarUrl),
                      ],
                    ),
                    const SizedBox(height: 56),
                    Text(
                      strings.appNameUpper,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 248, 20, 0),
              child: Column(
                children: [
                  _Panel(
                    title: strings.appSettings,
                    accentColor: DzColors.primary,
                    backgroundColor: sectionCardBackground,
                    child: Column(
                      children: [
                        _SwitchRow(
                          icon: Icons.notifications_rounded,
                          iconBackground: const Color(0xFFDCE3FF),
                          iconColor: DzColors.primary,
                          title: strings.notifications,
                          subtitle: strings.notificationsSubtitle,
                          value: _notificationsEnabled,
                          onChanged: (value) {
                            setState(() => _notificationsEnabled = value);
                            widget.onNotificationsChanged(value);
                          },
                        ),
                        const SizedBox(height: 20),
                        _SwitchRow(
                          icon: Icons.visibility_rounded,
                          iconBackground: const Color(0xFFF1F4F9),
                          iconColor: const Color(0xFF7B8191),
                          title: strings.publicProfile,
                          subtitle: strings.visibleToClients,
                          value: _profileVisible,
                          onChanged: (value) {
                            setState(() => _profileVisible = value);
                            widget.onProfileVisibleChanged(value);
                          },
                        ),
                        const SizedBox(height: 20),
                        _SwitchRow(
                          icon: Icons.bolt_rounded,
                          iconBackground: const Color(0xFFC8ECFF),
                          iconColor: const Color(0xFF025A7B),
                          title: strings.availableNow,
                          subtitle: strings.readyForInstantHire,
                          value: _availableNow,
                          onChanged: (value) {
                            setState(() => _availableNow = value);
                            widget.onAvailableNowChanged(value);
                          },
                        ),
                        const SizedBox(height: 20),
                        _SwitchRow(
                          icon: Icons.dark_mode_rounded,
                          iconBackground: const Color(0xFFE1E7F5),
                          iconColor: const Color(0xFF334155),
                          title: strings.darkMode,
                          subtitle: strings.darkModeSubtitle,
                          value: isDarkTheme,
                          onChanged: (value) {
                            ref
                                .read(appThemeModeProvider.notifier)
                                .setDarkMode(value);
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _Panel(
                    title: strings.account,
                    accentColor: const Color(0xFF17C2F3),
                    backgroundColor: sectionCardBackground,
                    child: Column(
                      children: [
                        _RowItem(
                          icon: Icons.lock_outline_rounded,
                          title: strings.privacyAndSecurity,
                        ),
                        const SizedBox(height: 18),
                        _RowItem(
                          icon: Icons.payments_outlined,
                          title: strings.payments,
                        ),
                        const SizedBox(height: 18),
                        _RowItem(
                          icon: Icons.language_rounded,
                          title: strings.language,
                          subtitle: strings.currentLanguageName,
                          showChevron: false,
                          trailing: const LanguageToggleButton(),
                        ),
                        const SizedBox(height: 18),
                        _RowItem(
                          icon: Icons.help_outline_rounded,
                          title: strings.helpCenter,
                        ),
                        const SizedBox(height: 18),
                        Divider(height: 1, color: theme.dividerColor),
                        const SizedBox(height: 18),
                        InkWell(
                          onTap: _confirmLogout,
                          borderRadius: BorderRadius.circular(18),
                          child: Row(
                            children: [
                              Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  color: logoutBackground,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Icon(
                                  Icons.logout_rounded,
                                  color: Color(0xFFD21B1B),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Text(
                                strings.logout,
                                style:
                                    textTheme.titleMedium?.copyWith(
                                      color: const Color(0xFFD21B1B),
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                    ) ??
                                    const TextStyle(
                                      color: Color(0xFFD21B1B),
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 26),
                  Text(strings.appVersion, style: appVersionStyle),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SmallAvatar extends StatelessWidget {
  const _SmallAvatar({required this.imageUrl});
  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 54,
      height: 54,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: const Color(0x1FFFFFFF),
        borderRadius: BorderRadius.circular(18),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.network(
          imageUrl,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            color: const Color(0xFFEEF2FB),
            child: const Icon(Icons.person_rounded, color: Color(0xFF7B879A)),
          ),
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.title,
    required this.accentColor,
    required this.child,
    required this.backgroundColor,
  });

  final String title;
  final Color accentColor;
  final Color backgroundColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 26, 22, 24),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(34),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140F172A),
            blurRadius: 28,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 28,
                decoration: BoxDecoration(
                  color: accentColor,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(width: 14),
              Text(
                title,
                style:
                    theme.textTheme.titleLarge?.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ) ??
                    TextStyle(
                      color: theme.colorScheme.onSurface,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 26),
          child,
        ],
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.icon,
    required this.iconBackground,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final Color iconBackground;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: iconBackground,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(icon, color: iconColor),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style:
                    theme.textTheme.titleMedium?.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ) ??
                    TextStyle(
                      color: theme.colorScheme.onSurface,
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style:
                    theme.textTheme.bodyMedium?.copyWith(fontSize: 14) ??
                    TextStyle(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontSize: 14,
                    ),
              ),
            ],
          ),
        ),
        Switch(value: value, onChanged: onChanged),
      ],
    );
  }
}

class _RowItem extends StatelessWidget {
  const _RowItem({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.showChevron = true,
  });
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(icon, color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style:
                    theme.textTheme.titleMedium?.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ) ??
                    TextStyle(
                      color: theme.colorScheme.onSurface,
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style:
                      theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ) ??
                      TextStyle(
                        color: theme.colorScheme.primary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 12),
          trailing!,
        ] else if (showChevron)
          Icon(
            Icons.chevron_right_rounded,
            color: theme.colorScheme.onSurfaceVariant,
            size: 28,
          ),
      ],
    );
  }
}
