import 'package:flutter/material.dart';

import '../models/return_result.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'my_snack_bar.dart';

/// Primary button running an async action: shows a spinner while
/// [onPressed] runs, then a [MySnackBar] with the result message (if any).
///
/// ```dart
/// MyProgressButton(
///   label: 'Confirmer',
///   onPressed: () => context.read<XCubit>().doSomething(),
/// )
/// ```
class MyProgressButton extends StatefulWidget {
  const MyProgressButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.color,
  });

  final String label;
  final Future<ReturnResult> Function()? onPressed;
  final IconData? icon;
  final Color? color;

  @override
  State<MyProgressButton> createState() => _MyProgressButtonState();
}

class _MyProgressButtonState extends State<MyProgressButton> {
  bool _isLoading = false;

  Future<void> _run() async {
    final action = widget.onPressed;
    if (action == null || _isLoading) return;
    setState(() => _isLoading = true);
    ReturnResult result;
    try {
      result = await action();
    } catch (e) {
      result = ReturnResult(state: false, message: e.toString());
    }
    if (!mounted) return;
    setState(() => _isLoading = false);
    if (result.message.isNotEmpty) MySnackBar.show(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final bg = widget.color ?? AppColors.primary;
    final enabled = widget.onPressed != null && !_isLoading;
    return SizedBox(
      width: double.infinity,
      height: AppTheme.buttonHeight,
      child: ElevatedButton(
        onPressed: enabled ? _run : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: Colors.white,
          disabledBackgroundColor: _isLoading ? bg : AppColors.border,
          disabledForegroundColor: _isLoading ? Colors.white : AppColors.muted,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.controlRadius),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.icon != null) ...[
                    Icon(widget.icon, size: 20),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      widget.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
