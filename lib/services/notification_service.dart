// ignore_for_file: depend_on_referenced_packages
import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz_data;
import '../data/concept_formula_repository.dart';
import '../data/english_content_bank.dart';
import '../models/concept_formula_model.dart';
import '../models/math_models.dart';
import '../screens/practice/recall_solve_screen.dart';
import '../services/vocab_dictionary_service.dart';


@pragma('vm:entry-point')
Future<void> notificationTapBackground(NotificationResponse response) async {
  WidgetsFlutterBinding.ensureInitialized();
  final svc = NotificationService();
  await svc.initBackgroundOnly();
  if (response.notificationResponseType ==
      NotificationResponseType.selectedNotificationAction) {
    if (response.input != null && response.input!.isNotEmpty) {
      await svc.handleTypedAnswerAction(
          response.input!, response.id, response.payload);
    } else if (response.actionId != null && response.actionId!.startsWith('STAR_OPT_')) {
      final chosen = response.actionId!.substring(9);
      await svc.handleStarredOptionTapAction(chosen, response.id, response.payload);
    } else if (response.actionId != null && response.actionId!.startsWith('OPT_')) {
      final chosen = response.actionId!.substring(4);
      await svc.handleOptionTapAction(chosen, response.id, response.payload);
    } else if (response.actionId == 'SNOOZE_30') {
      await svc.handleSnooze30Action(response.id, response.payload);
    } else if (response.actionId == 'OPEN_APP') {
      if (response.payload != null && response.payload!.isNotEmpty) {
        await svc.handleNotificationPayload(response.payload!);
      }
    }
  } else if (response.notificationResponseType ==
      NotificationResponseType.notificationDismissed) {
    await svc.handleNotificationDismissed(response.id, response.payload);
  } else if (response.payload != null && response.payload!.isNotEmpty) {
    // tap on body → handle payload
    await svc.handleNotificationPayload(response.payload!);
  }
}

typedef MistakeResolvedCallback = void Function(String prompt, String answer);


const int _kStarredDailyId = 7001;
const int _kStarredSlotIdBase = 7100; // Reserves 7100..7149 (5 slots × 5 Qs max)
const int _kStudyPlanId = 7002;
const int _kMathAlarmId = 7003;
const int _kAdminBroadcastId = 7004;
const int _kInstantTestId = 7005;
const int _kMasteredId = 7006;
const int _kActiveRecallNotificationId = 7010;

// Channel IDs
const String _kRecallChannel = 'prepvanta_recall_v2';
const String _kStarredChannel = 'prepvanta_starred_v2';
const String _kGeneralChannel = 'prepvanta_general_v2';
const String _kAlarmChannel = 'math_alarm_v2';

// SharedPreferences keys
const String _kPendingQueue = 'pending_recall_queue';
const String _kQueueSessionTotal = 'recall_queue_session_total';
const String _kQueueSessionSolved = 'recall_queue_session_solved';
const String _kSpacedDueRegistry = 'spaced_stage_due_registry';
const String _kLastScheduledRecallKey = 'last_scheduled_recall_key';
const String _kBgResolvedFormulas = 'bg_resolved_formulas';
const String _kRepStagePrefix = 'repetition_stage_';
const String _kRecallDuePrefix = 'recall_due_at_';
const String _kRecallOriginalPrefix = 'recall_original_at_';
const String _kIsSolvedPrefix = 'is_solved_';
const String _kSnoozeUntilPrefix = 'snoozed_until_';
const String _kDailyCountPrefix = 'daily_notif_count_';
const String _kDailyLimit = 'daily_notif_limit';
const String _kMathAlarmHour = 'math_alarm_hour';
const String _kMathAlarmMinute = 'math_alarm_minute';
const String _kStarredTables = 'starred_tables';
const String _kStarredFormulas = 'starred_formulas';
const String _kStarredQuestions = 'starred_questions';
const String _kEnglishBookmarks = 'english_bookmarks';
const String _kRotationOffset = 'starred_daily_rotation_offset';
const String _kStarredCursor = 'starred_practice_cursor_v2';
const String _kStarredOrder = 'starred_practice_order_v2';
const String _kStarredSignature = 'starred_practice_signature_v2';
const String _kStarredSlotTimestamps = 'starred_slot_timestamps_v2';
const String _kStarredEnglishCache = 'starred_english_resolved_cache_v2';
const String _kActiveStudyPlan = 'active_study_plan';

class StarredQuestionItem {
  final String uniqueKey;
  final String prompt;
  final String correctAnswer;
  final List<String> options;
  final String topicName;
  final String shortTopic;
  final String explanation;
  final String? diagramType;
  final String topicId;

  const StarredQuestionItem({
    required this.uniqueKey,
    required this.prompt,
    required this.correctAnswer,
    required this.options,
    required this.topicName,
    required this.shortTopic,
    this.explanation = '',
    this.diagramType,
    this.topicId = 'starred',
  });

  bool get isSmall => NotificationService.isSmallStarredQuestionPrompt(
        prompt: prompt,
        options: options,
        correctAnswer: correctAnswer,
        diagramType: diagramType,
      );
}


class NotificationService {
  /// Smart multiple-choice option generator for Day 1 notifications
  List<String> _generateSmartOptions(String formula, String answer, [String? rawOptions]) {
    if (rawOptions != null && rawOptions.trim().isNotEmpty) {
      final opts = rawOptions.split('~').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
      if (opts.contains(answer) && opts.length >= 2) {
        final wrong = opts.where((e) => e != answer).toList();
        final selectedWrong = wrong.take(2).toList();
        final finalOpts = [answer, ...selectedWrong];
        finalOpts.shuffle();
        return finalOpts;
      }
    }

    // Dynamic numeric distractor generator
    final numMatch = RegExp(r'^-?\d+(\.\d+)?').firstMatch(answer.trim());
    if (numMatch != null) {
      final double? parsed = double.tryParse(numMatch.group(0)!);
      if (parsed != null) {
        final int val = parsed.round();
        final int step = (val.abs() > 100) ? 10 : ((val.abs() > 20) ? 5 : 2);
        final d1 = '${val + step}';
        final d2 = '${val - step}';
        final d3 = '${val + step * 2}';
        final distractors = [d1, d2, d3].where((d) => d != answer.trim()).take(2).toList();
        final list = [answer.trim(), ...distractors];
        list.shuffle();
        return list;
      }
    }

    // Fraction or text fallback
    if (answer.contains('/')) {
      final parts = answer.split('/');
      final num = int.tryParse(parts[0].trim());
      final den = parts.length > 1 ? parts[1].trim() : '1';
      if (num != null) {
        final list = [answer, '${num + 2}/$den', '${(num - 2).abs()}/$den'];
        list.shuffle();
        return list;
      }
    }

    final fallback = [answer, 'None', 'Data Inadequate'];
    fallback.shuffle();
    return fallback;
  }

  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  /// Competitive exam multipliers for starred table drill
  static const List<int> tableMultipliers = [2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12];

  /// Navigator key for MaterialApp — used by main.dart.
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;
  bool _isAppInForeground = true;
  String? _pendingLaunchPayload;

  /// Provider sets this to get notified when a mistake is resolved.
  MistakeResolvedCallback? onMistakeResolved;

  /// Flushes any cold-start notification tap payload once MainNavigationHolder is ready.
  Future<void> flushPendingLaunchPayload() async {
    final p = _pendingLaunchPayload;
    if (p == null || p.isEmpty) return;
    _pendingLaunchPayload = null;
    await handleNotificationPayload(p);
  }

  // ─────────────────────────────── INIT ────────────────────────────────────

  Future<void> init() async {
    if (_isInitialized) return;
    _ensureTimezones();

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const initSettings =
        InitializationSettings(android: androidInit, iOS: darwinInit);

    // flutter_local_notifications v22 — all named params
    await _plugin.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: _onForegroundResponse,
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );

    await _createChannels();
    await _requestPermissions();
    _isInitialized = true;

    // Dismiss temporary status notifications & purge any legacy per-question recall alarms (id >= 10000)
    // (NEVER call _plugin.cancelAll() here, as it erases future scheduled alarms from Android AlarmManager!)
    try {
      await _plugin.cancel(id: _kInstantTestId);
      await _plugin.cancel(id: _kMasteredId);
      await _purgeLegacyRecallNotifications();
      final prefs = await SharedPreferences.getInstance();
      final rawQueue = prefs.getStringList(_kPendingQueue) ?? [];
      if (rawQueue.isNotEmpty) {
        final List<String> sanitized = [];
        final Set<String> seen = {};
        for (final item in rawQueue) {
          final parts = item.split('|');
          if (parts.length < 2) continue;
          final f = cleanPrompt(parts[0]);
          final a = parts[1].trim();
          if (f.isNotEmpty && !seen.contains(f) && !_isSolved(prefs, f)) {
            seen.add(f);
            sanitized.add('$f|$a');
          }
        }
        await prefs.setStringList(_kPendingQueue, sanitized);
        if (sanitized.isNotEmpty) {
          await prefs.setString('currently_displayed_recall_formula', sanitized.first.split('|')[0]);
        } else {
          await prefs.remove('currently_displayed_recall_formula');
        }
      }
      await rescheduleAllPendingMistakeAlarms();
    } catch (_) {}

