import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_speed_practice/models/math_models.dart';
import 'package:math_speed_practice/providers/app_state_provider.dart';
import 'package:math_speed_practice/services/notification_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _RecordedNotifCall {
  final String method;
  final int id;
  final String? title;
  final String? body;
  final String? payload;
  final Map<dynamic, dynamic> rawArgs;

  _RecordedNotifCall({
    required this.method,
    required this.id,
    this.title,
    this.body,
    this.payload,
    required this.rawArgs,
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel notifChannel = MethodChannel(
    'dexterous.com/flutter/local_notifications',
  );

  final List<_RecordedNotifCall> recordedCalls = [];
  final List<Map<String, dynamic>> fakePendingRequests = [];
  final List<Map<String, dynamic>> fakeActiveNotifications = [];
  final List<int> cancelledIds = [];

  setUpAll(() async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    FlutterLocalNotificationsPlatform.instance =
        AndroidFlutterLocalNotificationsPlugin();

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(notifChannel, (MethodCall call) async {
      switch (call.method) {
        case 'initialize':
          return true;
        case 'createNotificationChannel':
        case 'deleteNotificationChannel':
        case 'requestNotificationsPermission':
        case 'requestExactAlarmsPermission':
          return true;
        case 'areNotificationsEnabled':
        case 'canScheduleExactNotifications':
          return true;
        case 'getNotificationAppLaunchDetails':
          return null;
        case 'pendingNotificationRequests':
          return List<Map<String, dynamic>>.from(fakePendingRequests);
        case 'getActiveNotifications':
          return List<Map<String, dynamic>>.from(fakeActiveNotifications);
        case 'cancel':
          if (call.arguments is int) {
            final id = call.arguments as int;
            cancelledIds.add(id);
            fakePendingRequests.removeWhere((e) => e['id'] == id);
            fakeActiveNotifications.removeWhere((e) => e['id'] == id);
          } else if (call.arguments is Map) {
            final id = call.arguments['id'] as int?;
            if (id != null) {
              cancelledIds.add(id);
              fakePendingRequests.removeWhere((e) => e['id'] == id);
              fakeActiveNotifications.removeWhere((e) => e['id'] == id);
            }
          }
          return null;
        case 'cancelAll':
          fakePendingRequests.clear();
          fakeActiveNotifications.clear();
          return null;
        case 'show':
        case 'zonedSchedule':
          final args = Map<dynamic, dynamic>.from(call.arguments as Map);
          final id = args['id'] as int;
          final title = args['title'] as String?;
          final body = args['body'] as String?;
          final payload = args['payload'] as String?;
          recordedCalls.add(
            _RecordedNotifCall(
              method: call.method,
              id: id,
              title: title,
              body: body,
              payload: payload,
              rawArgs: args,
            ),
          );
          if (call.method == 'show') {
            fakeActiveNotifications.removeWhere((e) => e['id'] == id);
            fakeActiveNotifications.add({
              'id': id,
              'title': title,
              'body': body,
              'payload': payload,
              'channelId': 'prepvanta_recall_v2',
            });
          } else {
            fakePendingRequests.removeWhere((e) => e['id'] == id);
            fakePendingRequests.add({
              'id': id,
              'title': title,
              'body': body,
              'payload': payload,
            });
          }
          return null;
        default:
          return null;
      }
    });

    SharedPreferences.setMockInitialValues({});
    await NotificationService().init();
  });

  tearDownAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(notifChannel, null);
    debugDefaultTargetPlatformOverride = null;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    recordedCalls.clear();
    fakePendingRequests.clear();
    fakeActiveNotifications.clear();
    cancelledIds.clear();
    NotificationService().onMistakeResolved = null;
    NotificationService().resetRescheduleThrottleForTesting();
  });

  List<MistakeModel> build13DivisionMistakes() {
    final pairs = [
      ['170 ÷ 5 = ?', '34'],
      ['10 ÷ 5 = ?', '2'],
      ['42 ÷ 6 = ?', '7'],
      ['36 ÷ 6 = ?', '6'],
      ['12 ÷ 3 = ?', '4'],
      ['136 ÷ 2 = ?', '68'],
      ['232 ÷ 4 = ?', '58'],
      ['296 ÷ 4 = ?', '74'],
      ['144 ÷ 12 = ?', '12'],
      ['168 ÷ 7 = ?', '24'],
      ['225 ÷ 15 = ?', '15'],
      ['192 ÷ 8 = ?', '24'],
      ['315 ÷ 9 = ?', '35'],
    ];
    final now = DateTime.now();
    return List.generate(pairs.length, (i) {
      return MistakeModel(
        id: 'div_$i',
        prompt: pairs[i][0],
        userAnswer: '1',
        correctAnswer: pairs[i][1],
        topicId: 'division',
        timestamp: now,
      );
    });
  }

  test('formatQueueBadge progresses [1/13] -> [2/13] -> [13/13] accurately', () async {
    final prefs = await SharedPreferences.getInstance();
    expect(NotificationService.formatQueueBadge(prefs, const []), '');
    expect(NotificationService.formatQueueBadge(prefs, ['170 ÷ 5|34']), '');

    final queue13 = List.generate(13, (i) => 'q$i|$i');
    await prefs.setInt('recall_queue_session_total', 13);
    await prefs.setInt('recall_queue_session_solved', 0);
    expect(NotificationService.formatQueueBadge(prefs, queue13), ' [1/13]');

    await prefs.setInt('recall_queue_session_solved', 1);
    expect(
      NotificationService.formatQueueBadge(prefs, queue13.sublist(1)),
      ' [2/13]',
    );

    await prefs.setInt('recall_queue_session_solved', 12);
    expect(
      NotificationService.formatQueueBadge(prefs, queue13.sublist(12)),
      ' [13/13]',
    );

    // Mid-queue addition: 2 solved, 11 remaining, 2 added -> 13 remaining, total 15
    await prefs.setInt('recall_queue_session_solved', 2);
    await prefs.setInt('recall_queue_session_total', 15);
    expect(NotificationService.formatQueueBadge(prefs, queue13), ' [3/15]');
  });

  test('13 mistakes enqueue onto SINGLE notification slot (7010) and counter progresses 1/13 -> 2/15 -> completion', () async {
    final prefs = await SharedPreferences.getInstance();
    final svc = NotificationService();
    final mistakes13 = build13DivisionMistakes();

    await svc.enqueueSessionMistakesAndTrigger(mistakes13, postImmediately: true);

    expect((prefs.getStringList('pending_recall_queue') ?? []).length, 13);
    expect(prefs.getInt('recall_queue_session_total'), 13);
    expect(prefs.getInt('recall_queue_session_solved'), 0);

    // Only single slot ID 7010 is used — never multiple per-formula IDs >= 10000
    final recallShows = recordedCalls.where((c) => c.method == 'show').toList();
    expect(recallShows.length, 1);
    expect(recallShows.first.id, 7010);
    expect(recallShows.first.title, contains('[1/13]'));
    expect(recallShows.first.title, contains('170 ÷ 5'));

    // Re-calling enqueue with same mistakes must deduplicate & preserve session total 13
    recordedCalls.clear();
    await svc.enqueueSessionMistakesAndTrigger(mistakes13);
    expect((prefs.getStringList('pending_recall_queue') ?? []).length, 13);
    expect(prefs.getInt('recall_queue_session_total'), 13);

    // Solve Q1 ('170 ÷ 5' = '34') via Day-1 option button
    recordedCalls.clear();
    await svc.handleOptionTapAction(
      '34',
      7010,
      jsonEncode({
        'type': 'recall',
        'formula': '170 ÷ 5',
        'correctAnswer': '34',
      }),
    );

    expect(prefs.getInt('recall_queue_session_solved'), 1);
    expect((prefs.getStringList('pending_recall_queue') ?? []).length, 12);
    expect(prefs.getStringList('bg_resolved_formulas'), contains('170 ÷ 5'));

    // Spaced stage registry moved '170 ÷ 5' to Stage 2
    final reg1 = jsonDecode(prefs.getString('spaced_stage_due_registry') ?? '{}')
        as Map<String, dynamic>;
    expect((reg1['170 ÷ 5'] as Map)['stage'], 2);

    // Feedback popup + next question Q2 BOTH use ID 7010, and Q2 displays [2/13]!
    final afterQ1Shows = recordedCalls.where((c) => c.method == 'show').toList();
    expect(afterQ1Shows.every((c) => c.id == 7010), isTrue);
    final q2Card = afterQ1Shows.last;
    expect(q2Card.title, contains('[2/13]'));
    expect(q2Card.title, contains('10 ÷ 5'));

    // Solve Q2 ('10 ÷ 5' = '2')
    recordedCalls.clear();
    await svc.handleOptionTapAction(
      '2',
      7010,
      jsonEncode({
        'type': 'recall',
        'formula': '10 ÷ 5',
        'correctAnswer': '2',
      }),
    );
    expect(prefs.getInt('recall_queue_session_solved'), 2);
    expect(recordedCalls.where((c) => c.method == 'show').last.title, contains('[3/13]'));

    // Wrong option tap on Q3 ('42 ÷ 6' != '9') rotates it instead of dropping/duplicating
    recordedCalls.clear();
    await svc.handleOptionTapAction(
      '9',
      7010,
      jsonEncode({
        'type': 'recall',
        'formula': '42 ÷ 6',
        'correctAnswer': '7',
      }),
    );
    expect(prefs.getInt('recall_queue_session_solved'), 2);
    final queueAfterWrong = prefs.getStringList('pending_recall_queue') ?? [];
    expect(queueAfterWrong.length, 11);
    expect(queueAfterWrong.last.startsWith('42 ÷ 6|7'), isTrue);

    // Mid-queue addition: 2 new mistakes added while 2 solved, 11 remaining -> total becomes 15, next is [3/15]
    await svc.enqueueSessionMistakesAndTrigger([
      MistakeModel(
        id: 'extra_1',
        prompt: '19 × 6 = ?',
        userAnswer: '104',
        correctAnswer: '114',
        topicId: 'tables',
        timestamp: DateTime.now(),
      ),
      MistakeModel(
        id: 'extra_2',
        prompt: '24 × 5 = ?',
        userAnswer: '110',
        correctAnswer: '120',
        topicId: 'tables',
        timestamp: DateTime.now(),
      ),
    ]);
    expect(prefs.getInt('recall_queue_session_total'), 15);
    expect(
      NotificationService.formatQueueBadge(
        prefs,
        prefs.getStringList('pending_recall_queue') ?? [],
      ),
      ' [3/15]',
    );

    // Answer all remaining items in queue via Day 1 option taps
    while ((prefs.getStringList('pending_recall_queue') ?? []).isNotEmpty) {
      final head = (prefs.getStringList('pending_recall_queue') ?? []).first.split('|');
      await svc.handleOptionTapAction(
        head[1],
        7010,
        jsonEncode({
          'type': 'recall',
          'formula': head[0],
          'correctAnswer': head[1],
        }),
      );
    }

    // Queue empty -> counters reset cleanly and no duplicate pending IDs >= 10000
    expect(prefs.getStringList('pending_recall_queue') ?? [], isEmpty);
    expect(prefs.getInt('recall_queue_session_total'), 0);
    expect(prefs.getInt('recall_queue_session_solved'), 0);
    expect(fakePendingRequests.every((r) => (r['id'] as int) < 10000), isTrue);
  });

  test('Lifecycle reschedule does not cancel already-visible 7010 or fire duplicate immediate popup', () async {
    final prefs = await SharedPreferences.getInstance();
    final svc = NotificationService();
    final due2MinAgo = DateTime.now().subtract(const Duration(minutes: 2));

    await prefs.setStringList('pending_recall_queue', [
      '170 ÷ 5|34|${due2MinAgo.toIso8601String()}',
    ]);
    await prefs.setString('currently_displayed_recall_formula', '170 ÷ 5');
    await prefs.setString(
      'recall_due_at_170 ÷ 5',
      due2MinAgo.toIso8601String(),
    );

    // Simulate notification 7010 currently visible in Android status bar
    fakeActiveNotifications.add({
      'id': 7010,
      'title': '170 ÷ 5 = ? • Day 1',
      'channelId': 'prepvanta_recall_v2',
    });

    recordedCalls.clear();
    cancelledIds.clear();
    await svc.rescheduleAllPendingMistakeAlarms();

    // Active 7010 must remain untouched and no immediate show() / zonedSchedule() duplicate fires
    expect(cancelledIds.contains(7010), isFalse);
    expect(
      recordedCalls.where((c) => c.id == 7010 && c.method == 'show'),
      isEmpty,
    );
  });

  test('AppStateProvider syncs bg_resolved_formulas, resolveMistake, and clearAllMistakes with recall queue', () async {
    final m1 = MistakeModel(
      id: 'm1',
      prompt: '170 ÷ 5 = ?',
      userAnswer: '24',
      correctAnswer: '34',
      topicId: 'division',
      timestamp: DateTime.now(),
    );
    final m2 = MistakeModel(
      id: 'm2',
      prompt: '136 ÷ 2 = ?',
      userAnswer: '64',
      correctAnswer: '68',
      topicId: 'division',
      timestamp: DateTime.now(),
    );
    final m3 = MistakeModel(
      id: 'm3',
      prompt: '232 ÷ 4 = ?',
      userAnswer: '54',
      correctAnswer: '58',
      topicId: 'division',
      timestamp: DateTime.now(),
    );

    SharedPreferences.setMockInitialValues({
      'mistakes_list': [m1, m2, m3].map((m) => jsonEncode(m.toMap())).toList(),
      'all_mistakes_notebook':
          [m1, m2, m3].map((m) => jsonEncode(m.toMap())).toList(),
      'bg_resolved_formulas': ['170 ÷ 5'],
      'pending_recall_queue': [
        '136 ÷ 2|68|${DateTime.now().add(const Duration(minutes: 40)).toIso8601String()}',
        '232 ÷ 4|58|${DateTime.now().add(const Duration(minutes: 50)).toIso8601String()}',
      ],
      'recall_queue_session_total': 3,
      'recall_queue_session_solved': 1,
    });

    final provider = AppStateProvider();
    await Future.delayed(const Duration(milliseconds: 80));

    final prefs = await SharedPreferences.getInstance();
    // m1 ('170 ÷ 5') was reconciled from bg_resolved_formulas
    expect(provider.mistakes.map((m) => m.id).toList(), ['m2', 'm3']);
    expect(
      provider.allMistakes.firstWhere((m) => m.id == 'm1').isResolved,
      isTrue,
    );
    expect(prefs.getStringList('bg_resolved_formulas'), isNull);

    // Resolving m2 in-app removes '136 ÷ 2' from pending_recall_queue
    await provider.resolveMistake('m2');
    final qAfterResolve = prefs.getStringList('pending_recall_queue') ?? [];
    expect(qAfterResolve.length, 1);
    expect(qAfterResolve.first.startsWith('232 ÷ 4|58'), isTrue);

    // Clearing all mistakes resets pending queue and counters completely
    await provider.clearAllMistakes();
    expect(prefs.getStringList('pending_recall_queue') ?? [], isEmpty);
    expect(prefs.getInt('recall_queue_session_total'), 0);
    expect(prefs.getInt('recall_queue_session_solved'), 0);
    expect(prefs.getString('currently_displayed_recall_formula'), isNull);
  });

  test('Tablet-safe notification styling: question-first title, monochrome icon, no colorized/FLAG_NO_CLEAR, compact Day 2+ buttons', () async {
    expect(
      File('android/app/src/main/res/drawable/ic_stat_prepvanta.xml').existsSync(),
      isTrue,
    );

    final prefs = await SharedPreferences.getInstance();
    final svc = NotificationService();

    // 1. Day 1 recall card
    recordedCalls.clear();
    await svc.scheduleCalculationMistakeReminder(
      prompt: '170 ÷ 5 = ?',
      correctAnswer: '34',
      userAnswer: '24',
      postImmediately: true,
    );

    final day1Call = recordedCalls.lastWhere((c) => c.method == 'show');
    expect(day1Call.title, startsWith('170 ÷ 5 = ?'));
    final day1Spec = Map<dynamic, dynamic>.from(
      day1Call.rawArgs['platformSpecifics'] as Map,
    );
    expect(day1Spec['icon'], 'ic_stat_prepvanta');
    expect(day1Spec['colorized'], isNot(isTrue));
    expect(day1Spec['additionalFlags'], isNull);

    // 2. Day 2+ active retrieval card (stage 4, original mistake > 24h ago)
    fakeActiveNotifications.clear();
    await prefs.setInt('repetition_stage_170 ÷ 5', 4);
    await prefs.setString(
      'recall_original_at_170 ÷ 5',
      DateTime.now().subtract(const Duration(hours: 30)).toIso8601String(),
    );
    await prefs.setString(
      'recall_due_at_170 ÷ 5',
      DateTime.now().add(const Duration(minutes: 20)).toIso8601String(),
    );
    recordedCalls.clear();
    await svc.rescheduleAllPendingMistakeAlarms();

    final day2Call = recordedCalls.lastWhere((c) => c.method == 'zonedSchedule');
    expect(day2Call.id, 7010);
    expect(day2Call.title, startsWith('170 ÷ 5 = ?'));
    expect(day2Call.title, contains('Day 2'));
    final day2Spec = Map<dynamic, dynamic>.from(
      day2Call.rawArgs['platformSpecifics'] as Map,
    );
    expect(day2Spec['icon'], 'ic_stat_prepvanta');
    expect(day2Spec['colorized'], isNot(isTrue));
    expect(day2Spec['additionalFlags'], isNull);
    expect(day2Spec['dismissIsolate'], isNull);
    final actions = (day2Spec['actions'] as List)
        .map((a) => Map<dynamic, dynamic>.from(a as Map)['title'] as String)
        .toList();
    expect(actions, ['Type Answer', 'Snooze 30m', 'Solve in App']);
  });

  test('Loop prevention: concurrent/repeated lifecycle reschedules coalesce, overdue backs off +15m, and forcePost stays single-slot', () async {
    final prefs = await SharedPreferences.getInstance();
    final svc = NotificationService();
    final mistakes13 = build13DivisionMistakes();

    // Enqueue 13 mistakes with overdue dueAt (e.g. from previous day)
    final pastIso = DateTime.now().subtract(const Duration(hours: 2)).toIso8601String();
    await prefs.setStringList(
      'pending_recall_queue',
      mistakes13.map((m) => '${svc.cleanPrompt(m.prompt)}|${m.correctAnswer}').toList(),
    );
    await prefs.setString('recall_due_at_${svc.cleanPrompt(mistakes13.first.prompt)}', pastIso);

    // Fire 3 concurrent + 1 immediate follow-up reschedule calls (simulates app open + lifecycle bounce)
    recordedCalls.clear();
    await Future.wait([
      svc.rescheduleAllPendingMistakeAlarms(),
      svc.rescheduleAllPendingMistakeAlarms(),
      svc.rescheduleAllPendingMistakeAlarms(),
    ]);
    await svc.rescheduleAllPendingMistakeAlarms();

    // At most 1 zonedSchedule call occurred on slot 7010, and zero immediate show() popups fired
    final scheduledCalls = recordedCalls.where((c) => c.method == 'zonedSchedule').toList();
    expect(scheduledCalls.length, 1);
    expect(scheduledCalls.first.id, 7010);
    expect(recordedCalls.where((c) => c.method == 'show'), isEmpty);

    // Overdue dueAt was backed off >= 14 minutes into the future (never +5s)
    final persistedDue = DateTime.tryParse(
      prefs.getString('recall_due_at_${svc.cleanPrompt(mistakes13.first.prompt)}') ?? '',
    );
    expect(persistedDue, isNotNull);
    // Account for quiet hours (22:00-08:00 moves to 08:30 next morning, always >= 14m ahead)
    expect(
      persistedDue!.isAfter(DateTime.now().add(const Duration(minutes: 14))),
      isTrue,
    );

    // forcePostAllPendingMistakesNow must post ONLY 1 single notification onto ID 7010
    recordedCalls.clear();
    final postedCount = await svc.forcePostAllPendingMistakesNow();
    expect(postedCount, 1);
    final forceShows = recordedCalls.where((c) => c.method == 'show').toList();
    expect(forceShows.length, 1);
    expect(forceShows.first.id, 7010);
  });
}
