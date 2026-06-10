import 'package:flutter/material.dart';

enum ActionButtonStyle {
  filled,
  outlined,
  text,
}

class ActionButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final ActionButtonStyle style;
  final IconData? icon;
  final double? width;
  final double height;
  final Color? color;

  const ActionButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.style = ActionButtonStyle.filled,
    this.icon,
    this.width,
    this.height = 48.0,
    this.color,
  });

  @override
  State<ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<ActionButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEnabled = widget.onPressed != null && !widget.isLoading;

    final primaryColor = widget.color ?? theme.colorScheme.primary;
    final onPrimaryColor = widget.style == ActionButtonStyle.filled
        ? theme.colorScheme.onPrimary
        : primaryColor;

    // Custom loading spinner
    final loadingIndicator = SizedBox(
      height: 20,
      width: 20,
      child: CircularProgressIndicator(
        strokeWidth: 2.5,
        valueColor: AlwaysStoppedAnimation<Color>(
          widget.style == ActionButtonStyle.filled
              ? Colors.white
              : primaryColor,
        ),
      ),
    );

    // Build the inside content (icon + text or just text)
    final labelWidget = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.icon != null) ...[
          Icon(
            widget.icon,
            size: 20,
            color: widget.style == ActionButtonStyle.filled
                ? Colors.white
                : primaryColor,
          ),
          const SizedBox(width: 8),
        ],
        Text(widget.text),
      ],
    );

    // Dynamic Scale Animation on Hover
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: isEnabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeInOut,
        transform: Matrix4.identity()
          ..scale(_isHovered && isEnabled ? 1.02 : 1.0),
        width: widget.width,
        height: widget.height,
        child: _buildButton(
          context: context,
          theme: theme,
          isEnabled: isEnabled,
          primaryColor: primaryColor,
          onPrimaryColor: onPrimaryColor,
          child: widget.isLoading ? loadingIndicator : labelWidget,
        ),
      ),
    );
  }

  Widget _buildButton({
    required BuildContext context,
    required ThemeData theme,
    required bool isEnabled,
    required Color primaryColor,
    required Color onPrimaryColor,
    required Widget child,
  }) {
    switch (widget.style) {
      case ActionButtonStyle.outlined:
        return OutlinedButton(
          onPressed: isEnabled ? widget.onPressed : null,
          style: OutlinedButton.styleFrom(
            foregroundColor: primaryColor,
            side: BorderSide(
              color: isEnabled
                  ? primaryColor
                  : theme.disabledColor.withOpacity(0.5),
              width: 1.5,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: child,
        );
      case ActionButtonStyle.text:
        return TextButton(
          onPressed: isEnabled ? widget.onPressed : null,
          style: TextButton.styleFrom(
            foregroundColor: primaryColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: child,
        );
      case ActionButtonStyle.filled:
      default:
        return ElevatedButton(
          onPressed: isEnabled ? widget.onPressed : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            foregroundColor: onPrimaryColor,
            disabledBackgroundColor: theme.disabledColor.withOpacity(0.1),
            disabledForegroundColor: theme.disabledColor.withOpacity(0.38),
            elevation: _isHovered && isEnabled ? 2 : 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: child,
        );
    }
  }
}
