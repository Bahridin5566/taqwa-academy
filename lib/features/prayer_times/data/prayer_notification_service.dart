import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:taqwa_academy/features/prayer_times/data/prayer_notification_planner.dart';
import 'package:taqwa_academy/features/prayer_times/debug/prayer_times_debug_log.dart';
import 'package:taqwa_academy/features/prayer_times/domain/daily_prayer_schedule.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_name.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_notification_diagnostics.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_notification_id.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_notification_settings.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_schedule_metadata.dart';
import 'package:taqwa_academy/features/prayer_times/domain/scheduled_prayer_notification.dart';

class PrayerNotificationService {
  PrayerNotificationService(this._plugin, {PrayerNotificationPlanner? planner})
    : _planner = planner ?? const PrayerNotificationPlanner();

  static const channelId = 'prayer_times_v1';
  static const channelName = 'Prayer times';

  final FlutterLocalNotificationsPlugin _plugin;
  final PrayerNotificationPlanner _planner;
  bool _initialized = false;
  bool _testingMode = false;
  List<ScheduledPrayerNotification> _lastPlanned = const [];
  PrayerNotificationDiagnostics? _lastDiagnostics;
  Future<void> _rescheduleChain = Future<void>.value();
  int _rescheduleGeneration = 0;

  List<ScheduledPrayerNotification> get lastPlanned => _lastPlanned;
  PrayerNotificationDiagnostics? get lastDiagnostics => _lastDiagnostics;

