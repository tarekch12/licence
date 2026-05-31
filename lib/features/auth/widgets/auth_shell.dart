import 'package:flutter/material.dart';
import 'package:khadamati/core/providers/language_providers.dart';
import 'package:khadamati/features/auth/widgets/google_icon.dart';

class AuthScreenScaffold extends StatelessWidget {
  const AuthScreenScaffold({
    super.key,
    required this.cardTitle,
    required this.description,
    required this.fields,
    required this.primaryActionLabel,
    required this.onPrimaryAction,
    required this.switchPrompt,
    required this.switchActionLabel,
    required this.onSwitchTap,
    this.headline,
    this.dividerLabel,
    this.footerNote,
    this.isPrimaryActionLoading = false,
    this.onGoogleAction,
    this.googleActionLabel,
    this.headerAction,
  });

  final String cardTitle;
  final String? headline;
  final String description;
  final List<Widget> fields;
  final String primaryActionLabel;
  final VoidCallback? onPrimaryAction;
  final String switchPrompt;
  final String switchActionLabel;
  final VoidCallback onSwitchTap;
  final String? dividerLabel;
  final String? footerNote;
  final bool isPrimaryActionLoading;
  final VoidCallback? onGoogleAction;
  final String? googleActionLabel;
  final Widget? headerAction;

