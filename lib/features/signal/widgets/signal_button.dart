import 'package:flutter/material.dart';
import 'package:khadamati/core/models/social_models.dart';
import 'package:khadamati/features/auth/services/auth_service.dart';
import 'package:khadamati/features/signal/services/signal_service.dart';
import 'package:khadamati/features/signal/widgets/signal_dialog.dart';

class SignalButton extends StatefulWidget {
  const SignalButton({
    super.key,
    required this.targetUser,
    this.size = 40,
    this.showLabel = false,
  });

  final AppUser targetUser;
  final double size;
  final bool showLabel;

  @override
  State<SignalButton> createState() => _SignalButtonState();
}

class _SignalButtonState extends State<SignalButton> {
  bool _isCheckingSignal = true;
  bool _hasAlreadySignaled = false;

  @override
  void initState() {
    super.initState();
    _checkIfUserHasSignaled();
  }

  Future<void> _checkIfUserHasSignaled() async {
    final currentUser = AuthService.instance.currentUser;
    if (currentUser == null) {
      if (mounted) {
        setState(() => _isCheckingSignal = false);
      }
      return;
    }

    try {
      final hasSignaled = await SignalService.instance.hasUserSignaled(
        currentUser.uid,
        widget.targetUser.id,
      );

      if (mounted) {
        setState(() {
          _hasAlreadySignaled = hasSignaled;
          _isCheckingSignal = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isCheckingSignal = false);
      }
    }
  }

  Future<void> _handleSignal() async {
    final currentUser = AuthService.instance.currentUser;
    if (currentUser == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Please sign in first')));
      return;
    }

    if (_hasAlreadySignaled) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('You have already reported this user')),
        );
      return;
    }

    if (!mounted) return;

    await SignalDialog.show(
      context,
      signaledUserName: widget.targetUser.name,
      senderId: currentUser.uid,
      signaledUserId: widget.targetUser.id,
      onSignalSubmitted: () {
        if (mounted) {
          setState(() => _hasAlreadySignaled = true);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);

    if (widget.showLabel) {
      return FilledButton.icon(
        onPressed: _isCheckingSignal || _hasAlreadySignaled
            ? null
            : _handleSignal,
        style: FilledButton.styleFrom(
          backgroundColor: Colors.red.shade600,
          disabledBackgroundColor: Colors.grey.shade400,
        ),
        icon: _isCheckingSignal
            ? SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    colorScheme.onPrimary,
                  ),
                ),
              )
            : const Icon(Icons.flag_rounded),
        label: Text(_hasAlreadySignaled ? 'Reported' : 'Report'),
      );
    }

    return IconButton(
      onPressed: _isCheckingSignal || _hasAlreadySignaled
          ? null
          : _handleSignal,
      icon: Icon(
        Icons.flag_rounded,
        size: widget.size * 0.6,
        color: _hasAlreadySignaled ? Colors.grey : Colors.red.shade600,
      ),
      tooltip: _hasAlreadySignaled ? 'Already reported' : 'Report user',
    );
  }
}
