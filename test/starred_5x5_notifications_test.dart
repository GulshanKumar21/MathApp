import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:math_speed_practice/models/math_models.dart';
import 'package:math_speed_practice/providers/app_state_provider.dart';
import 'package:math_speed_practice/services/notification_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('1 Starred Table produces 5 slots × 5 distinct small questions (25/day, zero repeats)', () {
    final pool = NotificationService.buildStarredQuestionPoolFromData(
      starredTables: [17],
      starredFormulaIds: const [],
      starredQuestions: const [],
      englishBookmarks: const [],
    );

    expect(pool.length, greaterThanOrEqualTo(25));
    expect(pool.every((q) => q.isSmall), isTrue);

    final slots = NotificationService.planStarredSlotsForCycle(
      pool: pool,
      slotCount: 5,
      startCursor: 0,
    );

    expect(slots.length, 5);
    final allSeenKeys = <String>{};
    for (final slot in slots) {
      expect(slot.length, 5);
      // Every question inside a slot is unique
      expect(slot.map((e) => e.uniqueKey).toSet().length, 5);
      allSeenKeys.addAll(slot.map((e) => e.uniqueKey));
    }
    // All 25 questions across the 5 slots of the day are completely different
    expect(allSeenKeys.length, 25);
  });

  test('Single Starred Question (K = 1) schedules 5 times/day with ONLY 1 question per slot (never 5 duplicates)', () {
    final pool = NotificationService.buildStarredQuestionPoolFromData(
      starredTables: const [],
      starredFormulaIds: const [],
      starredQuestions: [
        {
          'id': 'q_single',
          'prompt': 'In triangle ABC, AB = 5 cm, BC = 12 cm, angle B = 90 deg. Find AC.',
          'correctAnswer': '13 cm',
          'options': ['11 cm', '13 cm', '14 cm', '15 cm'],
          'topicName': 'Triangles',
          'topicId': 'triangles',
        },
      ],
      englishBookmarks: const [],
    );

    expect(pool.length, 1);

    final slots = NotificationService.planStarredSlotsForCycle(
      pool: pool,
      slotCount: 5,
      startCursor: 0,
    );

    expect(slots.length, 5);
    for (final slot in slots) {
      // Crucial rule: ONLY 1 notification at that time slot, NOT 5 duplicates!
      expect(slot.length, 1);
      expect(slot.first.uniqueKey, pool.first.uniqueKey);
    }
  });

  test('3 Starred Questions (K = 3) produce 5 slots × 3 distinct questions (never repeats inside same slot)', () {
    final pool = NotificationService.buildStarredQuestionPoolFromData(
      starredTables: const [],
      starredFormulaIds: const [],
      starredQuestions: [
        {'id': '1', 'prompt': '18²', 'correctAnswer': '324', 'options': ['324', '314', '334'], 'topicName': 'Squares'},
        {'id': '2', 'prompt': '19²', 'correctAnswer': '361', 'options': ['361', '351', '371'], 'topicName': 'Squares'},
        {'id': '3', 'prompt': '21²', 'correctAnswer': '441', 'options': ['441', '431', '451'], 'topicName': 'Squares'},
      ],
      englishBookmarks: const [],
    );

    expect(pool.length, 3);
    expect(pool.every((q) => q.isSmall), isTrue);

    final slots = NotificationService.planStarredSlotsForCycle(
      pool: pool,
      slotCount: 5,
      startCursor: 0,
    );

    expect(slots.length, 5);
    for (final slot in slots) {
      expect(slot.length, 3);
      expect(slot.map((e) => e.uniqueKey).toSet().length, 3);
    }
  });

  test('Small vs Large question classification respects length, diagrams, and newlines', () {
    // Small arithmetic/table question
    expect(
      NotificationService.isSmallStarredQuestionPrompt(
        prompt: '17 × 8 = ?',
        options: ['136', '126', '146', '156'],
        correctAnswer: '136',
      ),
      isTrue,
    );

    // Large SSC CGL word problem (> 75 chars) -> Topic name notification, tap opens app
    expect(
      NotificationService.isSmallStarredQuestionPrompt(
        prompt: 'In the given figure, AD is parallel to BE and CF. If AB = 4 cm, BC = 6 cm and EF = 9 cm, find DE.',
        options: ['4 cm', '5 cm', '6 cm', '7.5 cm'],
        correctAnswer: '6 cm',
      ),
      isFalse,
    );

    // Diagram question -> always Large (must open app to see geometry figure)
    expect(
      NotificationService.isSmallStarredQuestionPrompt(
        prompt: 'Find ∠APB.',
        options: ['80°', '90°', '100°'],
        correctAnswer: '80°',
        diagramType: 'lines_intercept_theorem',
      ),
      isFalse,
    );

    // Bilingual multi-line question -> always Large
    expect(
      NotificationService.isSmallStarredQuestionPrompt(
        prompt: 'Find (a² - b²)\nमान ज्ञात करें',
        options: ['16', '24', '32'],
        correctAnswer: '16',
      ),
      isFalse,
    );
  });

  test('Starred Concept Formula pulls its related questions & classifies geometry questions properly', () {
    final pool = NotificationService.buildStarredQuestionPoolFromData(
      starredTables: const [],
      starredFormulaIds: ['lines_intercept_theorem'],
      starredQuestions: const [],
      englishBookmarks: const [],
    );

    expect(pool.length, 8);
    // All Intercept Theorem questions have a geometry diagram -> classified as Large (show Topic Name)
    expect(pool.every((q) => !q.isSmall), isTrue);
    expect(pool.first.topicName, contains('Lines & Angle'));
  });

  test('computeNextStarredSlots returns 5 distinct chronological slots across day', () {
    final now = DateTime(2026, 11, 29, 19, 15);
    final slots = NotificationService.computeNextStarredSlots(now);

    expect(slots.length, 5);
    // All 5 slot indices 0..4 appear once each
    expect(slots.map((e) => e.key).toSet().length, 5);
    // First upcoming slot after 19:15 is 20:30 today (slot 4)
    expect(slots.first.key, 4);
    expect(slots.first.value, DateTime(2026, 11, 29, 20, 30));
    // Strictly increasing timestamps
    for (int i = 1; i < slots.length; i++) {
      expect(slots[i].value.isAfter(slots[i - 1].value), isTrue);
    }
  });

  test('AppStateProvider toggleStarQuestion persists and removes starred questions', () async {
    final provider = AppStateProvider();
    await Future.delayed(const Duration(milliseconds: 50));

    final q = QuestionModel(
      id: 'q_test_1',
      topicId: 'percentage',
      prompt: 'What is 25% of 160?',
      correctAnswer: '40',
      options: ['30', '40', '50', '60'],
      explanation: '25% = 1/4 of 160 = 40',
    );

    expect(provider.isQuestionStarred(q), isFalse);
    await provider.toggleStarQuestion(q, topicName: 'Percentage');
    expect(provider.isQuestionStarred(q), isTrue);
    expect(provider.starredQuestions.length, 1);

    await provider.toggleStarQuestion(q, topicName: 'Percentage');
    expect(provider.isQuestionStarred(q), isFalse);
    expect(provider.starredQuestions.length, 0);
  });
}
