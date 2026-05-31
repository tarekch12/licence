import 'package:flutter/material.dart';
import 'package:khadamati/features/signal/services/signal_service.dart';

class SignalDialog extends StatefulWidget {
  const SignalDialog({
    super.key,
    required this.signaledUserName,
    required this.senderId,
    required this.signaledUserId,
  });

  final String signaledUserName;
  final String senderId;
  final String signaledUserId;

  static Future<void> show(
    BuildContext context, {
    required String signaledUserName,
    required String senderId,
    required String signaledUserId,
    required VoidCallback onSignalSubmitted,
  }) {
    return showDialog(
      context: context,
      builder: (_) => SignalDialog(
        signaledUserName: signaledUserName,
        senderId: senderId,
        signaledUserId: signaledUserId,
      ),
      barrierDismissible: false,
    ).then((result) {
      if (result == true) {
        onSignalSubmitted();
      }
    });
  }

  @override
  State<SignalDialog> createState() => _SignalDialogState();
}

class _SignalDialogState extends State<SignalDialog> {
  late final TextEditingController _reasonController;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _reasonController = TextEditingController();
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _handleSubmit(String senderId, String signaledUserId) async {
    final reason = _reasonController.text.trim();

    if (reason.isEmpty) {
      _showMessage('Please enter a reason');
      return;
    }

    if (reason.length < 10) {
      _showMessage('Reason must be at least 10 characters');
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      await SignalService.instance.submitSignal(
        senderId: senderId,
        signaledUserId: signaledUserId,
        reason: reason,
      );

      if (!mounted) return;

      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context, true);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Report submitted successfully')),
        );
    } on SignalException catch (e) {
      _showMessage(e.message);
    } catch (e) {
      _showMessage('An error occurred');
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);

    return AlertDialog(
      title: Text(
        'Report ${widget.signaledUserName}',
        style: TextStyle(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Please describe why you are reporting this user:',
              style: TextStyle(
                color: colorScheme.onSurfaceVariant,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _reasonController,
              minLines: 4,
              maxLines: 6,
              enabled: !_isSubmitting,
              maxLength: 500,
              decoration: InputDecoration(
                hintText: 'Enter your reason here...',
                hintStyle: TextStyle(color: colorScheme.onSurfaceVariant),
                filled: true,
                fillColor: colorScheme.surfaceContainerHighest,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: colorScheme.primary,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.pop(context),
          child: Text(
            'Cancel',
            style: TextStyle(color: colorScheme.onSurfaceVariant),
          ),
        ),
        FilledButton(
          onPressed: _isSubmitting
              ? null
              : () => _handleSubmit(widget.senderId, widget.signaledUserId),
          style: FilledButton.styleFrom(backgroundColor: colorScheme.primary),
          child: _isSubmitting
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      colorScheme.onPrimary,
                    ),
                  ),
                )
              : const Text('Report'),
        ),
      ],
      backgroundColor: colorScheme.surfaceContainer,
      surfaceTintColor: colorScheme.surfaceTint,
    );
  }
}
