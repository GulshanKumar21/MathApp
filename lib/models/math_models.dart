import 'dart:convert';

enum TopicType {
  tables,
  squares,
  cubes,
  fractions,
  triples,
  hardMultiplier, // 🔥 Hard-On Pro 2-Digit × 2-Digit Multipliers (17 × 45+)
  addition,
  subtraction,
  division,
  productChauraha, // ✖️ Important Products & Multiplier Crossroads (108, 144, 180, Base 25)
  lcmHcf, // 🎯 LCM & HCF (Fractions, Co-prime Ratios & 4 Remainder Models)
  divisibility, // ⚡ Rule of Divisibility (2–16, 72, 88, 144, Digital Sum)
  numberSystem, // 🔢 Number System (Basic, Series, Unit Digit, Trailing Zeroes)
  squareRootSurds, // 📐 Square Root & Surds (Infinite Radicals, Surds & Perfect Squares)
  trigonometry, // 📐 Trigonometry (Ratios, Triplets, Quadrants, Identities & Maxima)
  percentage, // 📊 Percentage Mastery (17 Types, 333 Verified PYQs)
  profitLoss, // 💰 Profit & Loss Mastery (17 Types, 252 Verified PYQs)
  discount, // 🏷️ Discount & Scheme Mastery (8 Types, 142 Verified PYQs)
  age, // ⏳ Age Problems (4 Types, 57 Verified PYQs)
  average, // ⚖️ Average (11 Types, 151 Verified PYQs)
  boatStream, // 🚤 Boat & Stream (6 Types, 68 Verified PYQs)
  compoundInterest, // 📈 Compound Interest (11 Types, 149 Verified PYQs)
  coordinateGeometry, // 📍 Co-ordinate Geometry (12 Types, 115 Verified PYQs)
  dataInterpretation, // 📊 Data Interpretation (4 Types, 52 Verified PYQs)
  geometry, // 📐 Geometry (11 Types, 173 Verified PYQs)
  linearCircularRace, // 🏃 Linear & Circular Race (2 Types, 50 Verified PYQs)
  mixtureAlligation, // 🧪 Mixture & Alligation (6 Types, 98 Verified PYQs)
  partnership, // 🤝 Partnership (5 Types, 53 Verified PYQs)
  permutationCombination, // 🎲 Permutation & Combination (2 Types, 34 Verified PYQs)
  pipeCistern, // 🚰 Pipe & Cistern (6 Types, 81 Verified PYQs)
  probability, // 🎯 Probability (7 Types, 79 Verified PYQs)
  train, // 🚂 Train (6 Types, 72 Verified PYQs)
  timeSpeedDistance, // ⏱️ Time Speed & Distance (10 Types, 154 Verified PYQs)
  timeAndWork, // ⏳ Time & Work (11 Types, 183 Verified PYQs)
  surdsIndices, // 📐 Surds & Indices (2 Types, 43 Verified PYQs)
  statistics, // 📊 Statistics (8 Types, 86 Verified PYQs)
  simplification, // 🔢 Simplification (7 Types, 83 Verified PYQs)
  simpleInterest, // 💵 Simple Interest (10 Types, 138 Verified PYQs)
  ratioProportion, // ⚖️ Ratio & Proportion (8 Types, 142 Verified PYQs)
  algebra, // 🧮 Algebra (113 Verified SSC CGL 2026 PYQs)
  mensuration, // 📐 Mensuration (2D & 3D, 209 Verified SSC CGL 2026 PYQs)
  custom,
}

enum QuizTimerDifficulty {
  easy,   // Unlimited time (No per-question timer)
  medium, // 10s per question (Auto-skip on timeout)
  hard,   // 5s per question (Auto-skip on timeout)
}

class QuestionModel {
  final String id;
  final String topicId;
  final String prompt;
  final String correctAnswer;
  final List<String> options;
  final String explanation;
  final int difficulty; // 1: Easy, 2: Medium, 3: Hard
  final String? examBadge;
  final String? diagramType;