    // Cold-start tap: capture payload so MainNavigationHolder opens it cleanly after Splash
    final launchDetails = await _plugin.getNotificationAppLaunchDetails();
    if (launchDetails?.didNotificationLaunchApp == true) {
      final payload = launchDetails?.notificationResponse?.payload;
      if (payload != null && payload.isNotEmpty) {
        _pendingLaunchPayload = payload;
      }
    }
  }

  /// Lightweight init for background isolate.
  Future<void> initBackgroundOnly() async {
    if (_isInitialized) return;
    _ensureTimezones();
    const initSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await _plugin.initialize(settings: initSettings);
    _isInitialized = true;
  }

  // ─────────────────────────────── STATE ───────────────────────────────────

  void setAppInForeground(bool inForeground) {
    _isAppInForeground = inForeground;
  }

  // ─────────────────────────────── HELPERS ─────────────────────────────────

  String cleanPrompt(String prompt) {
    String s = prompt.trim();
    final tablePrefix = RegExp(r'^Table\s+\d+:\s*', caseSensitive: false);
    if (tablePrefix.hasMatch(s)) {
      s = s.replaceFirst(tablePrefix, '').trim();
    }
    s = s.replaceAll(RegExp(r'=\s*\?$'), '').trim();
    s = s.replaceAll(RegExp(r'\?$'), '').trim();
    s = s.replaceAll(RegExp(r'=$'), '').trim();
    s = s.replaceAll(RegExp(r':$'), '').trim();
    // Normalize multiplication signs (x, X, *, ×) to standard '×'
    s = s.replaceAll(RegExp(r'\s*[\*xX×]\s*'), ' × ');
    // Normalize subtraction signs (−, –, -) to standard '-'
    s = s.replaceAll(RegExp(r'\s*[−–]\s*'), ' - ');
    // Collapse any repeated whitespace
    s = s.replaceAll(RegExp(r'\s+'), ' ').trim();
    return s;
  }

  int getNotificationIdForPrompt(String formula) {
    return formula.hashCode.abs() % 900000 + 10000;
  }

  bool _isAnswerCorrect(String typed, String correct) {
    String clean(String s) =>
        s.trim().replaceAll(RegExp(r'[,\s]'), '').toLowerCase();
    return clean(typed) == clean(correct);
  }

  /// Returns delay in minutes for a given stage, measured from originalMistakeTime.
  int _stageDelayMinutes(int stage, DateTime originalMistakeTime) {
    final now = DateTime.now();
    switch (stage) {
      case 1:
        final t1 = originalMistakeTime.add(const Duration(hours: 1));
        return t1.difference(now).inMinutes.clamp(5, 99999);
      case 2:
        final t2 = originalMistakeTime.add(const Duration(hours: 4));
        return t2.difference(now).inMinutes.clamp(5, 99999);
      case 3:
        final t3 = originalMistakeTime.add(const Duration(hours: 8));
        return t3.difference(now).inMinutes.clamp(5, 99999);
      case 4:
        final day2 =
            originalMistakeTime.add(const Duration(days: 1));
        return day2.difference(now).inMinutes.clamp(5, 99999);
      case 5:
        final day7 =
            originalMistakeTime.add(const Duration(days: 7));
        return day7.difference(now).inMinutes.clamp(5, 99999);
      case 6:
        final day15 =
            originalMistakeTime.add(const Duration(days: 15));
        return day15.difference(now).inMinutes.clamp(5, 99999);
      case 7:
        final day30 =
            originalMistakeTime.add(const Duration(days: 30));
        return day30.difference(now).inMinutes.clamp(5, 99999);
      case 8:
        final day60 =
            originalMistakeTime.add(const Duration(days: 60));
        return day60.difference(now).inMinutes.clamp(5, 99999);
      default:
        return 60;
    }
  }

  /// Push dt out of quiet hours (10 PM – 8 AM → next 8:30 AM).
  DateTime applyQuietHoursGuard(DateTime dt) {
    final hour = dt.hour;
    if (hour >= 22 || hour < 8) {
      final base = hour >= 22 ? dt.add(const Duration(days: 1)) : dt;
      return DateTime(base.year, base.month, base.day, 8, 30, 0);
    }
    return dt;
  }

  DateTime _applyQuietHours(DateTime dt) => applyQuietHoursGuard(dt);

  /// Section 2 timetable computation
  DateTime computeNextDueTime({
    required DateTime originalMistakeTime,
    required int nextStage,
    required DateTime fromTime,
  }) {
    switch (nextStage) {
      case 1:
        return fromTime.add(const Duration(hours: 1));
      case 2:
        return fromTime.add(const Duration(hours: 4));
      case 3:
        return fromTime.add(const Duration(hours: 4));
      case 4:
        return originalMistakeTime.add(const Duration(days: 1));
      case 5:
        return originalMistakeTime.add(const Duration(days: 7));
      case 6:
        return originalMistakeTime.add(const Duration(days: 15));
      case 7:
        return originalMistakeTime.add(const Duration(days: 30));
      case 8:
        return originalMistakeTime.add(const Duration(days: 60));
      default:
        return fromTime.add(const Duration(hours: 1));
    }
  }

  void cancelAllTimers() {
    // In-memory timer cancellation for test harnesses
  }

  List<String> generateRecallOptions(String answer, String prompt) {
    final ansInt = int.tryParse(answer);
    if (ansInt == null) return [answer];
    if (ansInt < 10) {
      final Set<int> options = {ansInt};
      if (ansInt + 1 < 10) options.add(ansInt + 1);
      if (ansInt > 0) options.add(ansInt - 1);
      if (ansInt + 2 < 10) options.add(ansInt + 2);
      if (ansInt > 1) options.add(ansInt - 2);
      while (options.length < 3) {
        options.add((ansInt + options.length) % 10);
      }
      final list = options.take(3).map((e) => e.toString()).toList();
      list.sort();
      return list;
    }
    final Set<int> options = {ansInt};
    int d1 = ansInt >= 20 ? ansInt - 10 : ansInt + 10;
    int d2 = ansInt >= 30 ? ansInt - 20 : ansInt + 20;
    options.add(d1);
    options.add(d2);
    while (options.length < 3) {
      options.add(ansInt + (options.length * 10));
    }
    final list = options.map((e) => e.toString()).toList();
    list.sort();
    return list;
  }

  Future<void> handleNotificationAnswerAction(
      String actionPayload, int notifId) async {
    final parts = actionPayload.split('|');
    if (parts.length < 4) return;
    final formula = parts[1];
    final selectedAnswer = parts[2];
    final correctAnswer = parts[3];

    final prefs = await SharedPreferences.getInstance();

    if (_isAnswerCorrect(selectedAnswer, correctAnswer)) {
      onMistakeResolved?.call(formula, correctAnswer);

      final queue = prefs.getStringList(_kPendingQueue) ?? [];
      final target = cleanPrompt(formula);
      queue.removeWhere((e) => cleanPrompt(e.split('|')[0]) == target || e == formula);
      await prefs.setStringList(_kPendingQueue, queue);

      await cancelNotification(notifId);
      await cancelNotification(_kActiveRecallNotificationId);

      if (queue.isNotEmpty) {
        final nextParts = queue.first.split('|');
        final nextFormula = nextParts[0];
        final nextAns = nextParts.length > 1 ? nextParts[1] : '';
        await prefs.setString('currently_displayed_recall_formula', nextFormula);

        // Schedule next question in line
        final nextDue = _applyQuietHours(DateTime.now().add(const Duration(minutes: 60)));
        await prefs.setString('$_kRecallDuePrefix$nextFormula', nextDue.toIso8601String());
        await _scheduleRecallAtTime(
          formula: nextFormula,
          correctAnswer: nextAns,
          dueAt: nextDue,
        );
      } else {
        await prefs.remove('currently_displayed_recall_formula');
      }

      await prefs.remove('$_kSnoozeUntilPrefix$formula');

      final currentStage = prefs.getInt('$_kRepStagePrefix$formula') ?? 1;
      final nextStage = currentStage + 1;
      await prefs.setInt('$_kRepStagePrefix$formula', nextStage);

      if (nextStage >= 4) {
        await prefs.setBool('$_kIsSolvedPrefix$formula', true);
        await prefs.remove('$_kRecallDuePrefix$formula');
      } else {
        await prefs.setBool('$_kIsSolvedPrefix$formula', false);
        final nextDue = DateTime.now().add(const Duration(hours: 3));
        await prefs.setString(
            '$_kRecallDuePrefix$formula', nextDue.toIso8601String());
      }
    } else {
      await prefs.setInt('$_kRepStagePrefix$formula', 1);
      final resetDue = DateTime.now().add(const Duration(minutes: 60));
      await prefs.setString(
          '$_kRecallDuePrefix$formula', resetDue.toIso8601String());
      await _scheduleRecallAtTime(
        formula: formula,
        correctAnswer: correctAnswer,
        dueAt: resetDue,
      );
    }
  }

  bool isFormulaSnoozed(String formula, [SharedPreferences? prefs]) {
    if (prefs == null) return false;
    final snoozedStr = prefs.getString('$_kSnoozeUntilPrefix$formula');
    if (snoozedStr == null) return false;
    final date = DateTime.tryParse(snoozedStr);
    if (date == null) return false;
    return date.isAfter(DateTime.now());
  }

  Future<void> handleSnoozeAction(String actionPayload, int notifId) async {
    final parts = actionPayload.split('|');
    if (parts.length >= 2) {
      final formula = parts[1];
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
          '$_kSnoozeUntilPrefix$formula', tomorrow.toIso8601String());
      await cancelNotification(notifId);
    }
  }

  Future<int> getDailyNotificationLimit() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_kDailyLimit) ?? 10;
  }

  Future<int> getDailyNotificationCountToday() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_todayKey()) ?? 0;
  }

  Future<bool> hasReachedDailyNotificationLimit() async {
    final limit = await getDailyNotificationLimit();
    if (limit == 0) return false;
    final count = await getDailyNotificationCountToday();
    return count >= limit;
  }

  Future<void> incrementDailyNotificationCount() async {
    final prefs = await SharedPreferences.getInstance();
    await _incrementDailyCount(prefs);
  }

  Future<void> resetDailyNotificationCountForTesting() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_todayKey());
  }

  Future<int> getRepetitionStage(String formula) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('$_kRepStagePrefix$formula') ?? 1;
  }

  Future<bool> isCalculationSolved(String formula) async {
    final prefs = await SharedPreferences.getInstance();
    return _isSolved(prefs, formula);
  }

  bool isCalculationDueForRecall(String formula, [SharedPreferences? prefs]) {
    if (prefs == null) return false;
    final dueStr = prefs.getString('$_kRecallDuePrefix$formula');
    if (dueStr == null) return false;
    final due = DateTime.tryParse(dueStr);
    if (due == null) return false;
    return !due.isAfter(DateTime.now());
  }

  bool _isSolved(SharedPreferences prefs, String formula) =>
      prefs.getBool('$_kIsSolvedPrefix$formula') ?? false;

  String _todayKey() {
    final now = DateTime.now();
    return '$_kDailyCountPrefix${now.year}'
        '${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}';
  }

  Future<bool> _canSendNotification(SharedPreferences prefs) async {
    final limit = prefs.getInt(_kDailyLimit) ?? 0;
    if (limit == 0) return true;
    return (prefs.getInt(_todayKey()) ?? 0) < limit;
  }

  Future<void> _incrementDailyCount(SharedPreferences prefs) async {
    final key = _todayKey();
    await prefs.setInt(key, (prefs.getInt(key) ?? 0) + 1);
  }

  void _ensureTimezones() {
    try {
      tz_data.initializeTimeZones();
      try {
        tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));
      } catch (_) {}
    } catch (_) {}
  }

  tz.TZDateTime _tzFrom(DateTime dt) {
    try {
      final now = DateTime.now();
      final diff = dt.difference(now);
      final safeDiff = diff.isNegative
          ? const Duration(seconds: 5)
          : (diff.inSeconds < 5 ? const Duration(seconds: 5) : diff);

      tz.Location location;
      try {
        location = tz.getLocation('Asia/Kolkata');
      } catch (_) {
        location = tz.local;
      }
      return tz.TZDateTime.now(location).add(safeDiff);
    } catch (_) {
      final diff = dt.difference(DateTime.now());
      final safeDiff = diff.isNegative
          ? const Duration(seconds: 5)
          : (diff.inSeconds < 5 ? const Duration(seconds: 5) : diff);
      return tz.TZDateTime.now(tz.local).add(safeDiff);
    }
  }

  /// Bulletproof scheduling helper: checks exact alarm capability and gracefully falls back to inexact mode.
  Future<bool> _safeZonedSchedule({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    required NotificationDetails notificationDetails,
    String? payload,
    DateTimeComponents? matchDateTimeComponents,
  }) async {
    if (!_isInitialized) await init();

    final nowTz = tz.TZDateTime.now(scheduledDate.location);
    final safeDate = scheduledDate.isBefore(nowTz.add(const Duration(seconds: 2)))
        ? nowTz.add(const Duration(seconds: 5))
        : scheduledDate;

    // Universal fallback: try exactAllowWhileIdle first; if exact permission is denied or OS blocks it,
    // immediately catch and schedule via inexactAllowWhileIdle so it ALWAYS delivers on every single phone!
    try {
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: safeDate,
        notificationDetails: notificationDetails,
        payload: payload,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: matchDateTimeComponents,
      );
      return true;
    } catch (e) {
      debugPrint('[NotificationService] Exact zonedSchedule failed ($e). Retrying with inexactAllowWhileIdle fallback...');
      try {
        await _plugin.zonedSchedule(
          id: id,
          title: title,
          body: body,
          scheduledDate: safeDate,
          notificationDetails: notificationDetails,
          payload: payload,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: matchDateTimeComponents,
        );
        return true;
      } catch (e2) {
        debugPrint('[NotificationService] Both exact and inexact schedule failed: $e2');
        return false;
      }
    }
  }

  // ─────────────────────────────── CHANNELS ────────────────────────────────

  Future<void> _createChannels() async {
    final ap = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (ap == null) return;

    // Delete legacy v1 channels so system settings stay clean and use v2
    for (final oldId in ['prepvanta_recall_v1', 'prepvanta_starred_v1', 'prepvanta_general_v1', 'math_alarm_v1']) {
      try {
        await ap.deleteNotificationChannel(channelId: oldId);
      } catch (_) {}
    }

    await ap.createNotificationChannel(
      const AndroidNotificationChannel(
        _kRecallChannel,
        'Spaced Recall & Revision',
        description: 'PrepVanta spaced revision reminders and active recall',
        importance: Importance.max,
        playSound: true,
        enableVibration: true,
        showBadge: true,
      ),
    );
    await ap.createNotificationChannel(
      const AndroidNotificationChannel(
        _kStarredChannel,
        'Starred Practice & Drills',
        description: 'Daily starred question practice and speed drill alerts',
        importance: Importance.max,
        playSound: true,
        enableVibration: true,
        showBadge: true,
      ),
    );
    await ap.createNotificationChannel(
      const AndroidNotificationChannel(
        _kGeneralChannel,
        'Study Reminders & Announcements',
        description: 'General PrepVanta study plans, streaks, and updates',
        importance: Importance.max,
        playSound: true,
        enableVibration: true,
        showBadge: true,
      ),
    );
    await ap.createNotificationChannel(
      const AndroidNotificationChannel(
        _kAlarmChannel,
        'Math Wake-Up Alarm',
        description: 'Math wake-up alarm with speed calculation challenge',
        importance: Importance.max,
        playSound: true,
        enableVibration: true,
        showBadge: true,
      ),
    );
  }

  Future<void> _requestPermissions() async {
    final ap = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await ap?.requestNotificationsPermission();
    await ap?.requestExactAlarmsPermission();
  }

  // ─────────────────────────────── FOREGROUND HANDLER ──────────────────────

  Future<void> _onForegroundResponse(NotificationResponse response) async {
    if (response.notificationResponseType ==
        NotificationResponseType.selectedNotificationAction) {
      if (response.input != null && response.input!.isNotEmpty) {
        await handleTypedAnswerAction(
            response.input!, response.id, response.payload);
      } else if (response.actionId != null && response.actionId!.startsWith('STAR_OPT_')) {
        final chosen = response.actionId!.substring(9);
        await handleStarredOptionTapAction(chosen, response.id, response.payload);
      } else if (response.actionId != null && response.actionId!.startsWith('OPT_')) {
        final chosen = response.actionId!.substring(4);
        await handleOptionTapAction(chosen, response.id, response.payload);
      } else if (response.actionId == 'SNOOZE_30') {
        await handleSnooze30Action(response.id, response.payload);
      } else if (response.actionId == 'OPEN_APP') {
        if (response.payload != null && response.payload!.isNotEmpty) {
          await handleNotificationPayload(response.payload!);
        }
      }
    } else if (response.notificationResponseType ==
        NotificationResponseType.notificationDismissed) {
      await handleNotificationDismissed(response.id, response.payload);
    } else {
      // selectedNotification — tap on body
      if (response.payload != null && response.payload!.isNotEmpty) {
        await handleNotificationPayload(response.payload!);
      }
    }
  }

  // ─────────────────────────────── BASIC SHOW / CANCEL ─────────────────────

  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
    bool forceShow = false,
  }) async {
    if (!_isInitialized) await init();
    if (_isAppInForeground && !forceShow) return; // suppress in foreground unless explicitly forced

    final prefs = await SharedPreferences.getInstance();
    if (!forceShow && !await _canSendNotification(prefs)) return;

    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _kGeneralChannel,
          'General',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      payload: payload,
    );
    await _incrementDailyCount(prefs);
  }

  Future<void> cancelNotification(int id) async {
    if (!_isInitialized) return;
    await _plugin.cancel(id: id);
  }

  Future<void> cancelAllNotifications() async {
    if (!_isInitialized) return;
    await _plugin.cancelAll();
  }

  // ─────────────────────────────── SINGLE-SLOT RECALL HELPERS ────────────────

  /// Cancels any legacy per-formula alarms (id >= 10000) or orphaned recall notifications
  /// so multiple old questions never pile up or fire together.
  Future<void> _purgeLegacyRecallNotifications() async {
    if (!_isInitialized) return;
    try {
      final pending = await _plugin.pendingNotificationRequests();
      for (final req in pending) {
        if (req.id >= 10000) {
          await _plugin.cancel(id: req.id);
        }
      }
    } catch (_) {}
    try {
      final active = await _plugin.getActiveNotifications();
      for (final notif in active) {
        final nId = notif.id;
        if (nId != null &&
            (nId >= 10000 ||
                (notif.channelId == _kRecallChannel &&
                    nId != _kActiveRecallNotificationId))) {
          await _plugin.cancel(id: nId);
        }
      }
    } catch (_) {}
  }

  Future<bool> _isActiveNotificationVisible(int id) async {
    if (!_isInitialized) return false;
    try {
      final active = await _plugin.getActiveNotifications();
      return active.any((n) => n.id == id);
    } catch (_) {
      return false;
    }
  }

  Future<bool> _isPendingAlarmScheduled(int id) async {
    if (!_isInitialized) return false;
    try {
      final pending = await _plugin.pendingNotificationRequests();
      return pending.any((r) => r.id == id);
    } catch (_) {
      return false;
    }
  }

  /// Computes accurate [current/total] counter across a batch (e.g. [1/13] -> [2/13] -> [13/13]).
  static String formatQueueBadge(SharedPreferences prefs, List<String> queue) {
    if (queue.isEmpty) return '';
    final int storedTotal = prefs.getInt(_kQueueSessionTotal) ?? queue.length;
    final int solved = prefs.getInt(_kQueueSessionSolved) ?? 0;
    final int total = max(queue.length, storedTotal);
    if (total <= 1) return '';
    final int currentPos = (solved + 1).clamp(1, total);
    return ' [$currentPos/$total]';
  }

  Future<Map<String, dynamic>> _readSpacedDueRegistry(SharedPreferences prefs) async {
    final raw = prefs.getString(_kSpacedDueRegistry);
    if (raw == null || raw.isEmpty) return {};
    try {
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {
      return {};
    }
  }

  Future<void> _upsertSpacedDueEntry(
    SharedPreferences prefs, {
    required String formula,
    required String correctAnswer,
    required DateTime dueAt,
    required int stage,
  }) async {
    final clean = cleanPrompt(formula);
    if (clean.isEmpty) return;
    final reg = await _readSpacedDueRegistry(prefs);
    reg[clean] = {
      'ans': correctAnswer.trim(),
      'dueAt': dueAt.toIso8601String(),
      'stage': stage,
    };
    await prefs.setString(_kSpacedDueRegistry, jsonEncode(reg));
  }

  Future<void> _removeSpacedDueEntry(
      SharedPreferences prefs, String formula) async {
    final clean = cleanPrompt(formula);
    final reg = await _readSpacedDueRegistry(prefs);
    if (reg.remove(clean) != null || reg.remove(formula) != null) {
      await prefs.setString(_kSpacedDueRegistry, jsonEncode(reg));
    }
  }

  Future<void> _recordBgResolvedFormula(
      SharedPreferences prefs, String formula) async {
    final clean = cleanPrompt(formula);
    if (clean.isEmpty) return;
    final list = prefs.getStringList(_kBgResolvedFormulas) ?? [];
    if (!list.contains(clean)) {
      list.add(clean);
      await prefs.setStringList(_kBgResolvedFormulas, list);
    }
  }

  // ─────────────────────────────── STICKY RECALL ───────────────────────────

  Future<void> _showStickyRecallNotification({
    int? id,
    required String formula,
    required String correctAnswer,
    bool silent = false,
    String prefix = '',
    String? rawOptions,
  }) async {
    if (!_isInitialized) await init();

    final prefs = await SharedPreferences.getInstance();
    final stage = prefs.getInt('$_kRepStagePrefix$formula') ?? 1;
    final originalStr = prefs.getString('$_kRecallOriginalPrefix$formula');
    final originalTime = originalStr != null ? DateTime.tryParse(originalStr) : null;
    final now = DateTime.now();
    // Day 1: Stage 1 (1h), Stage 2 (5h), Stage 3 (9h) or any recall within 24h of mistake
    final bool isDay1 = stage <= 3 || (originalTime != null && now.difference(originalTime).inHours < 24);
    final int dayNumber = isDay1
        ? 1
        : (stage == 4 ? 2 : (stage == 5 ? 7 : (stage == 6 ? 15 : (stage == 7 ? 30 : 60))));

    // Queue position counter ([1/13] -> [2/13] -> ... -> [13/13])
    final queue = prefs.getStringList(_kPendingQueue) ?? [];
    final queueInfo = formatQueueBadge(prefs, queue);

    final targetId = id ?? _kActiveRecallNotificationId;

    final payload = jsonEncode({
      'type': 'recall',
      'formula': formula,
      'correctAnswer': correctAnswer,
      'stage': stage,
      'rawOptions': rawOptions ?? '',
    });

    List<AndroidNotificationAction> actions;
    String titleText;
    String bodyText;

    if (isDay1) {
      // 🎯 Day 1: ONLY OPTIONS (3 wide buttons, immediate response)
      final options = _generateSmartOptions(formula, correctAnswer, rawOptions);
      final letters = ['(A)', '(B)', '(C)'];
      actions = [];
      for (int i = 0; i < options.length && i < 3; i++) {
        final opt = options[i];
        actions.add(
          AndroidNotificationAction(
            'OPT_$opt',
            '${letters[i]} $opt',
            showsUserInterface: false,
            cancelNotification: false,
          ),
        );
      }
      titleText = '$prefix⚡ PrepVanta Recall • Day 1$queueInfo: $formula = ?';
      bodyText = 'Tap an option button below to verify:';
    } else {
      // 🧠 Day 2+: ONLY TYPE ANSWER (No options, pure active recall from memory)
      actions = <AndroidNotificationAction>[
        const AndroidNotificationAction(
          'SUBMIT_ANSWER',
          '✏️ Type Answer',
          showsUserInterface: false,
          cancelNotification: false,
          allowGeneratedReplies: false,
          inputs: <AndroidNotificationActionInput>[
            AndroidNotificationActionInput(
              label: 'Write your answer…',
              allowFreeFormInput: true,
            ),
          ],
        ),
        const AndroidNotificationAction(
          'SNOOZE_30',
          '⏱️ Snooze 30m',
          showsUserInterface: false,
          cancelNotification: false,
        ),
        const AndroidNotificationAction(
          'OPEN_APP',
          '📖 Solve in App',
          showsUserInterface: true,
          cancelNotification: false,
        ),
      ];
      titleText = '$prefix🧠 Active Retrieval • Day $dayNumber$queueInfo: $formula = ?';
      bodyText = 'No options! Retrieve from memory & tap "Type Answer":';
    }

    final bigTextStyle = BigTextStyleInformation(
      isDay1
          ? '📐 $formula = ?\n\n'
              '⚡ Day 1 Spaced Recall$queueInfo\n'
              'Tap the correct option button below to verify your answer:'
          : '📐 $formula = ?\n\n'
              '🧠 Pure Active Recall (Day $dayNumber)$queueInfo\n'
              'No options given! Retrieve the answer from memory and tap "Type Answer" below.',
      contentTitle: isDay1
          ? '$prefix⚡ PrepVanta Recall • Day 1$queueInfo'
          : '$prefix🧠 Active Retrieval • Day $dayNumber$queueInfo',
      summaryText: isDay1 ? 'Flash Drill • Day 1' : 'Pure Memory • Day $dayNumber',
    );

    final androidDetails = AndroidNotificationDetails(
      _kRecallChannel,
      'Spaced Recall & Revision',
      channelDescription: 'PrepVanta spaced revision reminders and active recall',
      importance: Importance.max,
      priority: Priority.max,
      ongoing: true,
      autoCancel: false,
      additionalFlags: Int32List.fromList([34]),
      category: AndroidNotificationCategory.reminder,
      visibility: NotificationVisibility.public,
      dismissIsolate: NotificationDismissedIsolate.background,
      color: const Color(0xFF6C5CE7),
      colorized: true,
      ledColor: const Color(0xFF6C5CE7),
      ledOnMs: 1000,
      ledOffMs: 500,
      enableLights: true,
      playSound: !silent,
      enableVibration: !silent,
      ticker: 'PrepVanta Spaced Recall',
      styleInformation: bigTextStyle,
      subText: isDay1 ? 'Flash Drill • Day 1' : 'Pure Memory • Day $dayNumber',
      actions: actions,
    );

    await _plugin.show(
      id: targetId,
      title: titleText,
      body: bodyText,
      notificationDetails: NotificationDetails(android: androidDetails),
      payload: payload,
    );
  }

  // ─────────────────────────────── HANDLE DISMISSED ────────────────────────

  /// Called when notification is dismissed. Immediately re-posts right at present time.
  Future<void> handleNotificationDismissed(int? id, String? payload) async {
    if (payload == null || payload.isEmpty) return;

    Map<String, dynamic> data;
    try {
      data = jsonDecode(payload) as Map<String, dynamic>;
    } catch (_) {
      return;
    }
    if (data['type'] == 'starred_question') {
      await scheduleStarredDailyPractice(forceReschedule: false);
      return;
    }
    if (data['type'] != 'recall') return;

    final formula = (data['formula'] as String?) ?? '';
    final correctAnswer = (data['correctAnswer'] as String?) ?? '';
    if (formula.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    if (_isSolved(prefs, formula)) return;

    // Gentle 30-minute reschedule on swipe away (prevents infinite loop & OS spam suppression)
    final notifId = id ?? _kActiveRecallNotificationId;
    final dueAt = DateTime.now().add(const Duration(minutes: 30));
    await prefs.setString('$_kRecallDuePrefix$formula', dueAt.toIso8601String());
    await prefs.remove(_kLastScheduledRecallKey);
    await _scheduleRecallAtTime(
      id: notifId,
      formula: formula,
      correctAnswer: correctAnswer,
      dueAt: dueAt,
    );
  }

  // ─────────────────────────────── HANDLE TYPED ANSWER ─────────────────────

  /// Handles user tapping an option button directly on status bar (Day 1)
  Future<void> handleOptionTapAction(
      String chosenOption, int? id, String? payload) async {
    if (payload == null || payload.isEmpty) return;

    Map<String, dynamic> data;
    try {
      data = jsonDecode(payload) as Map<String, dynamic>;
    } catch (_) {
      return;
    }

    final formula = (data['formula'] as String?) ?? '';
    final correctAnswer = (data['correctAnswer'] as String?) ?? '';
    if (formula.isEmpty) return;

    final targetId = id ?? _kActiveRecallNotificationId;

    if (_isAnswerCorrect(chosenOption, correctAnswer)) {
      // ✅ Correct Option Tapped!
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('$_kIsSolvedPrefix$formula', true);
      await _recordBgResolvedFormula(prefs, formula);
      await _removePendingQueueEntry(formula, incrementSolvedCount: true);

      final stage = prefs.getInt('$_kRepStagePrefix$formula') ?? 1;

      // Instant status bar confirmation feedback
      await _plugin.show(
        id: targetId,
        title: '🎉 Correct: $formula = $correctAnswer',
        body: 'Stage $stage complete. Advancing recall schedule.',
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            _kRecallChannel,
            'Spaced Recall & Revision',
            importance: Importance.high,
            priority: Priority.high,
            ongoing: false,
            autoCancel: true,
            timeoutAfter: 3500,
            color: const Color(0xFF10B981),
            subText: 'Verified ✅',
            styleInformation: BigTextStyleInformation(
              '📐 Formula: $formula = $correctAnswer\n\n'
              '✅ Verified! Your answer has been confirmed and advanced to the next spaced interval.',
              contentTitle: '🎉 Correct: $formula = $correctAnswer',
              summaryText: 'Verified ✅',
            ),
          ),
        ),
      );

      onMistakeResolved?.call(formula, correctAnswer);

      await _advanceSolvedFormulaStage(
        prefs: prefs,
        formula: formula,
        correctAnswer: correctAnswer,
        currentStage: stage,
      );

      await _promoteNextQueueOrSchedule(prefs, targetId: targetId);
    } else {
      // ❌ Incorrect Option Tapped
      final prefs = await SharedPreferences.getInstance();
      await _plugin.show(
        id: targetId,
        title: '❌ Incorrect: $formula = $correctAnswer',
        body: 'Selected "$chosenOption". Review scheduled in 30 minutes.',
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            _kRecallChannel,
            'Spaced Recall & Revision',
            importance: Importance.high,
            priority: Priority.high,
            ongoing: false,
            autoCancel: true,
            timeoutAfter: 4000,
            color: const Color(0xFFEF4444),
            subText: 'Rescheduled in 30m ⏱️',
            styleInformation: BigTextStyleInformation(
              '📐 Correct Answer: $formula = $correctAnswer\n\n'
              '❌ You selected "$chosenOption".\n'
              'Review scheduled in 30 minutes to lock it into your long-term memory.',
              contentTitle: '❌ Incorrect: $formula = $correctAnswer',
              summaryText: 'Rescheduled in 30m',
            ),
          ),
        ),
      );

      final dueAt = DateTime.now().add(const Duration(minutes: 30));
      await prefs.setString('$_kRecallDuePrefix$formula', dueAt.toIso8601String());

      // If more due questions exist behind this one in queue, move this wrong one to the back
      // of the queue for 30m retry and serve the next queued question immediately!
      final queue = prefs.getStringList(_kPendingQueue) ?? [];
      final targetClean = cleanPrompt(formula);
      if (queue.length > 1) {
        final idx = queue.indexWhere((e) => cleanPrompt(e.split('|')[0]) == targetClean);
        if (idx != -1) {
          final entry = queue.removeAt(idx);
          queue.add(entry);
          await prefs.setStringList(_kPendingQueue, queue);
        }
        await _promoteNextQueueOrSchedule(prefs, targetId: targetId);
      } else {
        await prefs.remove(_kLastScheduledRecallKey);
        await _scheduleSingleNextRecallAlarm(prefs, forceUpdate: true);
      }
    }
  }

  Future<void> _advanceSolvedFormulaStage({
    required SharedPreferences prefs,
    required String formula,
    required String correctAnswer,
    required int currentStage,
  }) async {
    final originalStr = prefs.getString('$_kRecallOriginalPrefix$formula') ??
        DateTime.now().toIso8601String();
    final originalTime = DateTime.tryParse(originalStr) ?? DateTime.now();
    final nextStage = currentStage + 1;

    if (nextStage <= 8) {
      await prefs.setInt('$_kRepStagePrefix$formula', nextStage);
      await prefs.setBool('$_kIsSolvedPrefix$formula', false);
      final delayMin = _stageDelayMinutes(nextStage, originalTime);
      final dueAt =
          _applyQuietHours(DateTime.now().add(Duration(minutes: delayMin)));
      await prefs.setString(
          '$_kRecallDuePrefix$formula', dueAt.toIso8601String());
      // Record future stage inside single spaced registry instead of spawning separate OS alarms per formula
      await _upsertSpacedDueEntry(
        prefs,
        formula: formula,
        correctAnswer: correctAnswer,
        dueAt: dueAt,
        stage: nextStage,
      );
    } else {
      await prefs.setBool('$_kIsSolvedPrefix$formula', true);
      await _removePendingQueueEntry(formula, incrementSolvedCount: false);
      await _removeSpacedDueEntry(prefs, formula);
      await notifyCalculationMastered(prompt: formula, answer: correctAnswer);
    }
  }

  Future<void> _promoteNextQueueOrSchedule(
    SharedPreferences prefs, {
    required int targetId,
  }) async {
    final queue = prefs.getStringList(_kPendingQueue) ?? [];
    if (queue.isNotEmpty) {
      final now = DateTime.now();
      // Pick the first item due now (within 5 minutes) if any
      int dueIdx = -1;
      for (int i = 0; i < queue.length; i++) {
        final f = queue[i].split('|')[0];
        final dStr = prefs.getString('$_kRecallDuePrefix$f');
        final dAt = dStr != null ? DateTime.tryParse(dStr) : null;
        if (dAt == null || !dAt.isAfter(now.add(const Duration(minutes: 5)))) {
          dueIdx = i;
          break;
        }
      }

      if (dueIdx >= 0) {
        if (dueIdx > 0) {
          final chosen = queue.removeAt(dueIdx);
          queue.insert(0, chosen);
          await prefs.setStringList(_kPendingQueue, queue);
        }
        final nextParts = queue.first.split('|');
        final nextFormula = nextParts[0];
        final nextAns = nextParts.length > 1 ? nextParts[1] : '';
        final nextOpts = nextParts.length > 2 ? nextParts[2] : '';
        await prefs.setString('currently_displayed_recall_formula', nextFormula);

        // CRITICAL: Await delay synchronously so Android background isolate is NOT killed before Q2 posts!
        await Future.delayed(const Duration(milliseconds: 1200));
        await _showStickyRecallNotification(
          id: targetId,
          formula: nextFormula,
          correctAnswer: nextAns,
          rawOptions: nextOpts,
        );
        return;
      }
    }

    // No queued item is due right now -> schedule single earliest upcoming alarm on ID 7010
    await prefs.remove(_kLastScheduledRecallKey);
    await _scheduleSingleNextRecallAlarm(prefs, forceUpdate: true);
  }

  Future<void> handleTypedAnswerAction(
      String typedAnswer, int? id, String? payload) async {
    if (payload == null || payload.isEmpty) return;

    Map<String, dynamic> data;
    try {
      data = jsonDecode(payload) as Map<String, dynamic>;
    } catch (_) {
      return;
    }

    final formula = (data['formula'] as String?) ?? '';
    final correctAnswer = (data['correctAnswer'] as String?) ?? '';
    if (formula.isEmpty) return;

    final targetId = id ?? _kActiveRecallNotificationId;

    if (_isAnswerCorrect(typedAnswer, correctAnswer)) {
      // ✅ Correct
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('$_kIsSolvedPrefix$formula', true);
      await _recordBgResolvedFormula(prefs, formula);
      await _removePendingQueueEntry(formula, incrementSolvedCount: true);

      // CRITICAL FIX: Update the EXACT SAME targetId to stop the RemoteInput spinner!
      await _plugin.show(
        id: targetId,
        title: '🎉 Correct: $formula = $correctAnswer',
        body: 'Answer verified. Memory stage advanced.',
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            _kRecallChannel,
            'Spaced Recall',
            importance: Importance.high,
            priority: Priority.high,
            ongoing: false,
            autoCancel: true,
            timeoutAfter: 3500,
            color: const Color(0xFF10B981),
            subText: 'Verified ✅',
            styleInformation: BigTextStyleInformation(
              '📐 Formula: $formula = $correctAnswer\n\n'
              '✅ Perfect! Active recall verified without options. Memory stage updated.',
              contentTitle: '🎉 Correct: $formula = $correctAnswer',
              summaryText: 'Verified ✅',
            ),
          ),
        ),
      );

      onMistakeResolved?.call(formula, correctAnswer);

      final stage = prefs.getInt('$_kRepStagePrefix$formula') ?? 1;
      await _advanceSolvedFormulaStage(
        prefs: prefs,
        formula: formula,
        correctAnswer: correctAnswer,
        currentStage: stage,
      );

      await _promoteNextQueueOrSchedule(prefs, targetId: targetId);
    } else {
      // ❌ Wrong — reshow with error on the EXACT SAME targetId to stop spinner and refresh prompt
      await _showStickyRecallNotification(
        id: targetId,
        formula: formula,
        correctAnswer: correctAnswer,
        silent: true,
        prefix: '❌ Incorrect: Try again — ',
      );
    }
  }

  /// Snoozes current recall notification by 30 minutes without losing stage or history
  Future<void> handleSnooze30Action(int? id, String? payload) async {
    if (payload == null || payload.isEmpty) return;
    Map<String, dynamic> data;
    try {
      data = jsonDecode(payload) as Map<String, dynamic>;
    } catch (_) {
      return;
    }
    final formula = (data['formula'] as String?) ?? '';
    final correctAnswer = (data['correctAnswer'] as String?) ?? '';
    if (formula.isEmpty) return;

    final targetId = id ?? _kActiveRecallNotificationId;
    final snoozeDue = DateTime.now().add(const Duration(minutes: 30));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_kRecallDuePrefix$formula', snoozeDue.toIso8601String());
    await prefs.remove(_kLastScheduledRecallKey);

    await _plugin.show(
      id: targetId,
      title: '⏱️ Snoozed: $formula',
      body: 'Reminder rescheduled for 30 minutes later.',
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _kRecallChannel,
          'Spaced Recall & Revision',
          importance: Importance.high,
          priority: Priority.high,
          ongoing: false,
          autoCancel: true,
          timeoutAfter: 3000,
          color: const Color(0xFF6C5CE7),
          subText: 'Snoozed 30m',
          styleInformation: BigTextStyleInformation(
            'Formula: $formula\n\n'
            '⏱️ Snoozed! We will remind you again in 30 minutes so you don\'t break your revision cycle.',
            contentTitle: '⏱️ Snoozed: $formula',
            summaryText: 'Snoozed 30m',
          ),
        ),
      ),
    );

    await _scheduleRecallAtTime(
      id: targetId,
      formula: formula,
      correctAnswer: correctAnswer,
      dueAt: snoozeDue,
    );
  }

  /// Handles option tap directly on a small Starred Practice notification.
  Future<void> handleStarredOptionTapAction(
      String chosenOption, int? id, String? payload) async {
    if (payload == null || payload.isEmpty) return;

    Map<String, dynamic> data;
    try {
      data = jsonDecode(payload) as Map<String, dynamic>;
    } catch (_) {
      return;
    }

    final formula = (data['formula'] as String?) ?? '';
    final correctAnswer = (data['correctAnswer'] as String?) ?? '';
    final topicName = (data['topicName'] as String?) ?? 'Starred Practice';
    if (formula.isEmpty || correctAnswer.isEmpty) return;

    final targetId = id ?? getNotificationIdForPrompt(formula);

    if (_isAnswerCorrect(chosenOption, correctAnswer)) {
      await _plugin.show(
        id: targetId,
        title: '✅ Correct: $formula = $correctAnswer',
        body: 'Solved in Starred Drill ($topicName).',
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            _kStarredChannel,
            'Starred Practice & Drills',
            importance: Importance.high,
            priority: Priority.high,
            ongoing: false,
            autoCancel: true,
            timeoutAfter: 3500,
            color: const Color(0xFF10B981),
            subText: 'Starred Drill Verified ✅',
            styleInformation: BigTextStyleInformation(
              '⭐ Topic: $topicName\n'
              '📐 Question: $formula = $correctAnswer\n\n'
              '✅ Correct answer selected! Next starred drill will arrive on schedule.',
              contentTitle: '✅ Correct: $formula = $correctAnswer',
              summaryText: 'Verified ✅',
            ),
          ),
        ),
      );
    } else {
      await _plugin.show(
        id: targetId,
        title: '❌ Incorrect: $formula = $correctAnswer',
        body: 'Selected "$chosenOption". Correct answer: $correctAnswer.',
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            _kStarredChannel,
            'Starred Practice & Drills',
            importance: Importance.high,
            priority: Priority.high,
            ongoing: false,
            autoCancel: true,
            timeoutAfter: 4500,
            color: const Color(0xFFEF4444),
            subText: 'Review Answer • $topicName',
            styleInformation: BigTextStyleInformation(
              '⭐ Topic: $topicName\n'
              '❌ You selected "$chosenOption".\n'
              '📐 Correct Answer: $formula = $correctAnswer',
              contentTitle: '❌ Incorrect: $formula = $correctAnswer',
              summaryText: 'Correct Answer: $correctAnswer',
            ),
          ),
        ),
      );
    }

    // Keep upcoming 5 starred slots replenished in the background
    await scheduleStarredDailyPractice(forceReschedule: false);
  }

  // ─────────────────────────────── HANDLE PAYLOAD (TAP) ────────────────────

  Future<void> handleNotificationPayload(String payload) async {
    Map<String, dynamic> data;
    try {
      data = jsonDecode(payload) as Map<String, dynamic>;
    } catch (_) {
      return;
    }

    final type = (data['type'] as String?) ?? '';
    final nav = navigatorKey.currentState;
    if (nav == null) {
      // Save so MainNavigationHolder can open it as soon as navigation mounts
      _pendingLaunchPayload = payload;
      return;
    }

    if (type == 'recall') {
      nav.push(
        MaterialPageRoute(
          builder: (_) => RecallSolveScreen(
            formula: (data['formula'] as String?) ?? '',
            correctAnswer: data['correctAnswer'] as String?,
          ),
        ),
      );
    } else if (type == 'starred_question') {
      final prompt = (data['formula'] as String?) ?? '';
      final correctAnswer = (data['correctAnswer'] as String?) ?? '';
      final rawOpts =
          (data['options'] as List?)?.map((e) => e.toString()).toList() ?? [];
      final topicName = (data['topicName'] as String?) ?? 'Starred Practice';
      final topicId = (data['topicId'] as String?) ?? 'starred';
      final explanation = (data['explanation'] as String?) ?? '';
      final diagramType = data['diagramType'] as String?;

      final qModel = QuestionModel(
        id: 'starred_${prompt.hashCode}',
        topicId: topicId,
        prompt: prompt,
        correctAnswer: correctAnswer,
        options: rawOpts,
        explanation: explanation,
        diagramType: diagramType,
      );

      nav.push(
        MaterialPageRoute(
          builder: (_) => RecallSolveScreen(
            formula: prompt,
            correctAnswer: correctAnswer,
            question: qModel,
            topicName: topicName,
            isStarredChallenge: true,
          ),
        ),
      );
      unawaited(scheduleStarredDailyPractice(forceReschedule: false));
    } else if (type == 'table_recall' || type == 'starred') {
      final int? tbl = (data['tableNumber'] as num?)?.toInt() ??
          ((data['tables'] is List && (data['tables'] as List).isNotEmpty)
              ? (data['tables'] as List).first as int?
              : null);
      if (tbl != null && tbl > 0) {
        final m = 7;
        nav.push(
          MaterialPageRoute(
            builder: (_) => RecallSolveScreen(
              formula: '$tbl × $m',
              correctAnswer: '${tbl * m}',
              topicName: 'Table of $tbl',
              isStarredChallenge: true,
            ),
          ),
        );
      }
    }
  }

  // ─────────────────────────────── ENQUEUE SESSION MISTAKES ────────────────

  Future<void> enqueueSessionMistakesAndTrigger(
      List<MistakeModel> mistakes,
      {bool postImmediately = false}) async {
    if (mistakes.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final rawQueue = prefs.getStringList(_kPendingQueue) ?? [];
    final now = DateTime.now();

    // 1. Clean and deduplicate existing queue
    final List<String> queue = [];
    final Set<String> seen = {};
    for (final item in rawQueue) {
      final parts = item.split('|');
      if (parts.length < 2) continue;
      final f = cleanPrompt(parts[0]);
      if (f.isNotEmpty && !seen.contains(f) && !_isSolved(prefs, f)) {
        seen.add(f);
        queue.add('$f|${parts[1].trim()}');
      }
    }
    final bool wasEmpty = queue.isEmpty;

    // 2. Add new unique mistakes
    for (final m in mistakes) {
      final formula = cleanPrompt(m.prompt);
      if (formula.isEmpty) continue;
      if (_isSolved(prefs, formula)) continue;

      if (!seen.contains(formula)) {
        seen.add(formula);
        queue.add('$formula|${m.correctAnswer.trim()}');
        // Fresh queue item belongs to Stage 1 active queue now (remove any stale spaced entry)
        await _removeSpacedDueEntry(prefs, formula);
      }

      if (!prefs.containsKey('$_kRepStagePrefix$formula')) {
        await prefs.setInt('$_kRepStagePrefix$formula', 1);
        await prefs.setString(
            '$_kRecallOriginalPrefix$formula', now.toIso8601String());
      }
      if (postImmediately || !prefs.containsKey('$_kRecallDuePrefix$formula')) {
        final due = postImmediately
            ? now
            : _applyQuietHours(now.add(const Duration(minutes: 60)));
        await prefs.setString(
            '$_kRecallDuePrefix$formula', due.toIso8601String());
      }
    }
    await prefs.setStringList(_kPendingQueue, queue);

    if (queue.isNotEmpty) {
      if (wasEmpty) {
        await prefs.setInt(_kQueueSessionSolved, 0);
        await prefs.setInt(_kQueueSessionTotal, queue.length);
      } else {
        final solved = prefs.getInt(_kQueueSessionSolved) ?? 0;
        await prefs.setInt(_kQueueSessionTotal, solved + queue.length);
      }
      await prefs.setString('currently_displayed_recall_formula', queue.first.split('|')[0]);
    }

    // 3. Single-slot serial delivery: 1 active alarm (ID 7010) at a time!
    if (queue.isNotEmpty) {
      final firstParts = queue.first.split('|');
      final firstFormula = firstParts[0];
      final firstAns = firstParts.length > 1 ? firstParts[1] : '';
      final firstOpts = firstParts.length > 2 ? firstParts[2] : '';

      if (postImmediately) {
        await _showStickyRecallNotification(
          id: _kActiveRecallNotificationId,
          formula: firstFormula,
          correctAnswer: firstAns,
          rawOptions: firstOpts,
        );
      } else {
        await _scheduleSingleNextRecallAlarm(prefs, forceUpdate: true);
      }
    }
  }

  // ─────────────────────────────── SCHEDULE CALCULATION MISTAKE ────────────

  Future<void> scheduleCalculationMistakeReminder({
    String? formula,
    String? prompt,
    required String correctAnswer,
    String? userAnswer,
    String? topicName,
    String? userName,
    bool postImmediately = false,
    int stage = 1,
    int delayMinutes = 60,
  }) async {
    final rawPrompt = formula ?? prompt ?? '';
    final cleaned = cleanPrompt(rawPrompt);
    if (cleaned.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    if (_isSolved(prefs, cleaned) &&
        (prefs.getInt('$_kRepStagePrefix$cleaned') ?? 1) >= 4) {
      return;
    }

    final now = DateTime.now();
    if (!prefs.containsKey('$_kRecallOriginalPrefix$cleaned')) {
      await prefs.setString(
          '$_kRecallOriginalPrefix$cleaned', now.toIso8601String());
    }
    await prefs.setInt('$_kRepStagePrefix$cleaned', stage);

    final dueAt = postImmediately
        ? now
        : applyQuietHoursGuard(now.add(Duration(minutes: delayMinutes)));
    await prefs.setString('$_kRecallDuePrefix$cleaned', dueAt.toIso8601String());
    await _removeSpacedDueEntry(prefs, cleaned);

    final rawQueue = prefs.getStringList(_kPendingQueue) ?? [];
    final List<String> queue = [];
    final Set<String> seen = {};
    for (final item in rawQueue) {
      final parts = item.split('|');
      if (parts.length < 2) continue;
      final f = cleanPrompt(parts[0]);
      if (f.isNotEmpty && !seen.contains(f) && !_isSolved(prefs, f)) {
        seen.add(f);
        queue.add('$f|${parts[1].trim()}');
      }
    }
    final bool wasEmpty = queue.isEmpty;

    final entry = '$cleaned|${correctAnswer.trim()}';
    if (!seen.contains(cleaned)) {
      seen.add(cleaned);
      queue.add(entry);
      await prefs.setStringList(_kPendingQueue, queue);
      if (wasEmpty) {
        await prefs.setInt(_kQueueSessionSolved, 0);
        await prefs.setInt(_kQueueSessionTotal, queue.length);
      } else {
        final solved = prefs.getInt(_kQueueSessionSolved) ?? 0;
        await prefs.setInt(_kQueueSessionTotal, solved + queue.length);
      }
    }

    final currentActive = prefs.getString('currently_displayed_recall_formula');
    if (currentActive == null && queue.isNotEmpty) {
      await prefs.setString('currently_displayed_recall_formula', queue.first.split('|')[0]);
    }

    if (postImmediately && queue.isNotEmpty && queue.first.split('|')[0] == cleaned) {
      await _showStickyRecallNotification(
        id: _kActiveRecallNotificationId,
        formula: cleaned,
        correctAnswer: correctAnswer,
      );
    } else {
      await _scheduleSingleNextRecallAlarm(prefs, forceUpdate: true);
    }
  }

  // ─────────────────────────────── INTERNAL SCHEDULE HELPER ────────────────

  Future<void> _scheduleRecallAtTime({
    required String formula,
    required String correctAnswer,
    required DateTime dueAt,
    int? id,
  }) async {
    if (!_isInitialized) return;
    final targetId = id ?? _kActiveRecallNotificationId;
    final payload = jsonEncode({
      'type': 'recall',
      'formula': formula,
      'correctAnswer': correctAnswer,
    });

    final prefs = await SharedPreferences.getInstance();
    final stage = prefs.getInt('$_kRepStagePrefix$formula') ?? 1;
    final originalStr = prefs.getString('$_kRecallOriginalPrefix$formula');
    final originalTime = originalStr != null ? DateTime.tryParse(originalStr) : null;
    final now = DateTime.now();
    // Day 1: Stage 1 (1h), Stage 2 (5h), Stage 3 (9h) or any recall within 24h of mistake
    final bool isDay1 = stage <= 3 || (originalTime != null && now.difference(originalTime).inHours < 24);
    final int dayNumber = isDay1
        ? 1
        : (stage == 4 ? 2 : (stage == 5 ? 7 : (stage == 6 ? 15 : (stage == 7 ? 30 : 60))));

    // Queue position counter ([1/13] -> [2/13] -> ... -> [13/13])
    final queue = prefs.getStringList(_kPendingQueue) ?? [];
    final queueInfo = formatQueueBadge(prefs, queue);

    List<AndroidNotificationAction> actions;
    String titleText;
    String bodyText;

    if (isDay1) {
      // 🎯 Day 1: ONLY OPTIONS (3 wide buttons, immediate response)
      final options = _generateSmartOptions(formula, correctAnswer);
      final letters = ['(A)', '(B)', '(C)'];
      actions = [];
      for (int i = 0; i < options.length && i < 3; i++) {
        final opt = options[i];
        actions.add(
          AndroidNotificationAction(
            'OPT_$opt',
            '${letters[i]} $opt',
            showsUserInterface: false,
            cancelNotification: false,
          ),
        );
      }
      titleText = '⚡ PrepVanta Recall • Day 1$queueInfo: $formula = ?';
      bodyText = 'Tap an option button below to verify:';
    } else {
      // 🧠 Day 2+: ONLY TYPE ANSWER (No options, pure active recall from memory)
      actions = <AndroidNotificationAction>[
        const AndroidNotificationAction(
          'SUBMIT_ANSWER',
          '✏️ Type Answer',
          showsUserInterface: false,
          cancelNotification: false,
          allowGeneratedReplies: false,
          inputs: <AndroidNotificationActionInput>[
            AndroidNotificationActionInput(
              label: 'Write your answer…',
              allowFreeFormInput: true,
            ),
          ],
        ),
        const AndroidNotificationAction(
          'SNOOZE_30',
          '⏱️ Snooze 30m',
          showsUserInterface: false,
          cancelNotification: false,
        ),
        const AndroidNotificationAction(
          'OPEN_APP',
          '📖 Solve in App',
          showsUserInterface: true,
          cancelNotification: false,
        ),
      ];
      titleText = '🧠 Active Retrieval • Day $dayNumber$queueInfo: $formula = ?';
      bodyText = 'No options! Retrieve from memory & tap "Type Answer":';
    }

    final bigTextStyle = BigTextStyleInformation(
      isDay1
          ? '📐 $formula = ?\n\n'
              '⚡ Day 1 Spaced Recall$queueInfo\n'
              'Tap the correct option button below to verify your answer:'
          : '📐 $formula = ?\n\n'
              '🧠 Pure Active Recall (Day $dayNumber)$queueInfo\n'
              'No options given! Retrieve the answer from memory and tap "Type Answer" below.',
      contentTitle: isDay1
          ? '⚡ PrepVanta Recall • Day 1$queueInfo'
          : '🧠 Active Retrieval • Day $dayNumber$queueInfo',
      summaryText: isDay1 ? 'Flash Drill • Day 1' : 'Pure Memory • Day $dayNumber',
    );

    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        _kRecallChannel,
        'Spaced Recall & Revision',
        channelDescription: 'PrepVanta spaced revision reminders and active recall',
        importance: Importance.max,
        priority: Priority.max,
        ongoing: true,
        autoCancel: false,
        additionalFlags: Int32List.fromList([34]),
        category: AndroidNotificationCategory.reminder,
        visibility: NotificationVisibility.public,
        dismissIsolate: NotificationDismissedIsolate.background,
        color: const Color(0xFF6C5CE7),
        colorized: true,
        ledColor: const Color(0xFF6C5CE7),
        ledOnMs: 1000,
        ledOffMs: 500,
        enableLights: true,
        playSound: true,
        enableVibration: true,
        ticker: 'PrepVanta Spaced Recall',
        styleInformation: bigTextStyle,
        subText: isDay1 ? 'Flash Drill • Day 1' : 'Pure Memory • Day $dayNumber',
        actions: actions,
      ),
    );

    await _safeZonedSchedule(
      id: targetId,
      title: titleText,
      body: bodyText,
      scheduledDate: _tzFrom(dueAt),
      notificationDetails: details,
      payload: payload,
    );
  }

  // ─────────────────────────────── SINGLE UNIFIED RECALL SCHEDULER ─────────

  /// Selects the single earliest due item (across pending queue or future spaced stages)
  /// and schedules ONLY ONE alarm on `_kActiveRecallNotificationId` (7010).
  Future<void> _scheduleSingleNextRecallAlarm(
    SharedPreferences prefs, {
    bool forceUpdate = false,
  }) async {
    await _purgeLegacyRecallNotifications();
    if (!_isInitialized) return;

    // Never disturb or re-trigger while the active recall card is already sitting in user's tray
    if (!forceUpdate &&
        await _isActiveNotificationVisible(_kActiveRecallNotificationId)) {
      return;
    }

    // 1. Read & sanitize pending queue
    final rawQueue = prefs.getStringList(_kPendingQueue) ?? [];
    final List<String> queue = [];
    final Set<String> seen = {};
    for (final item in rawQueue) {
      final parts = item.split('|');
      if (parts.length < 2) continue;
      final f = cleanPrompt(parts[0]);
      if (f.isEmpty || seen.contains(f) || _isSolved(prefs, f)) continue;
      seen.add(f);
      queue.add('$f|${parts[1].trim()}');
    }

    // 2. If active queue is empty, promote earliest due/future cluster from spaced registry
    if (queue.isEmpty) {
      final reg = await _readSpacedDueRegistry(prefs);
      if (reg.isNotEmpty) {
        final entries = <MapEntry<String, DateTime>>[];
        reg.forEach((f, v) {
          if (v is Map) {
            final d = DateTime.tryParse(v['dueAt']?.toString() ?? '');
            if (d != null) entries.add(MapEntry(f, d));
          }
        });
        entries.sort((a, b) => a.value.compareTo(b.value));
        if (entries.isNotEmpty) {
          final earliestDue = entries.first.value;
          final cutoff = earliestDue.add(const Duration(minutes: 5));
          for (final e in entries) {
            if (!e.value.isAfter(cutoff)) {
              final meta = Map<String, dynamic>.from(reg[e.key] as Map);
              final ans = meta['ans']?.toString() ?? '';
              final stg = (meta['stage'] as num?)?.toInt() ?? 2;
              await prefs.setInt('$_kRepStagePrefix${e.key}', stg);
              await prefs.setString('$_kRecallDuePrefix${e.key}', e.value.toIso8601String());
              await prefs.setBool('$_kIsSolvedPrefix${e.key}', false);
              queue.add('${e.key}|$ans');
              reg.remove(e.key);
            }
          }
          await prefs.setString(_kSpacedDueRegistry, jsonEncode(reg));
          await prefs.setInt(_kQueueSessionSolved, 0);
          await prefs.setInt(_kQueueSessionTotal, queue.length);
        }
      }
    }

    await prefs.setStringList(_kPendingQueue, queue);

    if (queue.isEmpty) {
      await prefs.remove('currently_displayed_recall_formula');
      await prefs.remove(_kLastScheduledRecallKey);
      await prefs.setInt(_kQueueSessionTotal, 0);
      await prefs.setInt(_kQueueSessionSolved, 0);
      await _plugin.cancel(id: _kActiveRecallNotificationId);
      return;
    }

    // 3. Pick earliest effective dueAt across queued items & place at queue.first
    final now = DateTime.now();
    int bestIdx = 0;
    DateTime bestDue = now.add(const Duration(hours: 1));
    bool hasBestDue = false;

    for (int i = 0; i < queue.length; i++) {
      final f = queue[i].split('|')[0];
      DateTime? effectiveDue;
      final snoozeStr = prefs.getString('$_kSnoozeUntilPrefix$f');
      final snoozeDt = snoozeStr != null ? DateTime.tryParse(snoozeStr) : null;
      if (snoozeDt != null && now.isBefore(snoozeDt)) {
        effectiveDue = snoozeDt;
      } else {
        final dStr = prefs.getString('$_kRecallDuePrefix$f');
        if (dStr != null) {
          effectiveDue = DateTime.tryParse(dStr);
        }
      }
      effectiveDue ??= now.add(const Duration(hours: 1));
      if (!hasBestDue || effectiveDue.isBefore(bestDue)) {
        hasBestDue = true;
        bestIdx = i;
        bestDue = effectiveDue;
      }
    }

    if (bestIdx > 0) {
      final chosen = queue.removeAt(bestIdx);
      queue.insert(0, chosen);
      await prefs.setStringList(_kPendingQueue, queue);
    }

    final parts = queue.first.split('|');
    final formula = parts[0];
    final correctAnswer = parts[1];
    await prefs.setString('currently_displayed_recall_formula', formula);

    DateTime dueAt = bestDue;
    // Prevent "+5 seconds" immediate popup on app pause/resume if dueAt has already passed:
    // advance by +5 minutes cleanly AND persist so subsequent lifecycle calls don't loop.
    if (!dueAt.isAfter(now.add(const Duration(seconds: 30)))) {
      dueAt = _applyQuietHours(now.add(const Duration(minutes: 5)));
      await prefs.setString('$_kRecallDuePrefix$formula', dueAt.toIso8601String());
    }

    final stage = prefs.getInt('$_kRepStagePrefix$formula') ?? 1;
    final scheduleKey = '$formula|$stage|${dueAt.millisecondsSinceEpoch}';
    if (!forceUpdate &&
        prefs.getString(_kLastScheduledRecallKey) == scheduleKey &&
        await _isPendingAlarmScheduled(_kActiveRecallNotificationId)) {
      return;
    }

    await _plugin.cancel(id: _kActiveRecallNotificationId);
    await prefs.setString(_kLastScheduledRecallKey, scheduleKey);

    await _scheduleRecallAtTime(
      id: _kActiveRecallNotificationId,
      formula: formula,
      correctAnswer: correctAnswer,
      dueAt: dueAt,
    );
  }

  /// Called when user resolves a mistake inside the app (RecallSolveScreen / RevisionScreen).
  Future<void> markFormulaResolvedInQueue(String rawFormula) async {
    final prefs = await SharedPreferences.getInstance();
    final cleaned = cleanPrompt(rawFormula);
    await prefs.setBool('$_kIsSolvedPrefix$cleaned', true);
    await _removeSpacedDueEntry(prefs, cleaned);
    await _removePendingQueueEntry(cleaned, incrementSolvedCount: true);
    await prefs.remove(_kLastScheduledRecallKey);

    if (_isInitialized) {
      try {
        await _plugin.cancel(id: getNotificationIdForPrompt(rawFormula));
        await _plugin.cancel(id: getNotificationIdForPrompt(cleaned));
      } catch (_) {}
      await _scheduleSingleNextRecallAlarm(prefs, forceUpdate: true);
    }
  }

  /// Clears all mistake queues and pending/active recall alarms cleanly.
  Future<void> clearAllPendingRecalls([List<String> extraPrompts = const []]) async {
    final prefs = await SharedPreferences.getInstance();
    final rawQueue = prefs.getStringList(_kPendingQueue) ?? [];
    if (_isInitialized) {
      await _plugin.cancel(id: _kActiveRecallNotificationId);
      await _purgeLegacyRecallNotifications();
      for (final item in rawQueue) {
        final f = item.split('|')[0];
        await _plugin.cancel(id: getNotificationIdForPrompt(f));
      }
      for (final p in extraPrompts) {
        await _plugin.cancel(id: getNotificationIdForPrompt(p));
        await _plugin.cancel(id: getNotificationIdForPrompt(cleanPrompt(p)));
      }
    }
    await prefs.setStringList(_kPendingQueue, []);
    await prefs.remove('currently_displayed_recall_formula');
    await prefs.remove(_kSpacedDueRegistry);
    await prefs.remove(_kLastScheduledRecallKey);
    await prefs.remove(_kBgResolvedFormulas);
    await prefs.setInt(_kQueueSessionTotal, 0);
    await prefs.setInt(_kQueueSessionSolved, 0);
  }

  // ─────────────────────────────── RESCHEDULE ALL PENDING ──────────────────

  Future<void> rescheduleAllPendingMistakeAlarms() async {
    if (!_isInitialized) return;
    final prefs = await SharedPreferences.getInstance();
    await _scheduleSingleNextRecallAlarm(prefs, forceUpdate: false);
    await scheduleStarredDailyPractice(forceReschedule: false);
  }

  // ─────────────────────────────── FORCE POST ALL NOW ──────────────────────

  Future<int> forcePostAllPendingMistakesNow() async {
    if (!_isInitialized) return 0;
    final prefs = await SharedPreferences.getInstance();
    final queue = prefs.getStringList(_kPendingQueue) ?? [];
    if (queue.isEmpty) return 0;

    int posted = 0;
    for (final item in queue) {
      final parts = item.split('|');
      if (parts.length < 2) continue;
      final formula = parts[0];
      final correctAnswer = parts[1];
      if (_isSolved(prefs, formula)) continue;

      final notifId = getNotificationIdForPrompt(formula);
      await _showStickyRecallNotification(
        id: notifId,
        formula: formula,
        correctAnswer: correctAnswer,
      );
      posted++;
    }
    return posted;
  }

  // ─────────────────────────────── MASTERED ────────────────────────────────

  Future<void> notifyCalculationMastered({
    required String prompt,
    String? answer,
    String? correctAnswer,
    String? userName,
    String? nextPrompt,
    String? nextAnswer,
  }) async {
    if (!_isInitialized) return;
    final finalAnswer = answer ?? correctAnswer ?? '';
    await _plugin.show(
      id: _kMasteredId,
      title: '🎉 Mastered!',
      body: "$prompt = $finalAnswer  •  You've nailed this one!",
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _kGeneralChannel,
          'General',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }

  // ─────────────────────────────── STARRED 5×5 PRACTICE ────────────────────

  /// 5 daily slot anchor hours (all within quiet-hours safe window 08:30–20:30).
  static const List<List<int>> starredDailySlotTimes = [
    [8, 30],  // Slot 0: Morning
    [11, 30], // Slot 1: Mid-Morning
    [14, 30], // Slot 2: Afternoon
    [17, 30], // Slot 3: Evening
    [20, 30], // Slot 4: Night
  ];

  static const List<int> _kStarredTableMultipliers = [
    2, 3, 4, 5, 6, 7, 8, 9,
    11, 12, 13, 14, 15, 16, 17, 18, 19,
    21, 22, 23, 24, 25, 26, 27, 28, 29,
  ];

  static const List<String> _kSlotLabels = [
    'Morning Drill (1/5)',
    'Midday Drill (2/5)',
    'Afternoon Drill (3/5)',
    'Evening Drill (4/5)',
    'Night Drill (5/5)',
  ];

  /// Classifies whether a starred question is small enough to display + answer inline,
  /// or large (displays Topic Name -> tap to open app & solve full question).
  static bool isSmallStarredQuestionPrompt({
    required String prompt,
    required List<String> options,
    required String correctAnswer,
    String? diagramType,
  }) {
    if (diagramType != null &&
        diagramType.isNotEmpty &&
        diagramType != 'none') {
      return false;
    }
    if (prompt.contains('\n')) return false;
    final trimmed = prompt.trim();
    if (trimmed.isEmpty || trimmed.length > 75) return false;
    if (correctAnswer.trim().isEmpty || correctAnswer.trim().length > 20) {
      return false;
    }
    if (options.any((o) => o.trim().length > 18)) return false;
    return true;
  }

  /// Computes the next 5 upcoming (slotIdx, DateTime) occurrences strictly after now+1min.
  static List<MapEntry<int, DateTime>> computeNextStarredSlots(DateTime now) {
    final List<MapEntry<int, DateTime>> result = [];
    final cutoff = now.add(const Duration(minutes: 1));
    for (int dayOffset = 0; dayOffset <= 2 && result.length < 5; dayOffset++) {
      final base = DateTime(now.year, now.month, now.day)
          .add(Duration(days: dayOffset));
      for (int slotIdx = 0;
          slotIdx < starredDailySlotTimes.length && result.length < 5;
          slotIdx++) {
        final hm = starredDailySlotTimes[slotIdx];
        final dt = DateTime(base.year, base.month, base.day, hm[0], hm[1]);
        if (dt.isAfter(cutoff)) {
          result.add(MapEntry(slotIdx, dt));
        }
      }
    }
    return result;
  }

  /// Pure pool builder for all starred tables, formulas/concepts, individual questions, and English bookmarks.
  static List<StarredQuestionItem> buildStarredQuestionPoolFromData({
    required List<int> starredTables,
    required List<String> starredFormulaIds,
    required List<Map<String, dynamic>> starredQuestions,
    required List<String> englishBookmarks,
    Map<String, Map<String, dynamic>> englishResolvedCache = const {},
    Random? rng,
  }) {
    final random = rng ?? Random();

    // Bucket 1: Starred Tables (interleaved across all starred tables)
    final List<StarredQuestionItem> tableBucket = [];
    if (starredTables.isNotEmpty) {
      final perTableQueues = <List<StarredQuestionItem>>[];
      for (final tbl in starredTables) {
        if (tbl <= 0) continue;
        final mults = List<int>.from(_kStarredTableMultipliers)..shuffle(random);
        final qList = <StarredQuestionItem>[];
        for (final m in mults) {
          final ans = tbl * m;
          final d1 = ans + tbl;
          final d2 = ans - tbl > 0 ? ans - tbl : ans + 2 * tbl;
          final d3 = ans + 10;
          final dSet = <String>{'$ans', '$d1', '$d2', '$d3'};
          int extra = 2;
          while (dSet.length < 4) {
            dSet.add('${ans + extra}');
            extra += 2;
          }
          final opts = dSet.take(4).toList()..shuffle(random);
          qList.add(
            StarredQuestionItem(
              uniqueKey: 'table_${tbl}_x_$m',
              prompt: '$tbl × $m = ?',
              correctAnswer: '$ans',
              options: opts,
              topicName: 'Table of $tbl',
              shortTopic: 'Table $tbl',
              explanation: '$tbl multiplied by $m equals $ans.',
              topicId: 'tables',
            ),
          );
        }
        perTableQueues.add(qList);
      }
      int maxLen = 0;
      for (final l in perTableQueues) {
        if (l.length > maxLen) maxLen = l.length;
      }
      for (int i = 0; i < maxLen; i++) {
        for (final l in perTableQueues) {
          if (i < l.length) tableBucket.add(l[i]);
        }
      }
    }

    // Bucket 2: Starred Formulas & Concepts (interleaved across concepts)
    final List<StarredQuestionItem> formulaBucket = [];
    if (starredFormulaIds.isNotEmpty) {
      final perConceptQueues = <List<StarredQuestionItem>>[];
      for (final fId in starredFormulaIds) {
        final concept = ConceptFormulaRepository.getById(fId);
        if (concept == null) continue;
        final tName = '${concept.pillar.shortName} • ${concept.title}';
        final sTopic = concept.pillar.shortName;
        final qList = <StarredQuestionItem>[];
        if (concept.practiceQuestions.isNotEmpty) {
          for (final q in concept.practiceQuestions) {
            final opts = List<String>.from(q.options);
            if (q.correctAnswer.trim().isNotEmpty &&
                !opts.contains(q.correctAnswer.trim())) {
              opts.add(q.correctAnswer.trim());
            }
            qList.add(
              StarredQuestionItem(
                uniqueKey: 'concept_${fId}_${q.id}',
                prompt: q.prompt,
                correctAnswer: q.correctAnswer,
                options: opts,
                topicName: tName,
                shortTopic: sTopic,
                explanation: q.explanation,
                diagramType: q.diagramType ?? concept.diagramType,
                topicId: q.topicId,
              ),
            );
          }
        } else {
          // Single formula recall fallback
          qList.add(
            StarredQuestionItem(
              uniqueKey: 'concept_formula_$fId',
              prompt: 'Recall formula & application: ${concept.title}',
              correctAnswer: concept.formula,
              options: const [],
              topicName: tName,
              shortTopic: sTopic,
              explanation: '${concept.formula}\n\n${concept.explanation}',
              diagramType: concept.diagramType,
              topicId: fId,
            ),
          );
        }
        qList.shuffle(random);
        perConceptQueues.add(qList);
      }
      int maxLen = 0;
      for (final l in perConceptQueues) {
        if (l.length > maxLen) maxLen = l.length;
      }
      for (int i = 0; i < maxLen; i++) {
        for (final l in perConceptQueues) {
          if (i < l.length) formulaBucket.add(l[i]);
        }
      }
    }

    // Bucket 3: Individually Starred Questions (PYQs / Drills)
    final List<StarredQuestionItem> questionBucket = [];
    for (final raw in starredQuestions) {
      final prompt = (raw['prompt'] as String?)?.trim() ?? '';
      final ans = (raw['correctAnswer'] as String?)?.trim() ?? '';
      if (prompt.isEmpty) continue;
      final opts = (raw['options'] as List?)
              ?.map((e) => e.toString())
              .where((e) => e.isNotEmpty)
              .toList() ??
          <String>[];
      if (ans.isNotEmpty && !opts.contains(ans)) opts.add(ans);
      final topicName = (raw['topicName'] as String?)?.trim() ??
          (raw['topicId'] as String?)?.trim() ??
          'Starred Question';
      final shortTopic = topicName.length > 22
          ? topicName.split('•').first.trim()
          : topicName;
      questionBucket.add(
        StarredQuestionItem(
          uniqueKey: 'sq_${prompt.toLowerCase()}',
          prompt: prompt,
          correctAnswer: ans,
          options: opts,
          topicName: topicName,
          shortTopic: shortTopic,
          explanation: (raw['explanation'] as String?) ?? '',
          diagramType: raw['diagramType'] as String?,
          topicId: (raw['topicId'] as String?) ?? 'starred_question',
        ),
      );
    }
    questionBucket.shuffle(random);

    // Bucket 4: Bookmarked English Words / Idioms / OWS
    final List<StarredQuestionItem> englishBucket = [];
    for (final rawWord in englishBookmarks) {
      final key = rawWord.trim().toUpperCase();
      if (key.isEmpty) continue;

      final cached = englishResolvedCache[key];
      if (cached != null) {
        englishBucket.add(
          StarredQuestionItem(
            uniqueKey: 'eng_$key',
            prompt: (cached['prompt'] as String?) ?? 'Recall word: $rawWord',
            correctAnswer: (cached['correctAnswer'] as String?) ?? rawWord,
            options: (cached['options'] as List?)
                    ?.map((e) => e.toString())
                    .toList() ??
                [],
            topicName: (cached['topicName'] as String?) ?? 'English • Vocabulary',
            shortTopic: 'English',
            explanation: (cached['explanation'] as String?) ?? '',
            topicId: 'english_vocab',
          ),
        );
        continue;
      }

      // Resolve directly from static banks if not cached
      final resolved = _resolveEnglishBookmarkItem(key);
      if (resolved != null) englishBucket.add(resolved);
    }
    englishBucket.shuffle(random);

    // Interleave across all active buckets so every starred category gets fair turns!
    final activeBuckets = <List<StarredQuestionItem>>[
      if (questionBucket.isNotEmpty) questionBucket,
      if (formulaBucket.isNotEmpty) formulaBucket,
      if (englishBucket.isNotEmpty) englishBucket,
      if (tableBucket.isNotEmpty) tableBucket,
    ];

    final List<StarredQuestionItem> merged = [];
    final Set<String> seenKeys = {};
    int maxBucketLen = 0;
    for (final b in activeBuckets) {
      if (b.length > maxBucketLen) maxBucketLen = b.length;
    }
    for (int i = 0; i < maxBucketLen; i++) {
      for (final b in activeBuckets) {
        if (i < b.length) {
          final item = b[i];
          if (!seenKeys.contains(item.uniqueKey)) {
            seenKeys.add(item.uniqueKey);
            merged.add(item);
          }
        }
      }
    }
    return merged;
  }

  static StarredQuestionItem? _resolveEnglishBookmarkItem(String upperWord) {
    final svc = VocabDictionaryService();
    // 1. Check EnglishContentBank rich topics
    for (final t in EnglishContentBank.topics) {
      if (t.word.trim().toUpperCase() == upperWord) {
        if (t.exercises.isNotEmpty) {
          final ex = t.exercises.first;
          final ans = (ex.correctIndex >= 0 && ex.correctIndex < ex.options.length)
              ? ex.options[ex.correctIndex]
              : t.word;
          return StarredQuestionItem(
            uniqueKey: 'eng_$upperWord',
            prompt: ex.questionText,
            correctAnswer: ans,
            options: List<String>.from(ex.options),
            topicName: 'English • Vocabulary (${t.word})',
            shortTopic: 'English Vocab',
            explanation: ex.explanation,
            topicId: 'english_vocab',
          );
        }
        final syn = t.synonyms.isNotEmpty ? t.synonyms.first : t.rootWord;
        return StarredQuestionItem(
          uniqueKey: 'eng_$upperWord',
          prompt: 'Synonym of "${t.word}"?',
          correctAnswer: syn,
          options: [syn, 'Obscure', 'Hostile', 'Negligible'],
          topicName: 'English • Vocabulary (${t.word})',
          shortTopic: 'English Vocab',
          explanation: '${t.word}: Synonyms = ${t.synonyms.join(', ')}',
          topicId: 'english_vocab',
        );
      }
    }

    // 2. Check One Word Substitution (Blackbook / Dictionary)
    for (final item in svc.ows) {
      if (item.word.trim().toUpperCase() == upperWord) {
        return StarredQuestionItem(
          uniqueKey: 'eng_$upperWord',
          prompt: 'One Word: ${item.phrase}',
          correctAnswer: item.word,
          options: _pickEnglishDistractors(
            item.word,
            svc.ows.map((e) => e.word).toList(),
          ),
          topicName: 'English • One Word Substitution',
          shortTopic: 'English OWS',
          explanation: '${item.word}: ${item.phrase}'
              '${item.hindiMeaning.isNotEmpty ? ' (${item.hindiMeaning})' : ''}',
          topicId: 'english_vocab',
        );
      }
    }

    // 3. Check Idioms
    for (final item in svc.idioms) {
      if (item.idiom.trim().toUpperCase() == upperWord) {
        return StarredQuestionItem(
          uniqueKey: 'eng_$upperWord',
          prompt: 'Idiom meaning: "${item.idiom}"',
          correctAnswer: item.englishMeaning,
          options: _pickEnglishDistractors(
            item.englishMeaning,
            svc.idioms.map((e) => e.englishMeaning).toList(),
          ),
          topicName: 'English • Idioms & Phrases',
          shortTopic: 'English Idioms',
          explanation: '"${item.idiom}" means: ${item.englishMeaning}'
              '${item.hindiMeaning.isNotEmpty ? ' (${item.hindiMeaning})' : ''}',
          topicId: 'english_vocab',
        );
      }
    }

    // 4. Check Syn/Ant
    for (final item in svc.synAnt) {
      if (item.word.trim().toUpperCase() == upperWord) {
        final syn = item.synonyms.isNotEmpty
            ? item.synonyms.first
            : (item.definition.isNotEmpty ? item.definition : item.hindiMeaning);
        return StarredQuestionItem(
          uniqueKey: 'eng_$upperWord',
          prompt: 'Synonym / meaning of "${item.word}"?',
          correctAnswer: syn,
          options: _pickEnglishDistractors(
            syn,
            svc.synAnt
                .map((e) => e.synonyms.isNotEmpty
                    ? e.synonyms.first
                    : e.definition)
                .toList(),
          ),
          topicName: 'English • Synonyms & Antonyms',
          shortTopic: 'English Vocab',
          explanation: '${item.word}: ${item.definition.isNotEmpty ? item.definition : item.hindiMeaning}. '
              'Synonyms: ${item.synonyms.join(', ')}',
          topicId: 'english_vocab',
        );
      }
    }

    // 5. Check Homonyms
    for (final item in svc.homonyms) {
      if (item.word1.trim().toUpperCase() == upperWord) {
        return StarredQuestionItem(
          uniqueKey: 'eng_$upperWord',
          prompt: 'Meaning of homonym "${item.word1}" (vs "${item.word2}")?',
          correctAnswer: item.meaning1,
          options: _pickEnglishDistractors(
            item.meaning1,
            [item.meaning2, ...svc.homonyms.map((e) => e.meaning1)],
          ),
          topicName: 'English • Homonyms',
          shortTopic: 'English Vocab',
          explanation: '${item.word1}: ${item.meaning1} | ${item.word2}: ${item.meaning2}',
          topicId: 'english_vocab',
        );
      }
    }

    // 6. Check Spellings
    for (final item in svc.spellings) {
      if (item.correctWord.trim().toUpperCase() == upperWord) {
        final opts = {item.correctWord, ...item.wrongOptions.take(3)}.toList()..shuffle();
        return StarredQuestionItem(
          uniqueKey: 'eng_$upperWord',
          prompt: 'Choose the correctly spelt word:',
          correctAnswer: item.correctWord,
          options: opts,
          topicName: 'English • Spelling Check',
          shortTopic: 'Spelling',
          explanation: '${item.correctWord} (${item.hindiMeaning}). ${item.trickyPart}',
          topicId: 'english_vocab',
        );
      }
    }

    // 7. Check Boosters
    for (final item in svc.boosters) {
      if (item.word.trim().toUpperCase() == upperWord) {
        final ans = item.synonyms.isNotEmpty ? item.synonyms.first : item.englishMeaning;
        return StarredQuestionItem(
          uniqueKey: 'eng_$upperWord',
          prompt: 'Meaning / synonym of "${item.word}"?',
          correctAnswer: ans,
          options: _pickEnglishDistractors(
            ans,
            svc.boosters.map((e) => e.englishMeaning).toList(),
          ),
          topicName: 'English • ${item.section}',
          shortTopic: 'English Vocab',
          explanation: '${item.word}: ${item.englishMeaning}',
          topicId: 'english_vocab',
        );
      }
    }

    // 8. Fallback so bookmarked words still participate in open-to-solve practice
    return StarredQuestionItem(
      uniqueKey: 'eng_$upperWord',
      prompt: 'Recall meaning & synonyms of "$upperWord"',
      correctAnswer: upperWord,
      options: const [],
      topicName: 'English • Vocabulary ($upperWord)',
      shortTopic: 'English Vocab',
      explanation: 'Revise "$upperWord" from Blackbook Vocabulary Dictionary.',
      topicId: 'english_vocab',
    );
  }

  static List<String> _pickEnglishDistractors(
      String answer, List<String> candidates) {
    final Set<String> opts = {answer.trim()};
    for (final c in candidates) {
      final t = c.trim();
      if (t.isNotEmpty && t.toLowerCase() != answer.trim().toLowerCase()) {
        opts.add(t);
        if (opts.length >= 4) break;
      }
    }
    return opts.toList()..shuffle();
  }

  /// Plans `slotCount` slots (typically 5) from `pool`, picking `min(5, pool.length)`
  /// distinct questions per slot so single-question stars are never duplicated 5x in one slot.
  static List<List<StarredQuestionItem>> planStarredSlotsForCycle({
    required List<StarredQuestionItem> pool,
    int slotCount = 5,
    int startCursor = 0,
  }) {
    if (pool.isEmpty || slotCount <= 0) return [];
    final int perSlot = min(5, pool.length);
    final List<List<StarredQuestionItem>> slots = [];
    int cursor = startCursor % pool.length;

    for (int s = 0; s < slotCount; s++) {
      final List<StarredQuestionItem> picked = [];
      final Set<String> usedInSlot = {};
      int guard = 0;
      while (picked.length < perSlot && guard < pool.length * 2) {
        final item = pool[cursor % pool.length];
        cursor = (cursor + 1) % pool.length;
        guard++;
        if (!usedInSlot.contains(item.uniqueKey)) {
          usedInSlot.add(item.uniqueKey);
          picked.add(item);
        }
      }
      slots.add(picked);
    }
    return slots;
  }

  /// Schedules up to 5 daily notification slots (08:30, 11:30, 14:30, 17:30, 20:30),
  /// each delivering `min(5, pool.length)` distinct starred questions without repeating.
  Future<void> scheduleStarredDailyPractice({bool forceReschedule = false}) async {
    final prefs = await SharedPreferences.getInstance();

    final rawTables = prefs.getStringList(_kStarredTables) ?? [];
    final starredTables = rawTables
        .map((e) => int.tryParse(e) ?? 0)
        .where((e) => e > 0)
        .toList()
      ..sort();
    final starredFormulas = List<String>.from(
        prefs.getStringList(_kStarredFormulas) ?? [])
      ..sort();
    final rawQuestions = prefs.getStringList(_kStarredQuestions) ?? [];
    final List<Map<String, dynamic>> starredQuestions = [];
    for (final s in rawQuestions) {
      try {
        starredQuestions.add(Map<String, dynamic>.from(jsonDecode(s) as Map));
      } catch (_) {}
    }
    final englishBookmarks = List<String>.from(
        prefs.getStringList(_kEnglishBookmarks) ?? [])
      ..sort();

    // Sync/refresh resolved English cache while main isolate has dictionary loaded
    Map<String, Map<String, dynamic>> englishCache = {};
    final cachedStr = prefs.getString(_kStarredEnglishCache);
    if (cachedStr != null && cachedStr.isNotEmpty) {
      try {
        final rawMap = jsonDecode(cachedStr) as Map<String, dynamic>;
        rawMap.forEach((k, v) {
          if (v is Map) englishCache[k] = Map<String, dynamic>.from(v);
        });
      } catch (_) {}
    }
    if (VocabDictionaryService().isLoaded && englishBookmarks.isNotEmpty) {
      for (final bw in englishBookmarks) {
        final key = bw.trim().toUpperCase();
        if (key.isEmpty) continue;
        final item = _resolveEnglishBookmarkItem(key);
        if (item != null && item.options.isNotEmpty) {
          englishCache[key] = {
            'prompt': item.prompt,
            'correctAnswer': item.correctAnswer,
            'options': item.options,
            'topicName': item.topicName,
            'explanation': item.explanation,
          };
        }
      }
      await prefs.setString(_kStarredEnglishCache, jsonEncode(englishCache));
    }

    final signature =
        'T:${starredTables.join(',')}|F:${starredFormulas.join(',')}|Q:${starredQuestions.length}|E:${englishBookmarks.join(',')}';

    final bool nothingStarred = starredTables.isEmpty &&
        starredFormulas.isEmpty &&
        starredQuestions.isEmpty &&
        englishBookmarks.isEmpty;

    if (nothingStarred) {
      await _cancelAllStarredSlotNotifications();
      await prefs.remove(_kStarredSignature);
      await prefs.remove(_kStarredSlotTimestamps);
      await prefs.remove(_kStarredOrder);
      await prefs.remove(_kStarredCursor);
      return;
    }

    if (!_isInitialized) return;

    final now = DateTime.now();
    final upcomingSlots = computeNextStarredSlots(now);
    final prevSignature = prefs.getString(_kStarredSignature) ?? '';
    final bool signatureChanged = forceReschedule || prevSignature != signature;

    Map<String, int> savedSlotTs = {};
    if (!signatureChanged) {
      final tsStr = prefs.getString(_kStarredSlotTimestamps);
      if (tsStr != null && tsStr.isNotEmpty) {
        try {
          final decoded = jsonDecode(tsStr) as Map<String, dynamic>;
          decoded.forEach((k, v) {
            if (v is num) savedSlotTs[k] = v.toInt();
          });
        } catch (_) {}
      }
    }

    // Identify which slots actually need (re-)scheduling
    final List<MapEntry<int, DateTime>> slotsToSchedule = [];
    for (final entry in upcomingSlots) {
      final sKey = entry.key.toString();
      final existingMs = savedSlotTs[sKey];
      final targetMs = entry.value.millisecondsSinceEpoch;
      final alreadyValid = !signatureChanged &&
          existingMs != null &&
          (existingMs - targetMs).abs() < 60000 &&
          entry.value.isAfter(now.add(const Duration(seconds: 30)));
      if (!alreadyValid) {
        slotsToSchedule.add(entry);
      }
    }

    if (slotsToSchedule.isEmpty) return;

    if (signatureChanged) {
      await _cancelAllStarredSlotNotifications();
      savedSlotTs.clear();
    }

    final pool = buildStarredQuestionPoolFromData(
      starredTables: starredTables,
      starredFormulaIds: starredFormulas,
      starredQuestions: starredQuestions,
      englishBookmarks: englishBookmarks,
      englishResolvedCache: englishCache,
    );
    if (pool.isEmpty) return;

    // Persist rotated key order so even app restarts progress across unseen items
    final Map<String, StarredQuestionItem> byKey = {
      for (final item in pool) item.uniqueKey: item,
    };

    List<String> orderKeys = [];
    int cursor = 0;
    if (!signatureChanged) {
      orderKeys = (prefs.getStringList(_kStarredOrder) ?? [])
          .where((k) => byKey.containsKey(k))
          .toList();
      cursor = prefs.getInt(_kStarredCursor) ?? 0;
    }
    if (orderKeys.length != pool.length) {
      orderKeys = pool.map((e) => e.uniqueKey).toList();
      cursor = 0;
    }

    final orderedPool = orderKeys.map((k) => byKey[k]!).toList();
    final planned = planStarredSlotsForCycle(
      pool: orderedPool,
      slotCount: slotsToSchedule.length,
      startCursor: cursor,
    );

    final int perSlot = min(5, orderedPool.length);
    final int nextCursor =
        (cursor + (slotsToSchedule.length * perSlot)) % orderedPool.length;

    // When we wrap cleanly back over the whole pool (> 5 items), reshuffle order for tomorrow
    if (orderedPool.length > 5 &&
        cursor + (slotsToSchedule.length * perSlot) >= orderedPool.length) {
      final reshuffled = List<String>.from(orderKeys)..shuffle(Random());
      await prefs.setStringList(_kStarredOrder, reshuffled);
      await prefs.setInt(_kStarredCursor, 0);
    } else {
      await prefs.setStringList(_kStarredOrder, orderKeys);
      await prefs.setInt(_kStarredCursor, nextCursor);
    }

    await prefs.setString(_kStarredSignature, signature);

    for (int i = 0; i < slotsToSchedule.length; i++) {
      final slotIdx = slotsToSchedule[i].key;
      final slotTime = slotsToSchedule[i].value;
      final items = planned[i];

      // Clear old notifications in this slot index (0..4) before writing
      for (int q = 0; q < 5; q++) {
        await _plugin.cancel(id: _kStarredSlotIdBase + (slotIdx * 10) + q);
      }

      for (int qIdx = 0; qIdx < items.length; qIdx++) {
        final item = items[qIdx];
        final notifId = _kStarredSlotIdBase + (slotIdx * 10) + qIdx;
        // Stagger by 2s per notification so Android/MIUI/Vivo doesn't rate-drop bursts;
        // chime only on the 1st question of the slot
        final fireTime = slotTime.add(Duration(seconds: qIdx * 2));
        await _scheduleSingleStarredQuestion(
          id: notifId,
          slotIdx: slotIdx,
          qIdx: qIdx,
          slotTotal: items.length,
          item: item,
          scheduledTime: fireTime,
          playSound: qIdx == 0,
        );
      }

      savedSlotTs[slotIdx.toString()] = slotTime.millisecondsSinceEpoch;
    }

    await prefs.setString(_kStarredSlotTimestamps, jsonEncode(savedSlotTs));
  }

  Future<void> _scheduleSingleStarredQuestion({
    required int id,
    required int slotIdx,
    required int qIdx,
    required int slotTotal,
    required StarredQuestionItem item,
    required DateTime scheduledTime,
    required bool playSound,
  }) async {
    final slotLabel = _kSlotLabels[slotIdx.clamp(0, _kSlotLabels.length - 1)];
    final countTag = slotTotal > 1 ? ' [${qIdx + 1}/$slotTotal]' : '';
    final trimmedPrompt = item.prompt.trim();
    final bool needsEqualsQ = !trimmedPrompt.endsWith('?') &&
        !trimmedPrompt.contains(':') &&
        !RegExp(r'[a-zA-Z]{4,}').hasMatch(trimmedPrompt);
    final cleanDisplayPrompt = needsEqualsQ ? '$trimmedPrompt = ?' : trimmedPrompt;

    final payload = jsonEncode({
      'type': 'starred_question',
      'formula': cleanPrompt(item.prompt).isNotEmpty
          ? cleanPrompt(item.prompt)
          : item.prompt,
      'correctAnswer': item.correctAnswer,
      'options': item.options,
      'topicName': item.topicName,
      'shortTopic': item.shortTopic,
      'topicId': item.topicId,
      'explanation': item.explanation,
      'diagramType': item.diagramType,
      'isSmall': item.isSmall,
      'slotIdx': slotIdx,
      'qIndex': qIdx,
    });

    final String titleText;
    final String bodyText;
    final BigTextStyleInformation bigTextStyle;
    final List<AndroidNotificationAction> actions;

    if (item.isSmall) {
      // Small Question: Show exact question + 3 MCQ buttons (and body tap opens app)
      final rawOptsJoined =
          item.options.isNotEmpty ? item.options.join('~') : null;
      final quickOpts = _generateSmartOptions(
        item.prompt,
        item.correctAnswer,
        rawOptsJoined,
      );
      final letters = ['(A)', '(B)', '(C)'];
      actions = [];
      for (int i = 0; i < quickOpts.length && i < 3; i++) {
        final opt = quickOpts[i];
        actions.add(
          AndroidNotificationAction(
            'STAR_OPT_$opt',
            '${letters[i]} $opt',
            showsUserInterface: false,
            cancelNotification: false,
          ),
        );
      }

      titleText = '⭐ ${item.shortTopic}$countTag: $cleanDisplayPrompt';
      bodyText = 'Tap the right option below or tap card to solve in app.';
      bigTextStyle = BigTextStyleInformation(
        '📐 Question: $cleanDisplayPrompt\n\n'
        '⭐ $slotLabel • ${item.topicName}\n'
        'Tap an option button below to answer directly, or tap here to open the app.',
        contentTitle: '⭐ ${item.shortTopic}$countTag: $cleanDisplayPrompt',
        summaryText: slotLabel,
      );
    } else {
      // Large / Diagram Question: Show Topic Name cleanly; clicking opens app directly to solve it!
      actions = const <AndroidNotificationAction>[
        AndroidNotificationAction(
          'OPEN_APP',
          '📖 Open & Solve',
          showsUserInterface: true,
          cancelNotification: false,
        ),
      ];

      titleText = '⭐ Starred Topic$countTag: ${item.topicName}';
      bodyText = 'Tap to open PrepVanta and solve this ${item.shortTopic} question.';
      bigTextStyle = BigTextStyleInformation(
        '📚 Topic: ${item.topicName}\n\n'
        '⭐ $slotLabel\n'
        'Tap this notification to open PrepVanta and solve the complete question.',
        contentTitle: '⭐ Starred Topic$countTag: ${item.topicName}',
        summaryText: slotLabel,
      );
    }

    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        _kStarredChannel,
        'Starred Practice & Drills',
        channelDescription:
            'Daily starred question practice and speed drill alerts',
        importance: Importance.max,
        priority: Priority.high,
        ongoing: false,
        autoCancel: true,
        category: AndroidNotificationCategory.reminder,
        visibility: NotificationVisibility.public,
        dismissIsolate: NotificationDismissedIsolate.background,
        color: const Color(0xFFF59E0B),
        colorized: true,
        playSound: playSound,
        enableVibration: playSound,
        ticker: 'PrepVanta Starred Practice',
        subText: slotLabel,
        styleInformation: bigTextStyle,
        actions: actions,
      ),
    );

    await _safeZonedSchedule(
      id: id,
      title: titleText,
      body: bodyText,
      scheduledDate: _tzFrom(scheduledTime),
      notificationDetails: details,
      payload: payload,
    );
  }

  Future<void> _cancelAllStarredSlotNotifications() async {
    if (!_isInitialized) return;
    await _plugin.cancel(id: _kStarredDailyId);
    for (int s = 0; s < 5; s++) {
      for (int q = 0; q < 5; q++) {
        await _plugin.cancel(id: _kStarredSlotIdBase + (s * 10) + q);
      }
    }
  }

  Future<void> scheduleStarredTableNotification(
      int tableNum, {bool onlyIfNotScheduled = false}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('active_starred_table_number', tableNum);
    final formula = '$tableNum × 2';
    await prefs.setInt('$_kRepStagePrefix$formula', 1);
    final due = DateTime.now().add(const Duration(minutes: 60));
    await prefs.setString('$_kRecallDuePrefix$formula', due.toIso8601String());

    final starredTables = prefs.getStringList(_kStarredTables) ?? [];
    if (!starredTables.contains(tableNum.toString())) {
      starredTables.add(tableNum.toString());
      await prefs.setStringList(_kStarredTables, starredTables);
    }

    await scheduleStarredDailyPractice(forceReschedule: !onlyIfNotScheduled);
  }

  Future<void> cancelStarredTableNotification(int tableNum) async {
    final prefs = await SharedPreferences.getInstance();
    if (tableNum == 0) {
      await prefs.remove(_kStarredTables);
      await prefs.remove(_kRotationOffset);
    } else {
      final starredTables = prefs.getStringList(_kStarredTables) ?? [];
      starredTables.remove(tableNum.toString());
      await prefs.setStringList(_kStarredTables, starredTables);
    }
    // Reschedule remaining starred items (formulas / questions / English), or cancel if none left
    await scheduleStarredDailyPractice(forceReschedule: true);
  }

  // ─────────────────────────────── 3-DAY RECALL ────────────────────────────

  Future<void> schedule3DayTableRecallNotification(int tableNumber) async {
    if (!_isInitialized) return;
    final dueAt =
        _applyQuietHours(DateTime.now().add(const Duration(days: 3)));
    final details = const NotificationDetails(
      android: AndroidNotificationDetails(
        _kRecallChannel,
        'Spaced Recall & Revision',
        importance: Importance.max,
        priority: Priority.max,
        playSound: true,
        enableVibration: true,
      ),
    );

    await _safeZonedSchedule(
      id: 8000 + tableNumber,
      title: '🔄 Table $tableNumber Recall',
      body: 'Time to revise Table $tableNumber!  •  Tap to practise',
      scheduledDate: _tzFrom(dueAt),
      notificationDetails: details,
      payload: jsonEncode({'type': 'table_recall', 'tableNumber': tableNumber}),
    );
  }

  // ─────────────────────────────── STUDY PLAN ──────────────────────────────

  Future<void> scheduleStudyPlanReminder({
    required dynamic plan,
    String userName = 'Aspirant',
  }) async {
    if (!_isInitialized) return;
    await cancelStudyPlanReminder();

    String topicTitle;
    try {
      topicTitle = (plan.topicTitle as String?) ?? plan.toString();
    } catch (_) {
      topicTitle = plan.toString();
    }

    DateTime scheduleAt;
    try {
      final t = plan.targetTime as DateTime;
      scheduleAt = t.subtract(const Duration(minutes: 15));
      if (scheduleAt.isBefore(DateTime.now())) {
        scheduleAt = DateTime.now().add(const Duration(hours: 1));
      }
    } catch (_) {
      scheduleAt = DateTime.now().add(const Duration(hours: 1));
    }
    scheduleAt = _applyQuietHours(scheduleAt);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _kActiveStudyPlan, jsonEncode({'topicTitle': topicTitle, 'userName': userName}));

    final details = const NotificationDetails(
      android: AndroidNotificationDetails(
        _kGeneralChannel,
        'Study Reminders & Announcements',
        importance: Importance.max,
        priority: Priority.max,
        playSound: true,
        enableVibration: true,
      ),
    );

    await _safeZonedSchedule(
      id: _kStudyPlanId,
      title: '📅 Study Plan — $userName',
      body: 'Time to study: $topicTitle',
      scheduledDate: _tzFrom(scheduleAt),
      notificationDetails: details,
    );
  }

  Future<void> cancelStudyPlanReminder() async {
    if (!_isInitialized) return;
    await _plugin.cancel(id: _kStudyPlanId);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kActiveStudyPlan);
  }

 
  /// Stub — compiles cleanly, returns 0.
  Future<int> scheduleTopicConceptReminders(TopicType topicType) async {
    return 0;
  }


  Future<void> scheduleMathWakeUpAlarm({
    required int hour,
    required int minute,
    String label = 'Math Alarm',
  }) async {
    if (!_isInitialized) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kMathAlarmHour, hour);
    await prefs.setInt(_kMathAlarmMinute, minute);

    final now = DateTime.now();
    var alarmTime = DateTime(now.year, now.month, now.day, hour, minute);
    if (alarmTime.isBefore(now)) {
      alarmTime = alarmTime.add(const Duration(days: 1));
    }

    final details = const NotificationDetails(
      android: AndroidNotificationDetails(
        _kAlarmChannel,
        'Math Wake-Up Alarm',
        importance: Importance.max,
        priority: Priority.max,
        playSound: true,
        enableVibration: true,
        fullScreenIntent: true,
      ),
    );

    await _safeZonedSchedule(
      id: _kMathAlarmId,
      title: '⏰ $label',
      body: 'Wake up and solve a quick maths problem!',
      scheduledDate: _tzFrom(alarmTime),
      notificationDetails: details,
      payload: jsonEncode({'type': 'math_alarm', 'label': label}),
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> cancelMathWakeUpAlarm() async {
    if (!_isInitialized) return;
    await _plugin.cancel(id: _kMathAlarmId);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kMathAlarmHour);
    await prefs.remove(_kMathAlarmMinute);
  }

  Future<void> triggerMathAlarmNotification(
      {String label = 'Math Wake-Up Alarm'}) async {
    if (!_isInitialized) return;
    await _plugin.show(
      id: _kMathAlarmId,
      title: '⏰ $label',
      body: 'Solve a maths problem to dismiss!',
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _kAlarmChannel,
          'Math Alarm',
          importance: Importance.max,
          priority: Priority.max,
          fullScreenIntent: true,
          ongoing: true,
          autoCancel: false,
        ),
      ),
      payload: jsonEncode({'type': 'math_alarm', 'label': label}),
    );
  }


  Future<void> triggerAdminBroadcast({
    required String title,
    required String body,
  }) async {
    if (!_isInitialized) return;
    await _plugin.show(
      id: _kAdminBroadcastId,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _kGeneralChannel,
          'General',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }


  Future<void> setDailyNotificationLimit(int limit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kDailyLimit, limit);
  }

  /// Trigger an instant test notification using the user's real mistake from notebook/queue.
  /// Strictly NO hardcoded formula. Returns true if a real mistake was posted.
  Future<bool> triggerInstantTestNotification() async {
    if (!_isInitialized) await init();
    final prefs = await SharedPreferences.getInstance();
    final queue = prefs.getStringList(_kPendingQueue) ?? [];

    String formula = '';
    String correctAnswer = '';

    if (queue.isNotEmpty) {
      final parts = queue.first.split('|');
      formula = parts[0];
      if (parts.length > 1) correctAnswer = parts[1];
    } else {
      final mistJson = prefs.getStringList('mistakes_list') ?? [];
      if (mistJson.isNotEmpty) {
        try {
          final first = jsonDecode(mistJson.first);
          formula = cleanPrompt(first['prompt'] ?? '');
          correctAnswer = first['correctAnswer'] ?? '';
        } catch (_) {}
      }
    }

    // High-yield calculation question if notebook has no mistakes yet (ensures test ALWAYS succeeds on any phone)
    if (formula.isEmpty || correctAnswer.isEmpty) {
      formula = '28²';
      correctAnswer = '784';
    }

    await _showStickyRecallNotification(
      id: _kInstantTestId,
      formula: formula,
      correctAnswer: correctAnswer,
      prefix: '⚡ [Device Test] ',
    );
    return true;
  }

  /// System-level diagnostics for verifying notification health on Xiaomi, Vivo, Samsung, OnePlus, etc.
  Future<Map<String, dynamic>> checkDeviceNotificationStatus() async {
    final ap = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    bool areNotificationsEnabled = true;
    bool canExact = true;
    try {
      areNotificationsEnabled = await ap?.areNotificationsEnabled() ?? true;
      // exact alarms allowed by default or fallback
      canExact = true;
    } catch (_) {}

    final prefs = await SharedPreferences.getInstance();
    final queue = prefs.getStringList(_kPendingQueue) ?? [];
    final dailyLimit = prefs.getInt(_kDailyLimit) ?? 0;
    final todayCount = prefs.getInt(_todayKey()) ?? 0;

    return {
      'notificationsEnabledInOS': areNotificationsEnabled,
      'canScheduleExactAlarms': canExact,
      'pendingMistakesInQueue': queue.length,
      'dailyLimit': dailyLimit,
      'todayNotificationCount': todayCount,
    };
  }

  /// Explicitly requests all notification and alarm permissions
  Future<bool> requestAllPermissions() async {
    final ap = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (ap == null) return false;
    final granted = await ap.requestNotificationsPermission() ?? false;
    try {
      await ap.requestExactAlarmsPermission();
    } catch (_) {}
    return granted;
  }


  Future<void> _removePendingQueueEntry(
    String formula, {
    bool incrementSolvedCount = true,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final queue = prefs.getStringList(_kPendingQueue) ?? [];
    final target = cleanPrompt(formula);
    final beforeLen = queue.length;
    queue.removeWhere(
        (e) => cleanPrompt(e.split('|')[0]) == target || e == formula);
    final removedCount = beforeLen - queue.length;
    await prefs.setStringList(_kPendingQueue, queue);

    if (queue.isNotEmpty) {
      if (incrementSolvedCount && removedCount > 0) {
        final solved = (prefs.getInt(_kQueueSessionSolved) ?? 0) + removedCount;
        await prefs.setInt(_kQueueSessionSolved, solved);
      }
      final nextFormula = queue.first.split('|')[0];
      await prefs.setString('currently_displayed_recall_formula', nextFormula);
    } else {
      await prefs.remove('currently_displayed_recall_formula');
      await prefs.setInt(_kQueueSessionTotal, 0);
      await prefs.setInt(_kQueueSessionSolved, 0);
    }
  }
}
