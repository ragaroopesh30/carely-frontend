import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// A persistent-state chip — for choosing one of several options (a mood, a
/// filter), as opposed to [HoverLift]'s one-shot action chips. Selected
/// inverts to a solid fill; unselected stays a quiet outline.
class SelectableChip extends StatelessWidget {
  const SelectableChip({
    super.key,
    required this.label,
    required this.selected,
    this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppLayout.fast,
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          color: selected ? palette.heading : palette.surfaceMuted,
          border: Border.all(
            color: selected ? palette.heading : palette.border,
          ),
        ),
        child: Text(
          label,
          style: context.texts.bodyMedium?.copyWith(
            color: selected ? palette.background : palette.heading,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
