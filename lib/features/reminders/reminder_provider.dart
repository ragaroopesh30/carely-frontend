import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models/follow_up_task.dart';
import 'repository/reminder_repository.dart';

final reminderRepositoryProvider = Provider<ReminderRepository>((ref) {
  return ReminderRepository();
});

/// The single soonest pending follow-up, if any — re-fetched each time the
/// home screen is visited so it never shows a stale reminder.
final nextReminderProvider = FutureProvider.autoDispose<FollowUpTask?>((
  ref,
) async {
  final reminders = await ref
      .read(reminderRepositoryProvider)
      .listPending(limit: 1);
  return reminders.isEmpty ? null : reminders.first;
});