  static Future<PrayerNotificationService> create() async {
    final plugin = FlutterLocalNotificationsPlugin();
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    await plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
    );
    final service = PrayerNotificationService(plugin);
    await service._ensureChannel();
    service._initialized = true;
    return service;
  }

  @visibleForTesting
  static PrayerNotificationService forTesting({
    PrayerNotificationPlanner? planner,
  }) {
    final service = PrayerNotificationService(
      FlutterLocalNotificationsPlugin(),
      planner: planner,
    );
    service._initialized = true;
    service._testingMode = true;
    return service;
  }

  @visibleForTesting
  int get rescheduleGeneration => _rescheduleGeneration;

  PrayerNotificationChannelInfo get channelInfo =>
      const PrayerNotificationChannelInfo(
        channelId: channelId,
        channelName: channelName,
        importance: 'defaultImportance',
        soundEnabled: true,
        vibrationEnabled: true,
      );

  Future<void> _ensureChannel() async {
    const channel = AndroidNotificationChannel(
      channelId,
      channelName,
      description: 'Local prayer time reminders',
      importance: Importance.defaultImportance,
    );
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);
  }

  Future<bool> requestPermission() async {
    final android =
        _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
    if (android != null) {
      final granted = await android.requestNotificationsPermission();
      return granted ?? false;
    }

    final ios =
        _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >();
    if (ios != null) {
      final granted = await ios.requestPermissions(alert: true, sound: true);
      return granted ?? false;
    }

    final status = await Permission.notification.request();
    return status.isGranted;
  }

  Future<bool> hasPermission() async {
    final status = await Permission.notification.status;
    return status.isGranted;
  }

  Future<bool> openSystemSettings() async {
    return openAppSettings();
  }

  Future<void> cancelPrayerNotificationsForRange({
    required DateTime startDate,
    required int dayCount,
  }) async {
    if (_testingMode) return;
    for (final id in _planner.idsForRange(
      startDate: startDate,
      dayCount: dayCount,
    )) {
      await _plugin.cancel(id);
    }
  }

  Future<List<ScheduledPrayerNotification>> reschedule({
    required List<DailyPrayerSchedule> schedules,
    required PrayerNotificationSettings settings,
    required String timezoneId,
    required String notificationTitle,
    required String Function(PrayerName prayer) bodyForPrayer,
    int daysAhead = 7,
    PrayerScheduleMetadata? metadata,
    DateTime? rangeStartDate,
    DateTime? nowUtc,
  }) {
    return _enqueueReschedule(
      () => _rescheduleInternal(
        schedules: schedules,
        settings: settings,
        timezoneId: timezoneId,
        notificationTitle: notificationTitle,
        bodyForPrayer: bodyForPrayer,
        daysAhead: daysAhead,
        metadata: metadata,
        rangeStartDate: rangeStartDate,
        nowUtc: nowUtc,
      ),
    );
  }

  Future<T> _enqueueReschedule<T>(Future<T> Function() job) {
    final result = _rescheduleChain.then((_) => job());
    _rescheduleChain = result.then((_) {}, onError: (_) {});
    return result;
  }

  Future<List<ScheduledPrayerNotification>> _rescheduleInternal({
    required List<DailyPrayerSchedule> schedules,
    required PrayerNotificationSettings settings,
    required String timezoneId,
    required String notificationTitle,
    required String Function(PrayerName prayer) bodyForPrayer,
    required int daysAhead,
    PrayerScheduleMetadata? metadata,
    DateTime? rangeStartDate,
    DateTime? nowUtc,
  }) async {
    _rescheduleGeneration++;
    if (!_initialized) return const [];

    final location = tz.getLocation(timezoneId);
    final nowLocal = tz.TZDateTime.now(location);
    final effectiveNowUtc = (nowUtc ?? DateTime.now()).toUtc();
    final start =
        rangeStartDate ??
        (schedules.isNotEmpty
            ? schedules.first.date
            : DateTime(nowLocal.year, nowLocal.month, nowLocal.day));

    if (!settings.masterEnabled) {
      await cancelPrayerNotificationsForRange(
        startDate: start,
        dayCount: daysAhead,
      );
      _lastPlanned = const [];
      _lastDiagnostics = _buildDiagnostics(
        planned: _lastPlanned,
        outcomes: const [],
        pending: const [],
        timezoneId: timezoneId,
        todaySchedule: _todaySchedule(schedules, start),
        completedAt: effectiveNowUtc,
      );
      return _lastPlanned;
    }

    if (!_testingMode && !await hasPermission()) {
      _lastPlanned = const [];
      _lastDiagnostics = _buildDiagnostics(
        planned: _lastPlanned,
        outcomes: const [],
        pending: const [],
        timezoneId: timezoneId,
        todaySchedule: _todaySchedule(schedules, start),
        completedAt: effectiveNowUtc,
        error: 'notification permission not granted',
      );
      return _lastPlanned;
    }

    final outcomes = _planner.planDetailed(
      schedules: schedules,
      settings: settings,
      timezoneId: timezoneId,
      nowLocal: nowLocal,
      daysAhead: daysAhead,
      metadata: metadata,
      nowUtc: effectiveNowUtc,
    );
    final planned =
        outcomes
            .where((o) => o.planned != null)
            .map((o) => o.planned!)
            .toList();

    await cancelPrayerNotificationsForRange(
      startDate: start,
      dayCount: daysAhead,
    );

    if (!_testingMode) {
      for (final item in planned) {
        final scheduled = tz.TZDateTime.parse(location, item.scheduledLocalIso);
        await _plugin.zonedSchedule(
          item.notificationId,
          notificationTitle,
          bodyForPrayer(item.prayer),
          scheduled,
          _notificationDetails(),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    }

    _lastPlanned = planned;
    final pending = await _loadPendingRows(planned);
    _lastDiagnostics = _buildDiagnostics(
      planned: planned,
      outcomes: outcomes,
      pending: pending,
      timezoneId: timezoneId,
      todaySchedule: _todaySchedule(schedules, start),
      completedAt: effectiveNowUtc,
    );
    _logAsrDebug(_lastDiagnostics!.asrToday);
    return planned;
  }

  DailyPrayerSchedule? _todaySchedule(
    List<DailyPrayerSchedule> schedules,
    DateTime startDate,
  ) {
    final key = PrayerNotificationIds.dateKey(startDate);
    for (final schedule in schedules) {
      if (PrayerNotificationIds.dateKey(schedule.date) == key) {
        return schedule;
      }
    }
    return schedules.isNotEmpty ? schedules.first : null;
  }

  Future<List<PendingNotificationRow>> _loadPendingRows(
    List<ScheduledPrayerNotification> planned,
  ) async {
    if (_testingMode) return const [];
    final requests = await _plugin.pendingNotificationRequests();
    final byId = {for (final p in planned) p.notificationId: p};
    return requests
        .map(
          (r) => PendingNotificationRow(
            notificationId: r.id,
            title: r.title,
            body: r.body,
            payload: r.payload,
            foundInPlanned: byId[r.id],
          ),
        )
        .toList()
      ..sort((a, b) => a.notificationId.compareTo(b.notificationId));
  }

  PrayerNotificationDiagnostics _buildDiagnostics({
    required List<ScheduledPrayerNotification> planned,
    required List<PrayerNotificationPlanOutcome> outcomes,
    required List<PendingNotificationRow> pending,
    required String timezoneId,
    required DailyPrayerSchedule? todaySchedule,
    required DateTime completedAt,
    String? error,
  }) {
    final deviceTz = DateTime.now().timeZoneName;
    final asrToday = _buildAsrTodayDiagnostic(
      timezoneId: timezoneId,
      deviceTimezoneId: deviceTz,
      todaySchedule: todaySchedule,
      planned: planned,
      pending: pending,
      outcomes: outcomes,
      nowLocal: tz.TZDateTime.now(tz.getLocation(timezoneId)),
    );
    return PrayerNotificationDiagnostics(
      planned: planned,
      outcomes: outcomes,
      pending: pending,
      asrToday: asrToday,
      channel: channelInfo,
      deviceTimezoneId: deviceTz,
      locationTimezoneId: timezoneId,
      rescheduleCompletedAtUtc: completedAt,
      lastRescheduleError: error,
    );
  }

  AsrTodayDiagnostic? _buildAsrTodayDiagnostic({
    required String timezoneId,
    required String deviceTimezoneId,
    required DailyPrayerSchedule? todaySchedule,
    required List<ScheduledPrayerNotification> planned,
    required List<PendingNotificationRow> pending,
    required List<PrayerNotificationPlanOutcome> outcomes,
    required tz.TZDateTime nowLocal,
  }) {
    if (todaySchedule == null) return null;

    final date = DateTime(
      todaySchedule.date.year,
      todaySchedule.date.month,
      todaySchedule.date.day,
    );
    final dateKey = PrayerNotificationIds.dateKey(date);
    final notificationId = PrayerNotificationIds.forDateAndPrayer(
      date,
      PrayerName.asr,
    );
    final entry = todaySchedule.entryFor(PrayerName.asr);
    if (entry == null) {
      return AsrTodayDiagnostic(
        dateKey: dateKey,
        expectedLocalTime: '—',
        expectedUtcIso: '—',
        notificationId: notificationId,
        foundInPending: false,
        foundInPlanned: false,
        skipReason: PrayerNotificationSkipReason.missingEntry,
        scheduleTimezoneId: timezoneId,
        deviceTimezoneId: deviceTimezoneId,
        locationTimezoneId: timezoneId,
      );
    }

    final location = tz.getLocation(timezoneId);
    final displayedLocal = tz.TZDateTime.fromMillisecondsSinceEpoch(
      location,
      entry.instantUtc.toUtc().millisecondsSinceEpoch,
    );
    final plannedAsr = planned.where(
      (p) => p.prayer == PrayerName.asr && p.dateKey == dateKey,
    );
    final outcome = outcomes.where(
      (o) => o.prayer == PrayerName.asr && o.dateKey == dateKey,
    );
    final foundInPlanned = plannedAsr.isNotEmpty;
    final foundInPending = pending.any(
      (p) => p.notificationId == notificationId,
    );
    final scheduledLocal =
        foundInPlanned
            ? tz.TZDateTime.parse(location, plannedAsr.first.scheduledLocalIso)
            : displayedLocal;

    return AsrTodayDiagnostic(
      dateKey: dateKey,
      expectedLocalTime: _hm(displayedLocal),
      expectedUtcIso: entry.instantUtc.toUtc().toIso8601String(),
      notificationId: notificationId,
      foundInPending: foundInPending,
      foundInPlanned: foundInPlanned,
      skipReason:
          foundInPlanned
              ? null
              : outcome.isNotEmpty
              ? outcome.first.skipReason
              : PrayerNotificationSkipReason.notInFuture,
      scheduleTimezoneId: timezoneId,
      deviceTimezoneId: deviceTimezoneId,
      locationTimezoneId: timezoneId,
      isAfterNow: scheduledLocal.toUtc().isAfter(DateTime.now().toUtc()),
      displayedLocalTime: _hm(displayedLocal),
      scheduledLocalTime: _hm(scheduledLocal),
      nowLocalTime: _hm(nowLocal),
    );
  }

  void _logAsrDebug(AsrTodayDiagnostic? asr) {
    if (asr == null) return;
    PrayerTimesDebugLog.section('Asr notification diagnostic');
    PrayerTimesDebugLog.log('displayed local: ${asr.displayedLocalTime}');
    PrayerTimesDebugLog.log('instantUtc: ${asr.expectedUtcIso}');
    PrayerTimesDebugLog.log('schedule timezone: ${asr.scheduleTimezoneId}');
    PrayerTimesDebugLog.log('scheduled local: ${asr.scheduledLocalTime}');
    PrayerTimesDebugLog.log('now local: ${asr.nowLocalTime}');
    PrayerTimesDebugLog.log('isAfterNow: ${asr.isAfterNow}');
    PrayerTimesDebugLog.log('notification ID: ${asr.notificationId}');
    PrayerTimesDebugLog.log('found in pending: ${asr.foundInPending}');
    PrayerTimesDebugLog.log('found in planned: ${asr.foundInPlanned}');
    if (asr.skipReason != null) {
      PrayerTimesDebugLog.log('skip reason: ${asr.skipReason!.code}');
    }
  }

  NotificationDetails _notificationDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
      iOS: DarwinNotificationDetails(),
    );
  }

  static String _hm(tz.TZDateTime value) {
    final h = value.hour.toString().padLeft(2, '0');
    final m = value.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}
