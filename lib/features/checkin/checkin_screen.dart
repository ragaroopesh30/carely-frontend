import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/widgets/app_backdrop.dart';
import '../../core/widgets/gradient_button.dart';
import '../../core/widgets/selectable_chip.dart';
import '../mood/mood_provider.dart';

/// A structured alternative to the quick mood chips on [MoodScreen] — energy
/// level first, mood second, free text last. Still just a mood check-in
/// underneath (same POST /mood the backend already has), so no backend
/// change was needed for this screen to exist.
const _checkInMoodLabels = ['Calm', 'Anxious', 'Hopeful', 'Tired'];

class CheckInScreen extends ConsumerStatefulWidget {
  const CheckInScreen({super.key});

  @override
  ConsumerState<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends ConsumerState<CheckInScreen> {
  double _energy = 0.5;
  String? _selectedLabel = 'Calm';
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    // Energy (0.0-1.0) is the only continuous signal here, so it becomes the
    // backend's required 1-10 score; the mood chip stays the human-readable
    // label riding along with it.
    final score = (1 + _energy * 9).round().clamp(1, 10);

    final ok = await ref
        .read(moodLogControllerProvider.notifier)
        .logMood(
          score: score,
          label: _selectedLabel ?? 'Checked in',
          note: _noteController.text.trim(),
        );

    if (!mounted) return;

    if (ok) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Check-in complete. Thanks for sharing.')),
      );
    } else {
      final error = ref.read(moodLogControllerProvider).error;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_friendlyError(error))));
    }
  }

  String _friendlyError(String? error) {
    final raw = error?.toLowerCase() ?? '';
    if (raw.contains('401') || raw.contains('unauthorized')) {
      return 'Please sign in again to check in.';
    }
    return 'Could not save that just now. Please try again.';
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final palette = context.palette;
    final isLoading = ref.watch(
      moodLogControllerProvider.select((state) => state.isLoading),
    );

    return Scaffold(
      body: AppBackdrop(
        child: SafeArea(
          child: PageWidth(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.md,
                AppSpacing.xl,
                AppSpacing.xxl,
              ),
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.maybePop(context),
                      tooltip: 'Back',
                      icon: const Icon(Icons.arrow_back_rounded),
                      color: palette.heading,
                    ),
                    Expanded(
                      child: Text('Check-in', style: texts.headlineSmall),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  "What's your energy like today?",
                  style: texts.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.xl),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: palette.indigo,
                    inactiveTrackColor: palette.surfaceMuted,
                    thumbColor: palette.violet,
                    overlayColor: palette.violet.withValues(alpha: .15),
                  ),
                  child: Slider(
                    value: _energy,
                    onChanged: (value) => setState(() => _energy = value),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Running on empty', style: texts.bodySmall),
                    Text('Fully charged', style: texts.bodySmall),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxl),
                Text(
                  'PICK WHAT FITS',
                  style: texts.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: .6,
                    color: palette.muted,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final label in _checkInMoodLabels)
                      SelectableChip(
                        label: label,
                        selected: _selectedLabel == label,
                        onTap: () => setState(() => _selectedLabel = label),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                TextField(
                  controller: _noteController,
                  minLines: 3,
                  maxLines: 6,
                  decoration: const InputDecoration(
                    hintText: "What's actually on your mind...",
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                GradientButton(
                  onPressed: isLoading ? null : _submit,
                  child: isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Complete check-in'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
