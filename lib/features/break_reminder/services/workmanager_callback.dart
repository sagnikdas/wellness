import 'dart:isolate';
// import 'package:workmanager/workmanager.dart'; // Temporarily disabled
import '../../../shared/services/notification_service.dart';

// This is the callback that the WorkManager will call
@pragma('vm:entry-point')
void callbackDispatcher() {
  // Temporarily disabled workmanager functionality
  print('WorkManager callback disabled temporarily');
  /*
  Workmanager().executeTask((taskName, inputData) async {
    try {
      switch (taskName) {
        case 'breakReminderTask':
          await _handleBreakReminder(inputData);
          break;
        case 'twentyTwentyTwentyTask':
          await _handleTwentyTwentyReminder(inputData);
          break;
      }
      return Future.value(true);
    } catch (e) {
      return Future.value(false);
    }
  });
  */
}

// Temporarily provides stub implementation for break reminder functionality
Future<void> scheduleBreakReminders({
  required bool enableBreakReminders,
  required int breakInterval,
}) async {
  print('Break reminders scheduling temporarily disabled');
}

// Stub implementation for 20-20-20 rule reminders
Future<void> scheduleTwentyTwentyTwentyReminders({
  required bool enableTwentyTwentyTwenty,
}) async {
  print('20-20-20 reminders scheduling temporarily disabled');
}

// Stub implementation for handling break reminder
Future<void> _handleBreakReminder(Map<String, dynamic>? inputData) async {
  print('Break reminder handling temporarily disabled');
}

// Stub implementation for handling 20-20-20 rule reminder
Future<void> _handleTwentyTwentyReminder(Map<String, dynamic>? inputData) async {
  print('20-20-20 reminder handling temporarily disabled');
}
