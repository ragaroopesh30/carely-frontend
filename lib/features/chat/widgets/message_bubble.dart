import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../app/theme.dart';

/// A single message, animated in on first build.
class MessageBubble extends StatefulWidget {
  const MessageBubble({
    super.key,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.showTimestamp = false,
  });

  final String text;
  final bool isUser;
  final DateTime timestamp;
  final bool showTimestamp;

  @override
  State<MessageBubble> createState() => _MessageBubbleState();
}

class _MessageBubbleState extends State<MessageBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 360),
  )..forward();

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textColor = widget.isUser ? Colors.white : palette.heading;

    final radius = BorderRadius.circular(AppRadius.md).copyWith(
      bottomRight: Radius.circular(widget.isUser ? 4 : AppRadius.md),
      bottomLeft: Radius.circular(widget.isUser ? AppRadius.md : 4),
    );

    return FadeTransition(
      opacity: CurvedAnimation(parent: _entrance, curve: Curves.easeOut),
      child: SlideTransition(
        position:
            Tween<Offset>(
              begin: Offset(widget.isUser ? .08 : -.08, .04),
              end: Offset.zero,
            ).animate(
              CurvedAnimation(parent: _entrance, curve: Curves.easeOutCubic),
            ),
        child: LayoutBuilder(
          builder: (context, constraints) => Column(
            crossAxisAlignment: widget.isUser
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [
              ConstrainedBox(
                // Scales with the column instead of the old fixed 315px, which
                // left thin ribbons of text on wide windows.
                constraints: BoxConstraints(
                  maxWidth: constraints.maxWidth * .82,
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 17,
                    vertical: 13,
                  ),
                  decoration: BoxDecoration(
                    color: widget.isUser ? null : palette.surfaceMuted,
                    gradient: widget.isUser
                        ? LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: palette.brandGradient,
                          )
                        : null,
                    borderRadius: radius,
                  ),
                  child: SelectableText(
                    widget.text,
                    style: context.texts.bodyLarge?.copyWith(
                      color: textColor,
                      height: 1.42,
                    ),
                  ),
                ),
              ),
              if (widget.showTimestamp) ...[
                const SizedBox(height: AppSpacing.xs),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                  ),
                  child: Text(
                    DateFormat.jm().format(widget.timestamp),
                    style: context.texts.bodySmall?.copyWith(fontSize: 11),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
            ],
          ),
        ),
      ),
    );
  }
}