  QuestionModel({
    required this.id,
    required this.topicId,
    required String prompt,
    required String correctAnswer,
    required List<String> options,
    String explanation = '',
    this.difficulty = 1,
    String? examBadge,
    this.diagramType,
  })  : prompt = formatMathSuperscripts(_cleanPrompt(prompt)),
        correctAnswer = formatMathSuperscripts(correctAnswer),
        options = options.map(formatMathSuperscripts).toList(),
        explanation = formatMathSuperscripts(explanation),
        examBadge = _extractExamBadge(prompt, examBadge);

  /// Converts common mathematical notation shortcuts (e.g. 28², cm², sin² 30°)
  /// into proper unicode mathematical superscripts (28², cm², sin² 30°).
  static String formatMathSuperscripts(String raw) {
    if (raw.isEmpty) return raw;
    var s = raw;

    // Caret powers: 28² -> 28², 10³ -> 10³, x⁴ -> x⁴, ^n -> ⁿ
    s = s.replaceAll(RegExp(r'\^2\b'), '²');
    s = s.replaceAll(RegExp(r'\^3\b'), '³');
    s = s.replaceAll(RegExp(r'\^4\b'), '⁴');
    s = s.replaceAll(RegExp(r'\^n\b'), 'ⁿ');

    // Units: cm² -> cm², m² -> m², cm³ -> cm³, m³ -> m³, km² -> km², mm² -> mm²
    s = s.replaceAll(RegExp(r'\b(cm|m|km|mm)2\b'), r'$1²');
    s = s.replaceAll(RegExp(r'\b(cm|m|km|mm)3\b'), r'$1³');

    // Trig powers: sin² -> sin², cos² -> cos², tan² -> tan², sec² -> sec², cosec² -> cosec², cot² -> cot²
    s = s.replaceAll(RegExp(r'\b(sin|cos|tan|sec|cosec|cot)2\b'), r'$1²');
    s = s.replaceAll(RegExp(r'\b(sin|cos|tan|sec|cosec|cot)3\b'), r'$1³');

    // Parentheses powers: (a + b)2 -> (a + b)², (x + 1/x)2 -> (x + 1/x)²
    s = s.replaceAll(RegExp(r'\)(\s*)2\b'), r')$1²');
    s = s.replaceAll(RegExp(r'\)(\s*)3\b'), r')$1³');

    // Circles & Pi
    s = s.replaceAll(RegExp(r'π\s*r2\b'), 'πr²');
    s = s.replaceAll(RegExp(r'π\s*R2\b'), 'πR²');
    s = s.replaceAll(RegExp(r'π\s*r3\b'), 'πr³');
    s = s.replaceAll(RegExp(r'π\s*R3\b'), 'πR³');

    // Known arithmetic square calculations
    s = s.replaceAll('282 = 784', '28² = 784');
    s = s.replaceAll('122 = 144', '12² = 144');
    s = s.replaceAll('362 = 1296', '36² = 1296');
    s = s.replaceAll('312 = 961', '31² = 961');
    s = s.replaceAll('142 = 196', '14² = 196');
    s = s.replaceAll('152 = 225', '15² = 225');
    s = s.replaceAll('292 = 841', '29² = 841');
    s = s.replaceAll('282 − 616', '28² − 616');
    s = s.replaceAll('103 − 63', '10³ − 6³');
    s = s.replaceAll('103 - 63', '10³ − 6³');
    s = s.replaceAll('Area = d2/2', 'Area = d²/2');
    s = s.replaceAll('Area = d2 / 2', 'Area = d² / 2');
    s = s.replaceAll('d2 = 484', 'd² = 484');
    s = s.replaceAll('d2/2 = 242', 'd²/2 = 242');
    s = s.replaceAll('112 − 2(28)', '11² − 2(28)');
    s = s.replaceAll('72 + 2(18)', '7² + 2(18)');
    s = s.replaceAll('92 + 52', '9² + 5²');
    s = s.replaceAll('6 × 102 = 600', '6 × 10² = 600');
    s = s.replaceAll('202 − 122', '20² − 12²');
    s = s.replaceAll('102 + 242 = 676', '10² + 24² = 676');
    s = s.replaceAll('142 + 482 =', '14² + 48² =');
    s = s.replaceAll('402 + 92 =', '40² + 9² =');
    s = s.replaceAll('02 = a²', '0² = a²');
    s = s.replaceAll('9yd2 =', '9yd² =');
    s = s.replaceAll('d2 + TSA', 'd² + TSA');

    // Variables with power digits
    s = s.replaceAll(RegExp(r'\b([abcxyzpdhklrqsR])2\b'), r'$1²');
    s = s.replaceAll(RegExp(r'\b([abcxyzpdhklrqsR])3\b'), r'$1³');
    s = s.replaceAll(RegExp(r'\b([abcxyzpdhklrqsR])4\b'), r'$1⁴');
    s = s.replaceAll(RegExp(r'\b([αβγθ])2\b'), r'$1²');
    s = s.replaceAll(RegExp(r'\b([αβγθ])3\b'), r'$1³');

    return s;
  }