  @override
  Widget build(BuildContext context) {
    final strings = appStringsOf(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final surfaceColor = theme.cardColor;
    final surfaceTextColor = theme.textTheme.bodyLarge?.color;
    final secondaryTextColor = theme.textTheme.bodySmall?.color?.withOpacity(
      0.8,
    );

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
          child: LayoutBuilder(
            builder: (context, constraints) {
              final sheetMinHeight = constraints.maxHeight > 150
                  ? constraints.maxHeight - 150
                  : 0.0;

              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                            child: Align(
                              alignment: Alignment.topRight,
                              child: headerAction ?? const SizedBox.shrink(),
                            ),
                          ),
                          SizedBox(height: headerAction == null ? 0 : 10),
                          const _AuthHeader(),
                          const SizedBox(height: 16),
                          Container(
                            constraints: BoxConstraints(
                              minHeight: sheetMinHeight,
                            ),
                            padding: const EdgeInsets.fromLTRB(24, 26, 24, 22),
                            decoration: BoxDecoration(
                              color: surfaceColor,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(42),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  cardTitle,
                                  style: theme.textTheme.headlineMedium
                                      ?.copyWith(
                                        color: colorScheme.primary,
                                        fontSize: 24,
                                        fontWeight: FontWeight.w800,
                                      ),
                                ),
                                if (headline != null) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    headline!,
                                    style: theme.textTheme.headlineMedium
                                        ?.copyWith(
                                          color: surfaceTextColor,
                                          fontSize: 26,
                                          fontWeight: FontWeight.w800,
                                          height: 1.1,
                                        ),
                                  ),
                                ],
                                const SizedBox(height: 10),
                                Text(
                                  description,
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    color: surfaceTextColor,
                                    fontSize: 15,
                                    height: 1.45,
                                  ),
                                ),
                                const SizedBox(height: 22),
                                ..._buildFields(),
                                const SizedBox(height: 22),
                                _PrimaryActionButton(
                                  label: primaryActionLabel,
                                  isLoading: isPrimaryActionLoading,
                                  onPressed: onPrimaryAction,
                                ),
                                const SizedBox(height: 26),
                                _AuthDivider(
                                  label: dividerLabel ?? strings.orContinueWith,
                                ),
                                const SizedBox(height: 26),
                                OutlinedButton.icon(
                                  onPressed: onGoogleAction,
                                  icon: const GoogleIcon(size: 26),
                                  label: Text(
                                    googleActionLabel ??
                                        strings.continueWithGoogle,
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size(
                                      double.infinity,
                                      62,
                                    ),
                                    foregroundColor:
                                        theme.textTheme.bodyLarge?.color,
                                    side: BorderSide(
                                      color: theme.dividerColor,
                                      width: 1.3,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    textStyle: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 26),
                                Wrap(
                                  alignment: WrapAlignment.center,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: 8,
                                  runSpacing: 4,
                                  children: [
                                    Text(
                                      switchPrompt,
                                      style: theme.textTheme.bodyLarge
                                          ?.copyWith(
                                            color: surfaceTextColor,
                                            fontSize: 15,
                                          ),
                                    ),
                                    InkWell(
                                      onTap: onSwitchTap,
                                      child: Text(
                                        switchActionLabel,
                                        style: theme.textTheme.bodyLarge
                                            ?.copyWith(
                                              color: colorScheme.primary,
                                              fontSize: 17,
                                              fontWeight: FontWeight.w500,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (footerNote != null) ...[
                                  const SizedBox(height: 16),
                                  Text(
                                    footerNote!,
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: secondaryTextColor,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  List<Widget> _buildFields() {
    final items = <Widget>[];
    for (var index = 0; index < fields.length; index++) {
      items.add(fields[index]);
      if (index != fields.length - 1) {
        items.add(const SizedBox(height: 16));
      }
    }
    return items;
  }
}

class AuthInputField extends StatefulWidget {
  const AuthInputField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.leading,
    this.obscureText = false,
    this.showVisibilityToggle = false,
    this.keyboardType,
    this.labelActionText,
    this.onLabelActionTap,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData leading;
  final bool obscureText;
  final bool showVisibilityToggle;
  final TextInputType? keyboardType;
  final String? labelActionText;
  final VoidCallback? onLabelActionTap;

  @override
  State<AuthInputField> createState() => _AuthInputFieldState();
}

class _AuthInputFieldState extends State<AuthInputField> {
  late bool _isObscured;

  @override
  void initState() {
    super.initState();
    _isObscured = widget.obscureText;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final hintColor = theme.textTheme.bodyMedium?.color?.withOpacity(0.7);
    final iconColor = theme.iconTheme.color?.withOpacity(0.7);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                widget.label,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.textTheme.bodyLarge?.color,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (widget.labelActionText != null)
              InkWell(
                onTap: widget.onLabelActionTap,
                child: Text(
                  widget.labelActionText!,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colorScheme.primary,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: widget.controller,
          obscureText: _isObscured,
          keyboardType: widget.keyboardType,
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: theme.textTheme.bodyMedium?.copyWith(
              color: hintColor,
              fontSize: 16,
            ),
            prefixIcon: Icon(widget.leading, color: iconColor),
            suffixIcon: widget.showVisibilityToggle
                ? IconButton(
                    onPressed: () {
                      setState(() => _isObscured = !_isObscured);
                    },
                    icon: Icon(
                      _isObscured
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: iconColor,
                    ),
                  )
                : null,
            filled: true,
            fillColor: theme.colorScheme.surfaceContainerHighest,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 16,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: BorderSide(color: theme.dividerColor, width: 1.2),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: BorderSide(color: colorScheme.primary, width: 1.4),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: BorderSide(color: theme.dividerColor, width: 1.2),
            ),
          ),
        ),
      ],
    );
  }
}

class _AuthHeader extends StatelessWidget {
  const _AuthHeader();

  @override
  Widget build(BuildContext context) {
    final strings = appStringsOf(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Column(
      children: [
        Container(
          width: 98,
          height: 98,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colorScheme.onPrimary.withOpacity(0.14),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: colorScheme.onPrimary.withOpacity(0.24),
              width: 1.4,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.asset('assets/logo/image.png', fit: BoxFit.contain),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          strings.appName,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineMedium?.copyWith(
            color: colorScheme.onPrimary,
            fontSize: 24,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _PrimaryActionButton extends StatelessWidget {
  const _PrimaryActionButton({
    required this.label,
    required this.isLoading,
    required this.onPressed,
  });

  final String label;
  final bool isLoading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.primary,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withOpacity(0.25),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          foregroundColor: colorScheme.onPrimary,
          minimumSize: const Size(double.infinity, 62),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: isLoading
            ? SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    colorScheme.onPrimary,
                  ),
                ),
              )
            : Text(
                label,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colorScheme.onPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
    );
  }
}

class _AuthDivider extends StatelessWidget {
  const _AuthDivider({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondaryTextColor = theme.textTheme.bodySmall?.color?.withOpacity(
      0.8,
    );
    return Row(
      children: [
        Expanded(child: Divider(color: theme.dividerColor, thickness: 1.2)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: secondaryTextColor,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
            ),
          ),
        ),
        Expanded(child: Divider(color: theme.dividerColor, thickness: 1.2)),
      ],
    );
  }
}
