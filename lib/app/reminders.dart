import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../l10n/app_localizations.dart';
import '../ui/format.dart';

/// One reminder to schedule.
@immutable
class PlannedReminder {
  const PlannedReminder(this.at, this.items, this.pages, this.minutes);

  /// Local time it fires.
  final DateTime at;

  /// Predicted review items (pages and ayah drills), pages and minutes.
  final int items;
  final int pages;
  final int minutes;

  @override
  String toString() => 'PlannedReminder($at, $items, $pages, $minutes)';
}

/// Which days get a reminder (PLAN 9.2): only days with something to
/// review, never today once today's review is done, never in the past.
abstract final class ReminderPlanner {
  /// Days ahead to schedule; the app reschedules whenever it opens.
  static const horizonDays = 7;

  /// Parses "HH:mm"; null when off or malformed.
  static (int, int)? parseTime(String? hhmm) {
    if (hhmm == null) return null;
    final p = hhmm.split(':');
    if (p.length != 2) return null;
    final h = int.tryParse(p[0]), m = int.tryParse(p[1]);
    if (h == null || m == null || h < 0 || h > 23 || m < 0 || m > 59) {
      return null;
    }
    return (h, m);
  }

  /// Most times a user can set per day.
  static const maxTimesPerDay = 2;

  /// [predict] gives (items, pages, minutes) expected on a day. Up to two
  /// daily times ([time] and [time2]); the same time twice counts once.
  static List<PlannedReminder> plan({
    required DateTime now,
    required String? time,
    String? time2,
    required bool todayComplete,
    required (int, int, int) Function(DateTime day) predict,
  }) {
    // The second time only exists next to the first.
    final first = parseTime(time);
    if (first == null) return const [];
    final times = <(int, int)>{first};
    final second = parseTime(time2);
    if (second != null) times.add(second);
    final out = <PlannedReminder>[];
    for (var d = 0; d < horizonDays; d++) {
      for (final t in times) {
        final at = DateTime(now.year, now.month, now.day + d, t.$1, t.$2);
        if (!at.isAfter(now)) continue;
        if (d == 0 && todayComplete) continue;
        final (items, pages, minutes) = predict(at);
        if (items <= 0) continue;
        out.add(PlannedReminder(at, items, pages, minutes));
      }
    }
    out.sort((a, b) => a.at.compareTo(b.at));
    return out;
  }
}

/// Local, inexact review reminders via flutter_local_notifications. No
/// exact alarms, no boot receiver, silent vibration (NOTES.md, M7).
class Reminders {
  Reminders._();
  static final Reminders instance = Reminders._();

  static const _channelId = 'review';
  static const _firstId = 100;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _ready = false;

  /// Reminders exist on Android only (and not in widget tests).
  static bool get supported =>
      !kIsWeb &&
      Platform.isAndroid &&
      !Platform.environment.containsKey('FLUTTER_TEST');

  Future<void> _init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_stat_hifz'),
      ),
    );
    _ready = true;
  }

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();

  /// Asks for the Android 13+ notification permission. True when granted
  /// (or not needed).
  Future<bool> requestPermission() async {
    if (!supported) return false;
    await _init();
    return await _android?.requestNotificationsPermission() ?? true;
  }

  /// Replaces all scheduled reminders with [planned].
  Future<void> schedule(
    List<PlannedReminder> planned, {
    required String language,
  }) async {
    if (!supported) return;
    try {
      await _init();
      final l = lookupL10n(Locale(language));
      final arabic = language == 'ar';
      String n(int v) => AppNumbers.digits('$v', arabic: arabic);
      const slots =
          ReminderPlanner.horizonDays * ReminderPlanner.maxTimesPerDay;
      for (var i = 0; i < slots; i++) {
        await _plugin.cancel(id: _firstId + i);
      }
      for (final (i, r) in planned.indexed) {
        await _plugin.zonedSchedule(
          id: _firstId + i,
          title: l.reminderTitle,
          body:
              r.pages > 0
                  ? l.reminderBody(
                    l.pagesCount(r.pages, n(r.pages)),
                    l.minutesCount(r.minutes, n(r.minutes)),
                  )
                  : l.reminderBodyShort(
                    l.minutesCount(r.minutes, n(r.minutes)),
                  ),
          // An absolute instant: correct whatever the time zone database
          // says about the device's zone.
          scheduledDate: tz.TZDateTime.from(r.at.toUtc(), tz.UTC),
          notificationDetails: NotificationDetails(
            android: AndroidNotificationDetails(
              _channelId,
              l.reminderChannel,
              channelDescription: l.reminderChannelDescription,
              importance: Importance.defaultImportance,
              priority: Priority.defaultPriority,
              enableVibration: false,
              icon: 'ic_stat_hifz',
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    } catch (e) {
      debugPrint('Reminders not scheduled: $e');
    }
  }
}