  static String _cleanPrompt(String raw) {
    var p = raw.trim();

    // 1. Bracketed exam tags at the start:
    // e.g. "[SSC MTS] Evaluate...", "[SSC CGL 2024 Tier-I] Find...", "[RRB NTPC] What is..."
    final bracketReg = RegExp(
      r'^\s*\[\s*(SSC|RRB|MTS|CGL|CHSL|CPO|GD|NTPC|ALP|JE|RPF|UPSC|CDS|NDA|MP|UP|Delhi|Police|Constable|Forest|Group\s*[A-Z0-9]|PYQ|Exam)[^\]]*\]\s*[:\-]?\s*',
      caseSensitive: false,
    );
    p = p.replaceFirst(bracketReg, '');

    // 2. Colon-separated exam tags at the start:
    // e.g. "SSC CGL: If 9-digit...", "RRB NTPC: Find...", "SSC CHSL: What is..."
    final colonReg = RegExp(
      r'^\s*(SSC|RRB|MTS|CGL|CHSL|CPO|GD|NTPC|ALP|JE|RPF|UPSC|CDS|NDA|MP|UP|Delhi|Police|Constable)\b[^\n:\-]{0,40}[:\-]\s*',
      caseSensitive: false,
    );
    p = p.replaceFirst(colonReg, '');

    return p.trim();
  }

  static String? _extractExamBadge(String raw, String? existingBadge) {
    if (existingBadge != null && existingBadge.trim().isNotEmpty) {
      var badge = existingBadge.trim();
      if (badge.startsWith('[') && badge.endsWith(']')) {
        badge = badge.substring(1, badge.length - 1).trim();
      }
      return badge;
    }

    final p = raw.trim();

    // Try bracketed: "[SSC MTS] Evaluate..." -> "SSC MTS"
    final bracketMatch = RegExp(
      r'^\s*\[\s*((?:SSC|RRB|MTS|CGL|CHSL|CPO|GD|NTPC|ALP|JE|RPF|UPSC|CDS|NDA|MP|UP|Delhi|Police|Constable|Forest|Group\s*[A-Z0-9]|PYQ|Exam)[^\]]*)\]',
      caseSensitive: false,
    ).firstMatch(p);
    if (bracketMatch != null) {
      return bracketMatch.group(1)?.trim();
    }

    // Try colon: "SSC CGL: If 9-digit..." -> "SSC CGL"
    final colonMatch = RegExp(
      r'^\s*((?:SSC|RRB|MTS|CGL|CHSL|CPO|GD|NTPC|ALP|JE|RPF|UPSC|CDS|NDA|MP|UP|Delhi|Police|Constable)\b[^\n:\-]{0,40})[:\-]',
      caseSensitive: false,
    ).firstMatch(p);
    if (colonMatch != null) {
      return colonMatch.group(1)?.trim();
    }

    return null;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'topicId': topicId,
      'prompt': prompt,
      'correctAnswer': correctAnswer,
      'options': options,
      'explanation': explanation,
      'difficulty': difficulty,
      'examBadge': examBadge,
      'diagramType': diagramType,
    };
  }

  factory QuestionModel.fromMap(Map<String, dynamic> map) {
    return QuestionModel(
      id: map['id'] ?? '',
      topicId: map['topicId'] ?? '',
      prompt: map['prompt'] ?? '',
      correctAnswer: map['correctAnswer'] ?? '',
      options: List<String>.from(map['options'] ?? []),
      explanation: map['explanation'] ?? '',
      difficulty: map['difficulty'] ?? 1,
      examBadge: map['examBadge'],
      diagramType: map['diagramType'],
    );
  }

  String toJson() => json.encode(toMap());
  factory QuestionModel.fromJson(String source) => QuestionModel.fromMap(json.decode(source));
}

