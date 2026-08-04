import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// A gradient-track switch — the brand gradient when on, a plain muted
/// track when off, so it reads at a glance without needing the label.
class AppToggle extends StatelessWidget {
  const AppToggle({super.key, required this.value, this.onChanged});

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return GestureDetector(
      onTap: onChanged == null ? null : () => onChanged!(!value),
      child: AnimatedContainer(
        duration: AppLayout.fast,
        curve: Curves.easeOut,
        width: 46,
        height: 27,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          color: value ? null : palette.surfaceMuted,
          gradient: value
              ? LinearGradient(colors: [palette.indigo, palette.violet])
              : null,
          border: value ? null : Border.all(color: palette.border),
        ),
        child: AnimatedAlign(
          duration: AppLayout.fast,
          curve: Curves.easeOut,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 21,
            height: 21,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: value ? Colors.white : palette.muted,
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 3,
                  offset: Offset(0, 1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