class TopicModel {
  final String id;
  final String title;
  final String subtitle;
  final TopicType type;
  final String iconName;
  final bool isPremium;
  final int totalItems;

  TopicModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.type,
    required this.iconName,
    this.isPremium = false,
    this.totalItems = 50,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'type': type.name,
      'iconName': iconName,
      'isPremium': isPremium,
      'totalItems': totalItems,
    };
  }

  factory TopicModel.fromMap(Map<String, dynamic> map) {
    return TopicModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      subtitle: map['subtitle'] ?? '',
      type: TopicType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => TopicType.tables,
      ),
      iconName: map['iconName'] ?? 'calculate',
      isPremium: map['isPremium'] ?? false,
      totalItems: map['totalItems'] ?? 50,
    );
  }
}

class MistakeModel {
  final String id;
  final String prompt;
  final String userAnswer;
  final String correctAnswer;
  final String topicId;
  final DateTime timestamp;
  final int repetitionStage; // 0=Fresh, 1=1-Hr, 2=4-Hr, 3=4-Hr, 4=Day 2, 5=Day 7, 6=Day 15, 7=Day 30, 8=2-Month, 9=Mastered
  final DateTime? snoozedUntil;
  final bool isResolved;
  final DateTime? resolvedAt;
  final int attemptCount;
  final DateTime? nextDueAt;

  MistakeModel({
    required this.id,
    required this.prompt,
    required this.userAnswer,
    required this.correctAnswer,
    required this.topicId,
    required this.timestamp,
    this.repetitionStage = 0,
    this.snoozedUntil,
    this.isResolved = false,
    this.resolvedAt,
    this.attemptCount = 1,
    this.nextDueAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'prompt': prompt,
      'userAnswer': userAnswer,
      'correctAnswer': correctAnswer,
      'topicId': topicId,
      'timestamp': timestamp.toIso8601String(),
      'repetitionStage': repetitionStage,
      if (snoozedUntil != null) 'snoozedUntil': snoozedUntil!.toIso8601String(),
      'isResolved': isResolved,
      if (resolvedAt != null) 'resolvedAt': resolvedAt!.toIso8601String(),
      'attemptCount': attemptCount,
      if (nextDueAt != null) 'nextDueAt': nextDueAt!.toIso8601String(),
    };
  }

  factory MistakeModel.fromMap(Map<String, dynamic> map) {
    return MistakeModel(
      id: map['id'] ?? '',
      prompt: map['prompt'] ?? '',
      userAnswer: map['userAnswer'] ?? '',
      correctAnswer: map['correctAnswer'] ?? '',
      topicId: map['topicId'] ?? '',
      timestamp: DateTime.tryParse(map['timestamp'] ?? '') ?? DateTime.now(),
      repetitionStage: (map['repetitionStage'] is num) ? (map['repetitionStage'] as num).toInt() : 0,
      snoozedUntil: map['snoozedUntil'] != null ? DateTime.tryParse(map['snoozedUntil'].toString()) : null,
      isResolved: map['isResolved'] == true,
      resolvedAt: map['resolvedAt'] != null ? DateTime.tryParse(map['resolvedAt'].toString()) : null,
      attemptCount: (map['attemptCount'] is num) ? (map['attemptCount'] as num).toInt() : 1,
      nextDueAt: map['nextDueAt'] != null ? DateTime.tryParse(map['nextDueAt'].toString()) : null,
    );
  }

  MistakeModel copyWith({
    String? id,
    String? prompt,
    String? userAnswer,
    String? correctAnswer,
    String? topicId,
    DateTime? timestamp,
    int? repetitionStage,
    DateTime? snoozedUntil,
    bool? isResolved,
    DateTime? resolvedAt,
    int? attemptCount,
    DateTime? nextDueAt,
  }) {
    return MistakeModel(
      id: id ?? this.id,
      prompt: prompt ?? this.prompt,
      userAnswer: userAnswer ?? this.userAnswer,
      correctAnswer: correctAnswer ?? this.correctAnswer,
      topicId: topicId ?? this.topicId,
      timestamp: timestamp ?? this.timestamp,
      repetitionStage: repetitionStage ?? this.repetitionStage,
      snoozedUntil: snoozedUntil ?? this.snoozedUntil,
      isResolved: isResolved ?? this.isResolved,
      resolvedAt: resolvedAt ?? this.resolvedAt,
      attemptCount: attemptCount ?? this.attemptCount,
      nextDueAt: nextDueAt ?? this.nextDueAt,
    );
  }
}

class PracticeResult {
  final int totalQuestions;
  final int correctCount;
  final int wrongCount;
  final double accuracy;
  final double avgTimeSeconds;
  final int score;
  final String topicId;
  final DateTime date;

  PracticeResult({
    required this.totalQuestions,
    required this.correctCount,
    required this.wrongCount,
    required this.accuracy,
    required this.avgTimeSeconds,
    required this.score,
    required this.topicId,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'totalQuestions': totalQuestions,
      'correctCount': correctCount,
      'wrongCount': wrongCount,
      'accuracy': accuracy,
      'avgTimeSeconds': avgTimeSeconds,
      'score': score,
      'topicId': topicId,
      'date': date.toIso8601String(),
    };
  }

  factory PracticeResult.fromMap(Map<String, dynamic> map) {
    return PracticeResult(
      totalQuestions: map['totalQuestions'] ?? 0,
      correctCount: map['correctCount'] ?? 0,
      wrongCount: map['wrongCount'] ?? 0,
      accuracy: (map['accuracy'] ?? 0).toDouble(),
      avgTimeSeconds: (map['avgTimeSeconds'] ?? 0).toDouble(),
      score: map['score'] ?? 0,
      topicId: map['topicId'] ?? '',
      date: DateTime.tryParse(map['date'] ?? '') ?? DateTime.now(),
    );
  }
}

class StudentMistakeAnalyticsModel {
  final String studentUid;
  final String studentName;
  final String studentEmail;
  final int totalMistakes;
  final double accuracy;
  final int totalAttempted;
  final List<MistakeModel> mistakes;
  final DateTime lastActive;

  StudentMistakeAnalyticsModel({
    required this.studentUid,
    required this.studentName,
    required this.studentEmail,
    required this.totalMistakes,
    required this.accuracy,
    required this.totalAttempted,
    required this.mistakes,
    required this.lastActive,
  });

  Map<String, dynamic> toMap() {
    return {
      'studentUid': studentUid,
      'studentName': studentName,
      'studentEmail': studentEmail,
      'totalMistakes': totalMistakes,
      'accuracy': accuracy,
      'totalAttempted': totalAttempted,
      'mistakes': mistakes.map((m) => m.toMap()).toList(),
      'lastActive': lastActive.toIso8601String(),
    };
  }

  factory StudentMistakeAnalyticsModel.fromMap(Map<String, dynamic> map) {
    var rawList = map['mistakes'] as List? ?? [];
    List<MistakeModel> list = rawList.map((item) {
      if (item is Map<String, dynamic>) return MistakeModel.fromMap(item);
      return MistakeModel.fromMap(Map<String, dynamic>.from(item));
    }).toList();

    return StudentMistakeAnalyticsModel(
      studentUid: map['studentUid'] ?? '',
      studentName: map['studentName'] ?? 'Aspirant',
      studentEmail: map['studentEmail'] ?? '',
      totalMistakes: map['totalMistakes'] ?? list.length,
      accuracy: (map['accuracy'] ?? 0.0).toDouble(),
      totalAttempted: map['totalAttempted'] ?? 0,
      mistakes: list,
      lastActive: DateTime.tryParse(map['lastActive'] ?? '') ?? DateTime.now(),
    );
  }
}

class StudyPlanModel {
  final String id;
  final String topicId; // e.g. 'table_17', 'squares', 'cubes', 'fractions'
  final String topicTitle; // e.g. 'Table of 17'
  final DateTime scheduledDate; // Target reminder time tomorrow
  final String sampleQuestion; // e.g. '17 × 7'
  final bool isCompleted;

  StudyPlanModel({
    required this.id,
    required this.topicId,
    required this.topicTitle,
    required this.scheduledDate,
    required this.sampleQuestion,
    this.isCompleted = false,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'topicId': topicId,
        'topicTitle': topicTitle,
        'scheduledDate': scheduledDate.toIso8601String(),
        'sampleQuestion': sampleQuestion,
        'isCompleted': isCompleted,
      };

  factory StudyPlanModel.fromMap(Map<String, dynamic> map) => StudyPlanModel(
        id: map['id'] ?? '',
        topicId: map['topicId'] ?? '',
        topicTitle: map['topicTitle'] ?? '',
        scheduledDate: DateTime.tryParse(map['scheduledDate'] ?? '') ?? DateTime.now().add(const Duration(days: 1)),
        sampleQuestion: map['sampleQuestion'] ?? '',
        isCompleted: map['isCompleted'] ?? false,
      );

  StudyPlanModel copyWith({
    String? id,
    String? topicId,
    String? topicTitle,
    DateTime? scheduledDate,
    String? sampleQuestion,
    bool? isCompleted,
  }) =>
      StudyPlanModel(
        id: id ?? this.id,
        topicId: topicId ?? this.topicId,
        topicTitle: topicTitle ?? this.topicTitle,
        scheduledDate: scheduledDate ?? this.scheduledDate,
        sampleQuestion: sampleQuestion ?? this.sampleQuestion,
        isCompleted: isCompleted ?? this.isCompleted,
      );
}

class LeaderboardEntryModel {
  final String uid;
  final String name;
  final int score;
  final double accuracy;
  final int streak;
  final String targetExam;
  final int questionsSolved;
  final DateTime updatedAt;
  final bool isCurrentUser;

  LeaderboardEntryModel({
    required this.uid,
    required this.name,
    required this.score,
    required this.accuracy,
    this.streak = 0,
    this.targetExam = 'SSC CGL',
    this.questionsSolved = 0,
    required this.updatedAt,
    this.isCurrentUser = false,
  });

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'name': name,
        'score': score,
        'accuracy': accuracy,
        'streak': streak,
        'targetExam': targetExam,
        'questionsSolved': questionsSolved,
        'updatedAt': updatedAt.toIso8601String(),
        'isCurrentUser': isCurrentUser,
      };

  factory LeaderboardEntryModel.fromMap(Map<String, dynamic> map, {String currentUid = ''}) {
    String entryUid = map['uid'] ?? map['studentUid'] ?? '';
    bool isMe = map['isCurrentUser'] == true || (currentUid.isNotEmpty && entryUid == currentUid);
    return LeaderboardEntryModel(
      uid: entryUid,
      name: map['name'] ?? map['userName'] ?? map['studentName'] ?? 'Aspirant',
      score: map['score'] is int
          ? map['score']
          : int.tryParse(map['score']?.toString() ?? '0') ?? 0,
      accuracy: (map['accuracy'] is num)
          ? (map['accuracy'] as num).toDouble()
          : double.tryParse(map['accuracy']?.toString() ?? '0.0') ?? 0.0,
      streak: map['streak'] is int
          ? map['streak']
          : int.tryParse(map['streak']?.toString() ?? '0') ?? 0,
      targetExam: map['targetExam'] ?? map['exam'] ?? 'SSC CGL',
      questionsSolved: map['questionsSolved'] is int
          ? map['questionsSolved']
          : int.tryParse(map['questionsSolved']?.toString() ?? '0') ?? 0,
      updatedAt: DateTime.tryParse(map['updatedAt']?.toString() ?? '') ?? DateTime.now(),
      isCurrentUser: isMe,
    );
  }

  LeaderboardEntryModel copyWith({
    String? uid,
    String? name,
    int? score,
    double? accuracy,
    int? streak,
    String? targetExam,
    int? questionsSolved,
    DateTime? updatedAt,
    bool? isCurrentUser,
  }) {
    return LeaderboardEntryModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      score: score ?? this.score,
      accuracy: accuracy ?? this.accuracy,
      streak: streak ?? this.streak,
      targetExam: targetExam ?? this.targetExam,
      questionsSolved: questionsSolved ?? this.questionsSolved,
      updatedAt: updatedAt ?? this.updatedAt,
      isCurrentUser: isCurrentUser ?? this.isCurrentUser,
    );
  }
}

class RevisionItemModel {
  final String id;
  final String title;
  final String question; // Front / prompt / formula
  final String answer; // Back / result / value
  final String category; // e.g. "Formulas", "Percentages", "Triplets", "Shortcuts", "Custom"
  final String notes; // Extra trick or note
  final bool isMastered;
  final DateTime createdAt;

  RevisionItemModel({
    required this.id,
    required this.title,
    required this.question,
    required this.answer,
    this.category = 'Custom',
    this.notes = '',
    this.isMastered = false,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'question': question,
    'answer': answer,
    'category': category,
    'notes': notes,
    'isMastered': isMastered,
    'createdAt': createdAt.toIso8601String(),
  };

  factory RevisionItemModel.fromMap(Map<String, dynamic> map) {
    return RevisionItemModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      question: map['question'] ?? '',
      answer: map['answer'] ?? '',
      category: map['category'] ?? 'Custom',
      notes: map['notes'] ?? '',
      isMastered: map['isMastered'] == true,
      createdAt: DateTime.tryParse(map['createdAt']?.toString() ?? '') ?? DateTime.now(),
    );
  }

  String toJson() => json.encode(toMap());
  factory RevisionItemModel.fromJson(String source) => RevisionItemModel.fromMap(json.decode(source));

  RevisionItemModel copyWith({
    String? id,
    String? title,
    String? question,
    String? answer,
    String? category,
    String? notes,
    bool? isMastered,
    DateTime? createdAt,
  }) {
    return RevisionItemModel(
      id: id ?? this.id,
      title: title ?? this.title,
      question: question ?? this.question,
      answer: answer ?? this.answer,
      category: category ?? this.category,
      notes: notes ?? this.notes,
      isMastered: isMastered ?? this.isMastered,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

/// Utility for clean mathematical typography and formatting across screens.
class MathTextFormatter {
  static String formatPowers(String text) => QuestionModel.formatMathSuperscripts(text);
}



