import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../../models/math_models.dart';
import '../../theme/app_theme.dart';
import '../../providers/app_state_provider.dart';
import '../../data/content_repository.dart';
import '../../services/voice_reciter_helper.dart';
import 'learn_mode_screen.dart';
import '../auth/auth_screen.dart';
import '../../services/notification_service.dart';
import '../../widgets/tactile_numpad.dart';
import '../../widgets/concept_geometry_painter.dart';

class PracticeQuizScreen extends StatefulWidget {
  final TopicModel topic;
  final bool isTimed;
  final double? perQuestionSeconds; // Strict per-question timer (e.g. 2.5s for exams)
  final int questionCount;
  final List<QuestionModel>? customQuestions;
  final List<QuestionModel> Function()? onRegenerateQuestions;
  final bool initialUseNumpad;

  const PracticeQuizScreen({
    super.key,
    required this.topic,
    this.isTimed = true,
    this.perQuestionSeconds,
    this.questionCount = 15,
    this.customQuestions,
    this.onRegenerateQuestions,
    this.initialUseNumpad = false,
  });

  @override
  State<PracticeQuizScreen> createState() => _PracticeQuizScreenState();
}

class _PracticeQuizScreenState extends State<PracticeQuizScreen> {
  late List<QuestionModel> _questions;
  int _currentIndex = 0;
  int _correctCount = 0;
  int _wrongCount = 0;
  String? _selectedAnswer;
  bool _isAnswered = false;

  // 🎙️ Voice Coach / Audio Question Reader
  final FlutterTts _flutterTts = FlutterTts();
  bool _isAutoSpeakEnabled = false;
  bool _isSpeaking = false;

  // ⌨️ Numpad vs 🎯 MCQ Mode Toggle
  bool _useNumpad = false;
  String _typedAnswer = '';

  // ⚡ 50:50 Lifeline & Trick Hints for MCQ
  final Set<String> _eliminatedOptions = {};
  int _fiftyFiftyRemaining = 3;

  Timer? _timer;
  int _secondsElapsed = 0;
  final List<MistakeModel> _sessionMistakes = [];
  bool _hasRecordedSession = false;

  // ⏱️ Pause flag while reading Quick Tip
  bool _isTimerPaused = false;

  // Per-question strict timer (Easy: null, Medium: 10s, Hard: 5s, Exam: 2.5s)
  Timer? _perQuestionTimer;
  late double? _currentPerQuestionSeconds;
  double _questionSecondsLeft = 10.0;

  @override
  void initState() {
    super.initState();
    _useNumpad = widget.initialUseNumpad ||
        (widget.perQuestionSeconds != null && widget.perQuestionSeconds! <= 5.0);
    if (widget.perQuestionSeconds != null) {
      _currentPerQuestionSeconds = widget.perQuestionSeconds;
    } else if (widget.isTimed) {
      _currentPerQuestionSeconds = 10.0;
    } else {
      _currentPerQuestionSeconds = null;
    }

    if (widget.customQuestions != null && widget.customQuestions!.isNotEmpty) {
      _questions = List.from(widget.customQuestions!);
    } else {
      _questions = ContentRepository.generateQuestions(
        widget.topic.type,
        count: widget.questionCount,
      );
    }

    if (widget.isTimed) {
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (mounted && !_isTimerPaused) {
          setState(() {
            _secondsElapsed++;
          });
        }
      });
    }

    if (_currentPerQuestionSeconds != null) {
      _questionSecondsLeft = _currentPerQuestionSeconds!;
      _startPerQuestionTimer();
    }

    _initTts();

    // 🔒 Guest Trial Check: If 3 or more questions already solved, redirect directly to Register
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final state = context.read<AppStateProvider>();
      if (state.isGuestLimitReached) {
        _timer?.cancel();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const AuthScreen(
              initialIsLogin: false,
              isMandatory: true,
            ),
          ),
        );
      }
    });
  }

  void _initTts() {
    _flutterTts.setStartHandler(() {
      if (mounted) setState(() => _isSpeaking = true);
    });
    _flutterTts.setCompletionHandler(() {
      if (mounted) setState(() => _isSpeaking = false);
    });
    _flutterTts.setCancelHandler(() {
      if (mounted) setState(() => _isSpeaking = false);
    });
    _flutterTts.setErrorHandler((_) {
      if (mounted) setState(() => _isSpeaking = false);
    });
  }

  Future<void> _speakCurrentQuestion() async {
    if (!mounted || _questions.isEmpty || _currentIndex >= _questions.length) return;
    try {
      final currentQ = _questions[_currentIndex];
      final state = context.read<AppStateProvider>();
      await _flutterTts.stop();
      if (!mounted) return;
      await VoiceReciterHelper.applyTtsSettings(
        tts: _flutterTts,
        rate: state.ttsSpeechRate,
        pitch: state.ttsPitch,
        language: state.ttsLanguage,
      );

      final spokenText = VoiceReciterHelper.getQuestionSpeechText(
        prompt: currentQ.prompt,
        style: state.ttsRecitalStyle,
      );
      if (mounted) {
        setState(() => _isSpeaking = true);
      }
      await _flutterTts.speak(spokenText);
    } catch (_) {}
  }

  @override
  void dispose() {
    _timer?.cancel();
    _perQuestionTimer?.cancel();
    _flutterTts.stop();
    if (!_hasRecordedSession && _sessionMistakes.isNotEmpty) {
      NotificationService().enqueueSessionMistakesAndTrigger(_sessionMistakes);
    }
    super.dispose();
  }

  void _setTimerDifficulty(double? seconds) {
    setState(() {
      _currentPerQuestionSeconds = seconds;
      _perQuestionTimer?.cancel();
      if (_currentPerQuestionSeconds != null) {
        _questionSecondsLeft = _currentPerQuestionSeconds!;
        if (!_isAnswered) {
          _startPerQuestionTimer();
        }
      }
    });
  }

  void _startPerQuestionTimer() {
    _perQuestionTimer?.cancel();
    if (_currentPerQuestionSeconds == null) return;
    _questionSecondsLeft = _currentPerQuestionSeconds!;
    // 50ms interval for ultra-smooth progress countdown
    _perQuestionTimer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_isAnswered) {
        timer.cancel();
        return;
      }
      if (_isTimerPaused) return;
      setState(() {
        _questionSecondsLeft -= 0.05;
        if (_questionSecondsLeft <= 0.0) {
          _questionSecondsLeft = 0.0;
          timer.cancel();
          _onTimeExpired();
        }
      });
    });
  }

  void _onTimeExpired() {
    if (_isAnswered) return;
    final currentQ = _questions[_currentIndex];
    final appState = context.read<AppStateProvider>();
    appState.triggerHapticFeedback();

    final double totalSec = _currentPerQuestionSeconds ?? 10.0;
    final String limitLabel = '${totalSec.toStringAsFixed(0)}s';

    setState(() {
      _isAnswered = true;
      _wrongCount++;
      _sessionMistakes.add(MistakeModel(
        id: '${currentQ.id}_${DateTime.now().millisecondsSinceEpoch}',
        prompt: currentQ.prompt,
        userAnswer: 'Timed Out (>$limitLabel)',
        correctAnswer: currentQ.correctAnswer,
        topicId: widget.topic.id,
        timestamp: DateTime.now(),
      ));
    });

    if (!appState.isLoggedIn) {
      appState.recordGuestQuestionAnswered();
      if (appState.isGuestLimitReached) {
        _timer?.cancel();
        _perQuestionTimer?.cancel();
        Future.delayed(const Duration(milliseconds: 650), () {
          if (!mounted) return;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => const AuthScreen(
                initialIsLogin: false,
                isMandatory: true,
              ),
            ),
          );
        });
        return;
      }
    }

    Future.delayed(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      if (_currentIndex < _questions.length - 1) {
        setState(() {
          _currentIndex++;
          _selectedAnswer = null;
          _isAnswered = false;
          _typedAnswer = '';
          _eliminatedOptions.clear();
        });
        _startPerQuestionTimer();
        if (_isAutoSpeakEnabled) {
          _speakCurrentQuestion();
        }
      } else {
        _finishSession();
      }
    });
  }

  void _onAnswerSelected(String option) {
    if (_isAnswered) return;
    _perQuestionTimer?.cancel();

    final currentQ = _questions[_currentIndex];
    final bool isCorrect = option == currentQ.correctAnswer;
    final appState = context.read<AppStateProvider>();

    setState(() {
      _selectedAnswer = option;
      _isAnswered = true;
      if (isCorrect) {
        _correctCount++;
      } else {
        _wrongCount++;
        _sessionMistakes.add(MistakeModel(
          id: '${currentQ.id}_${DateTime.now().millisecondsSinceEpoch}',
          prompt: currentQ.prompt,
          userAnswer: option,
          correctAnswer: currentQ.correctAnswer,
          topicId: widget.topic.id,
          timestamp: DateTime.now(),
        ));
      }
    });

    if (isCorrect) {
      appState.checkAndResolveIfMistake(
        prompt: currentQ.prompt,
        answer: option,
      );
    }

    // 🔒 Record question attempt for guest trial check ("3 ya 4 question banaya to direct register page")
    if (!appState.isLoggedIn) {
      appState.recordGuestQuestionAnswered();
      if (appState.isGuestLimitReached) {
        _timer?.cancel();
        _perQuestionTimer?.cancel();
        Future.delayed(const Duration(milliseconds: 650), () {
          if (!mounted) return;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => const AuthScreen(
                initialIsLogin: false,
                isMandatory: true,
              ),
            ),
          );
        });
        return;
      }
    }

    // Auto next after 700ms
    Future.delayed(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      if (_currentIndex < _questions.length - 1) {
        setState(() {
          _currentIndex++;
          _selectedAnswer = null;
          _isAnswered = false;
          _typedAnswer = '';
          _eliminatedOptions.clear();
        });
        _startPerQuestionTimer();
        if (_isAutoSpeakEnabled) {
          _speakCurrentQuestion();
        }
      } else {
        _finishSession();
      }
    });
  }

  void _finishSession() {
    if (!mounted) return;
    _timer?.cancel();
    _perQuestionTimer?.cancel();
    int total = _questions.length;
    double accuracy = total == 0 ? 0 : (_correctCount / total) * 100;
    double avgTime = total == 0 ? 0 : _secondsElapsed / total;
    int score = (_correctCount * 10) - (_wrongCount * 2);
    if (score < 0) score = 0;

    final result = PracticeResult(
      totalQuestions: total,
      correctCount: _correctCount,
      wrongCount: _wrongCount,
      accuracy: accuracy,
      avgTimeSeconds: avgTime,
      score: score,
      topicId: widget.topic.id,
      date: DateTime.now(),
    );

    _hasRecordedSession = true;
    context.read<AppStateProvider>().recordPracticeResult(result, _sessionMistakes);
    _showSummaryDialog(result);
  }

  void _showSummaryDialog(PracticeResult result) {
    bool hasMistakes = _sessionMistakes.isNotEmpty;

    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppTheme.accent.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.emoji_events_rounded, color: AppTheme.accent, size: 36),
              ),
              const SizedBox(height: 14),
              const Text(
                'Practice Complete!',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 4),
              Text(
                'Score: ${result.score} pts',
                style: const TextStyle(fontSize: 16, color: AppTheme.gold, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _statItem('Accuracy', '${result.accuracy.toStringAsFixed(1)}%', AppTheme.accent),
                  _statItem('Correct', '${result.correctCount}', Colors.white),
                  _statItem('Wrong', '${result.wrongCount}', AppTheme.error),
                  _statItem('Avg Time', '${result.avgTimeSeconds.toStringAsFixed(1)}s', AppTheme.primaryLight),
                ],
              ),

              // Smart Mistake Notice & Direct Learn Mode CTA
              if (hasMistakes) ...[
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.error.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.error.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline, color: AppTheme.error, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'You made ${result.wrongCount} mistake(s). Jump to Learn Mode to review these calculations!',
                          style: const TextStyle(fontSize: 12, color: Colors.white70),
                        ),
                      ),
                      TextButton(
                        style: TextButton.styleFrom(foregroundColor: AppTheme.gold),
                        onPressed: () {
                          Navigator.pop(ctx);
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (_) => LearnModeScreen(topic: widget.topic)),
                          );
                        },
                        child: const Text('Learn Now', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: AppTheme.surfaceLight),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        Navigator.pop(ctx);
                        Navigator.pop(context);
                      },
                      child: const Text('Home'),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryLight,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        Navigator.pop(ctx);
                        setState(() {
                          _currentIndex = 0;
                          _correctCount = 0;
                          _wrongCount = 0;
                          _secondsElapsed = 0;
                          _selectedAnswer = null;
                          _isAnswered = false;
                          _typedAnswer = '';
                          _eliminatedOptions.clear();
                          _fiftyFiftyRemaining = 3;
                          _sessionMistakes.clear();
                          if (widget.onRegenerateQuestions != null) {
                            _questions = widget.onRegenerateQuestions!();
                          } else if (widget.customQuestions != null && widget.customQuestions!.isNotEmpty) {
                            final prevFirstPrompt = _questions.isNotEmpty ? _questions.first.prompt : null;
                            List<QuestionModel> reshuffled = List<QuestionModel>.from(widget.customQuestions!)..shuffle();
                            if (reshuffled.length > 1 && prevFirstPrompt != null && reshuffled[0].prompt == prevFirstPrompt) {
                              final swapIdx = 1 + Random().nextInt(reshuffled.length - 1);
                              final temp = reshuffled[0];
                              reshuffled[0] = reshuffled[swapIdx];
                              reshuffled[swapIdx] = temp;
                            }
                            _questions = reshuffled;
                          } else {
                            _questions = ContentRepository.generateQuestions(
                              widget.topic.type,
                              count: widget.questionCount,
                            );
                          }
                          _timer?.cancel();
                          _perQuestionTimer?.cancel();
                          if (widget.isTimed) {
                            _timer = Timer.periodic(const Duration(seconds: 1), (t) {
                              if (mounted) setState(() => _secondsElapsed++);
                            });
                          }
                          if (_currentPerQuestionSeconds != null) {
                            _questionSecondsLeft = _currentPerQuestionSeconds!;
                            _startPerQuestionTimer();
                          }
                        });
                      },
                      child: const Text('Try Again'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _statItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.white54)),
      ],
    );
  }

  Widget _buildPerQuestionCountdownBar() {
    final totalSec = _currentPerQuestionSeconds ?? 10.0;
    final progress = (_questionSecondsLeft / totalSec).clamp(0.0, 1.0);
    final color = progress > 0.45
        ? AppTheme.accent
        : (progress > 0.2 ? Colors.amberAccent : AppTheme.error);

    final String modeLabel = totalSec <= 5.0
        ? '⚡ Hard Speed (5s / Q • Auto-Skip)'
        : (totalSec <= 10.0
            ? '⏱️ Medium Pace (10s / Q • Auto-Skip)'
            : '⚡ Timed Mode (${totalSec.toStringAsFixed(1)}s / Q • Auto-Skip)');

    return Container(
      margin: const EdgeInsets.only(top: 10, bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.5), width: 1.2),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(Icons.bolt_rounded, size: 18, color: color),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        modeLabel,
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: color),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${_questionSecondsLeft.toStringAsFixed(1)}s',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: color,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 5,
              backgroundColor: Colors.white12,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }

  void _onDigitPress(String digit) {
    if (_isAnswered) return;
    context.read<AppStateProvider>().triggerHapticFeedback();
    if (_typedAnswer.length >= 6) return;
    setState(() {
      _typedAnswer += digit;
    });

    final currentQ = _questions[_currentIndex];
    if (_typedAnswer == currentQ.correctAnswer) {
      _onAnswerSelected(_typedAnswer);
    }
  }

  void _onBackspace() {
    if (_isAnswered) return;
    context.read<AppStateProvider>().triggerHapticFeedback();
    if (_typedAnswer.isNotEmpty) {
      setState(() {
        _typedAnswer = _typedAnswer.substring(0, _typedAnswer.length - 1);
      });
    }
  }

  void _onClear() {
    if (_isAnswered) return;
    context.read<AppStateProvider>().triggerHapticFeedback();
    setState(() {
      _typedAnswer = '';
    });
  }

  String? _lookupDiagramForTopic(String? topicId) {
    if (topicId == null) return null;
    final tid = topicId.toLowerCase();
    if (tid.contains('rectangle')) return 'rectangle';
    if (tid.contains('square')) return 'square';
    if (tid.contains('scalene_triangle')) return 'scalene_triangle';
    if (tid.contains('equilateral')) return 'equilateral_triangle';
    if (tid.contains('right_triangle')) return 'right_triangle';
    if (tid.contains('isosceles')) return 'isosceles_triangle';
    if (tid.contains('parallelogram')) return 'parallelogram';
    if (tid.contains('rhombus')) return 'rhombus';
    if (tid.contains('trapezium')) return 'trapezium';
    if (tid.contains('semicircle')) return 'semicircle';
    if (tid.contains('circular_ring')) return 'circular_ring';
    if (tid.contains('sector_segment')) return 'sector_segment';
    if (tid.contains('circle')) return 'circle';
    if (tid.contains('cube') && !tid.contains('cuboid')) return 'cube_3d';
    if (tid.contains('cuboid')) return 'cuboid_3d';
    if (tid.contains('hollow_cylinder')) return 'hollow_cylinder_3d';
    if (tid.contains('cylinder')) return 'cylinder_3d';
    if (tid.contains('cone')) return 'cone_3d';
    if (tid.contains('frustum')) return 'frustum';
    if (tid.contains('hemispherical_bowl')) return 'hemisphere_bowl_3d';
    if (tid.contains('hemisphere')) return 'hemisphere_3d';
    if (tid.contains('hollow_sphere')) return 'spherical_shell_3d';
    if (tid.contains('sphere')) return 'sphere_3d';
    if (tid.contains('prism')) return 'prism_3d';
    if (tid.contains('pyramid')) return 'pyramid_3d';
    if (tid.contains('height_distance')) return 'height_distance';
    return null;
  }

  void _useFiftyFifty() {
    if (_fiftyFiftyRemaining <= 0 || _isAnswered) return;
    final currentQ = _questions[_currentIndex];
    final incorrect = currentQ.options.where((o) => o != currentQ.correctAnswer).toList();
    if (incorrect.length <= 1) return;

    incorrect.shuffle();
    setState(() {
      _fiftyFiftyRemaining--;
      _eliminatedOptions.addAll(incorrect.take(2));
    });
    context.read<AppStateProvider>().triggerHapticFeedback();
  }

  Future<void> _showTrickHintSheet() async {
    final currentQ = _questions[_currentIndex];
    final tipData = _computeQuestionTip(currentQ, widget.topic.type);
    final String title = tipData['title'] ?? 'Quick Tip';
    final String trick = tipData['trick'] ?? 'Break down numbers into friendly parts.';

    if (mounted) {
      setState(() => _isTimerPaused = true);
    }

    try {
      await showModalBottomSheet(
        context: context,
        backgroundColor: AppTheme.surface,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
        builder: (ctx) => Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.accent.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.lightbulb_rounded, color: AppTheme.gold, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(title, style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.amber.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.amber.withValues(alpha: 0.4)),
                    ),
                    child: const Text(
                      '⏸ Paused',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.amberAccent),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceLight.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Problem: ${MathTextFormatter.formatPowers(currentQ.prompt.replaceAll(RegExp(r'^\s*\[[^\]]+\]\s*'), ''))}',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.cyan),
                    ),
                    const SizedBox(height: 8),
                    Text(trick, style: const TextStyle(fontSize: 13.5, color: Colors.white70, height: 1.4)),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryLight,
                  minimumSize: const Size.fromHeight(46),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => Navigator.pop(ctx),
                  child: const Text('Resume Practice', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                ),
              ],
            ),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isTimerPaused = false);
      }
    }
  }

  Map<String, String> _computeQuestionTip(QuestionModel q, TopicType type) {
    final prompt = q.prompt.trim();
    final lowerPrompt = prompt.toLowerCase();

    // 1. Check Fractions / Decimal / Percentage FIRST (Prevents "1/19" being treated as integer division!)
    final isFractionQuestion = type == TopicType.fractions ||
        lowerPrompt.contains('decimal') ||
        lowerPrompt.contains('percent') ||
        prompt.contains('%') ||
        RegExp(r'^\d+\s*/\s*\d+').hasMatch(prompt);

    if (isFractionQuestion) {
      final fracMatch = RegExp(r'(\d+)\s*/\s*(\d+)').firstMatch(prompt);
      if (fracMatch != null) {
        final a = int.tryParse(fracMatch.group(1)!) ?? 1;
        final b = int.tryParse(fracMatch.group(2)!) ?? 1;

        if (lowerPrompt.contains('decimal')) {
          return {
            'title': 'Fraction to Decimal Mental Trick ($a/$b)',
            'trick': '⚡ Bounding & Anchor Method:\n'
                '1. Benchmark Bounds: Compare $b with familiar reference denominators (e.g. 1/20 = 0.050, 1/16 = 0.0625, 1/10 = 0.100, 1/8 = 0.125).\n'
                '2. Estimation: If $b is between 18 and 20, 1/$b lies strictly between 0.050 and 0.056!\n'
                '3. Mental Scale: For $a/$b, compute unit fraction 1/$b and scale mentally by $a.\n'
                '4. Option Elimination: Check the options in that narrow bracket to eliminate wrong choices instantly!',
          };
        } else if (lowerPrompt.contains('percent') || prompt.contains('%')) {
          return {
            'title': 'Fraction to Percentage Shortcut ($a/$b)',
            'trick': '⚡ Base Percentage Anchor Scale:\n'
                '1. Core Anchors: 1/2 = 50%, 1/4 = 25%, 1/5 = 20%, 1/8 = 12.5%, 1/10 = 10%, 1/20 = 5%.\n'
                '2. Denominator Bounding: Gauge where 1/$b falls between known anchor benchmarks.\n'
                '3. Multiply by Numerator: Scale the base percentage by $a ($a × 1/$b × 100%).\n'
                '4. Option Elimination: Rule out options outside your estimated range!',
          };
        }
      }

      return {
        'title': 'Percentage & Fraction Conversion Rule',
        'trick': '⚡ Key Benchmark Families:\n'
            '• 1/2 = 50% | 1/3 = 33.33% | 1/4 = 25% | 1/5 = 20%\n'
            '• 1/6 = 16.67% | 1/7 = 14.28% | 1/8 = 12.5% | 1/9 = 11.11%\n'
            '• 1/11 = 9.09% | 1/12 = 8.33% | 1/16 = 6.25% | 1/20 = 5%\n\n'
            '💡 Bounding Strategy: Compare unfamiliar denominators with the closest benchmark above and below to lock the exact option range!',
      };
    }

    // 2. Check Subtraction (Without giving away the answer!)
    final subMatch = RegExp(r'(\d+)\s*[-−]\s*(\d+)').firstMatch(prompt);
    if (subMatch != null) {
      final a = int.tryParse(subMatch.group(1)!) ?? 0;
      final b = int.tryParse(subMatch.group(2)!) ?? 0;
      if (a > 0 && b > 0) {
        final bLast = b % 10;
        final lastDigit = (a - b + 10) % 10;
        if (bLast >= 6 && b >= 10) {
          final roundB = ((b ~/ 10) + 1) * 10;
          final diff = roundB - b;
          return {
            'title': 'Complement Subtraction Method',
            'trick': '⚡ Round & Compensate Method:\n'
                '1. Round $b up to $roundB (add $diff).\n'
                '2. Subtract the round tens mentally: $a − $roundB.\n'
                '3. Since you subtracted $diff too much, add $diff back to your intermediate result!\n\n'
                '💡 Unit Digit Tip: The last digit must end in $lastDigit. Look at options to eliminate wrong choices!',
          };
        } else if (b >= 10) {
          final tensB = (b ~/ 10) * 10;
          final unitsB = b % 10;
          return {
            'title': 'Left-to-Right Subtraction Rule',
            'trick': '⚡ Place-Value Subtraction:\n'
                '1. First subtract the tens: $a − $tensB.\n'
                '2. Then subtract the remaining units ($unitsB) from that intermediate result.\n\n'
                '💡 Unit Digit Tip: The last digit must end in $lastDigit. Look at options to eliminate wrong choices!',
          };
        } else {
          return {
            'title': 'Distance & Complement Strategy',
            'trick': '⚡ Number Gap Reflex:\n'
                'Think forward from $b: How much must you add to $b to reach $a?\n'
                'Use 10-complements to find the gap instantly without counting backward!',
          };
        }
      }
    }

    // 3. Check Addition (Without giving away the answer!)
    final addMatch = RegExp(r'(\d+)\s*\+\s*(\d+)').firstMatch(prompt);
    if (addMatch != null) {
      final a = int.tryParse(addMatch.group(1)!) ?? 0;
      final b = int.tryParse(addMatch.group(2)!) ?? 0;
      if (a > 0 && b > 0) {
        final lastDigit = (a % 10 + b % 10) % 10;
        if (a >= 10 || b >= 10) {
          final tensA = (a ~/ 10) * 10;
          final unitsA = a % 10;
          final tensB = (b ~/ 10) * 10;
          final unitsB = b % 10;
          return {
            'title': 'Left-to-Right Addition Rule',
            'trick': '⚡ Highest Place Value First:\n'
                '1. Add tens first: $tensA + $tensB.\n'
                '2. Add units next: $unitsA + $unitsB.\n'
                '3. Combine the tens total and units total in your head.\n\n'
                '💡 Unit Digit Tip: The sum must end in $lastDigit. Use this to eliminate impossible options!',
          };
        } else {
          return {
            'title': 'Friendly 10-Pair Reflex',
            'trick': '⚡ Making Tens Strategy:\n'
                'Look for 10-partners. Split one number to complete 10 with the other, then add the remaining part!',
          };
        }
      }
    }

    // 4. Check Integer Division (Strict integer division only, never fraction decimal!)
    final hasDivSymbol = prompt.contains('÷');
    final divMatch = RegExp(r'(\d+)\s*[÷/]\s*(\d+)').firstMatch(prompt);
    if (divMatch != null) {
      final a = int.tryParse(divMatch.group(1)!) ?? 0;
      final b = int.tryParse(divMatch.group(2)!) ?? 0;
      if (a > 0 && b > 0 && (a >= b || hasDivSymbol || type == TopicType.division)) {
        return {
          'title': 'Reverse Table & Splitting Rule',
          'trick': '⚡ Mental Division Strategy:\n'
              '1. Reverse Table Reflex: What number multiplied by $b gets closest to $a?\n'
              '2. Split $a into friendly, recognizable multiples of $b.\n\n'
              '💡 Unit Digit Hint: If the division is exact, think: What digit × ${b % 10} ends in ${a % 10}? Use this to immediately spot the correct option!',
        };
      }
    }

    // 5. Check Multiplication (Without giving away the answer!)
    final mulMatch = RegExp(r'(\d+)\s*[×*x]\s*(\d+)').firstMatch(prompt);
    if (mulMatch != null) {
      final a = int.tryParse(mulMatch.group(1)!) ?? 0;
      final b = int.tryParse(mulMatch.group(2)!) ?? 0;
      if (a > 0 && b > 0) {
        final lastDigit = (a * b) % 10;
        if (a == b) {
          final endsIn5 = a % 10 == 5;
          return {
            'title': 'Square Shortcut ($a²)',
            'trick': '⚡ Mental Squaring Rules:\n'
                '${endsIn5 ? "• Ending in 5: Multiply tens by (tens + 1) and append 25 (e.g. 45²: 4 × 5 = 20 | 25 ➔ 2025).\n" : ""}'
                '• Near 50: Use (25 ± diff) in hundreds + (diff²).\n'
                '• Near 100: Use (Number ± diff) in hundreds + (diff²).\n\n'
                '💡 Unit Digit Check: The square of $a must end in $lastDigit. Eliminate options ending differently!',
          };
        } else if (b == 5 || a == 5) {
          final other = b == 5 ? a : b;
          return {
            'title': 'Multiply by 5 Shortcut',
            'trick': '⚡ Half & Ten Rule:\n'
                '1. Divide $other by 2.\n'
                '2. Multiply that result by 10 (or append a 0 if whole).\n\n'
                '💡 If $other is odd: ($other − 1) ÷ 2, then append 5 at the end!',
          };
        } else {
          final tensB = (b ~/ 10) * 10;
          final unitsB = b % 10;
          return {
            'title': 'Vedic Distribution Shortcut',
            'trick': '⚡ Left-to-Right Mental Multiplication:\n'
                '1. Split $b into tens and units ($tensB + $unitsB).\n'
                '2. Multiply $a × $tensB in your mind.\n'
                '3. Multiply $a × $unitsB.\n'
                '4. Combine both parts together.\n\n'
                '💡 Unit Digit Check: ${(a % 10)} × ${(b % 10)} ends in $lastDigit. Check option endings to eliminate wrong choices!',
          };
        }
      }
    }

    // 6. Comprehensive Topic-Specific Formulas & Hacks (Never spoils answers!)
    switch (type) {
      case TopicType.tables:
        return {
          'title': 'Multiplication Table Reflex',
          'trick': '⚡ Table Mental Hacks:\n'
              '• Break down multipliers into friendly factors (e.g. 18 × 7 = 9 × 14 or 20 × 7 − 14).\n'
              '• Unit digit check: Multiply last digits to eliminate 2-3 incorrect options instantly!',
        };
      case TopicType.squares:
        return {
          'title': 'Square Shortcut Rules',
          'trick': '⚡ High-Speed Squaring Hacks:\n'
              '• Ending in 5: Tens × (Tens + 1) suffixed with 25 (e.g. 65²: 6×7=42 ➔ 4225).\n'
              '• Base 50: For (50 ± x)², use (25 ± x) | x² (e.g. 54² = 25+4 | 16 ➔ 2916).\n'
              '• Base 100: For (100 ± x)², use (100 ± 2x) | x².\n'
              '💡 Unit Digit Rule: Perfect squares never end in 2, 3, 7, or 8! Use this to eliminate wrong options instantly.',
        };
      case TopicType.cubes:
        return {
          'title': 'Cube & Cube Root Hacks',
          'trick': '⚡ Unit Digit Mappings (Unique 1-to-1):\n'
              '• 2 ↔ 8 and 3 ↔ 7 swap unit digits!\n'
              '• 0, 1, 4, 5, 6, 9 keep the exact same unit digit.\n'
              '💡 Magnitude Estimation: Check between reference tens cubes (10³=1,000; 20³=8,000; 30³=27,000; 40³=64,000) to lock the tens digit immediately.',
        };
      case TopicType.fractions:
        return {
          'title': 'Percentage & Fraction Conversion Rule',
          'trick': '⚡ Base Conversion Anchors:\n'
              '• 1/2 = 50% | 1/3 = 33.33% | 1/4 = 25% | 1/5 = 20%\n'
              '• 1/6 = 16.67% | 1/7 = 14.28% | 1/8 = 12.5% | 1/9 = 11.11%\n'
              '• 1/11 = 9.09% | 1/12 = 8.33% | 1/16 = 6.25% | 1/20 = 5%\n'
              '💡 Bounding Trick: If denominator is uncommon, bracket it between the closest known fractions above and below!',
        };
      case TopicType.triples:
        return {
          'title': 'Pythagorean Triplets Hack',
          'trick': '⚡ Must-Memorize Primitive Triplets:\n'
              '• (3, 4, 5), (5, 12, 13), (7, 24, 25), (8, 15, 17)\n'
              '• (9, 40, 41), (11, 60, 61), (12, 35, 37), (20, 21, 29)\n'
              '💡 Scaled Multiples: Any multiple (3k, 4k, 5k) is also a valid right triangle triplet!',
        };
      case TopicType.hardMultiplier:
        return {
          'title': '2-Digit × 2-Digit Vedic Multiplier',
          'trick': '⚡ Vertically & Crosswise (Urdhva Tiryagbhyam):\n'
              '1. Multiply units × units (gives last digit).\n'
              '2. Cross-multiply and add (tens × units + units × tens).\n'
              '3. Multiply tens × tens.\n'
              '💡 Unit Digit Elimination: Check last digit first to eliminate 2-3 options in 3 seconds!',
        };
      case TopicType.productChauraha:
        return {
          'title': 'Product Crossroads (Chauraha) Shortcuts',
          'trick': '⚡ Junction Number Factorizations:\n'
              '• 108 = 12 × 9 = 27 × 4 = 36 × 3\n'
              '• 144 = 12 × 12 = 16 × 9 = 18 × 8 = 24 × 6\n'
              '• 180 = 15 × 12 = 18 × 10 = 20 × 9 = 36 × 5\n'
              '• 216 = 6³ = 24 × 9 = 36 × 6 = 27 × 8\n'
              '💡 Regroup multipliers to hit these benchmark junction products!',
        };
      case TopicType.lcmHcf:
        return {
          'title': 'LCM & HCF Exam Shortcuts',
          'trick': '⚡ Key Exam Formulas:\n'
              '• First Number × Second Number = LCM × HCF.\n'
              '• Fractions: LCM = LCM(Numerators) / HCF(Denominators).\n'
              '• Fractions: HCF = HCF(Numerators) / LCM(Denominators).\n'
              '• HCF Difference Property: HCF always divides the difference between the numbers.\n'
              '💡 Option Check: HCF must divide each number completely!',
        };
      case TopicType.divisibility:
        return {
          'title': 'Divisibility Test Hacks',
          'trick': '⚡ Composite Divisibility Rules:\n'
              '• 72 = 8 × 9 (Last 3 digits divisible by 8; digital sum divisible by 9).\n'
              '• 88 = 8 × 11 (Last 3 digits for 8; alternating sum for 11).\n'
              '• 99 = 9 × 11 (Digital sum for 9; alternating sum for 11).\n'
              '💡 Digital Sum Trick: Cast out all 9s or combinations summing to 9 to test divisibility by 9 instantly.',
        };
      case TopicType.numberSystem:
        return {
          'title': 'Number System Exam Shortcuts',
          'trick': '⚡ Unit Digit & Trailing Zeroes Rules:\n'
              '• Cyclicity of (2, 3, 7, 8) is 4: Divide power by 4, use remainder as new power (if rem = 0, power is 4).\n'
              '• Cyclicity of (4, 9) is 2: Odd power retains digit; even power gives 6 (for 4) or 1 (for 9).\n'
              '• Trailing Zeroes in n!: Count multiples of 5: ⌊n/5⌋ + ⌊n/25⌋ + ⌊n/125⌋.\n'
              '• Sum of first n natural numbers = n(n + 1)/2.',
        };
      case TopicType.squareRootSurds:
        return {
          'title': 'Surds & Radicals Shortcuts',
          'trick': '⚡ Infinite Series & Conjugate Rules:\n'
              '• √(a + 2√b): Find x, y such that x + y = a and xy = b. Root is (√x + √y).\n'
              '• √(x√(x√(x... ∞))) = x.\n'
              '• √(x + √(x + √(x... ∞))): Factor x = n(n + 1). Result is (n + 1) for (+), n for (−).\n'
              '💡 Conjugate Multiplication: Multiply top & bottom by (√a ∓ √b) to clear irrational denominators.',
        };
      case TopicType.trigonometry:
        return {
          'title': 'Trigonometry Value & Triplet Shortcuts',
          'trick': '⚡ Key Exam Hacks:\n'
              '• Value Substitution: For identities, substitute θ = 45° (or 0°/90° if defined) to check options in seconds!\n'
              '• Complementary Pairs: If A + B = 90°, then sin A = cos B, tan A · tan B = 1, sin²A + sin²B = 1.\n'
              '• Triplets in Trig: Convert sin, cos, tan to P/H, B/H, P/B using (3, 4, 5), (5, 12, 13), etc.\n'
              '• Max/Min: a sin θ + b cos θ max is +√(a² + b²), min is −√(a² + b²).',
        };
      case TopicType.percentage:
        return {
          'title': 'Percentage Exam Shortcuts',
          'trick': '⚡ Net Change & Multipliers:\n'
              '• Successive Change: Net % = a + b + (ab / 100)%.\n'
              '• Product Constancy: If price increases by 1/x, consumption decreases by 1/(x + 1) to keep expenditure unchanged.\n'
              '• Multiplier: x% increase means multiply by (1 + x/100); x% decrease means multiply by (1 − x/100).\n'
              '💡 Convert percentages to simplest fractions for 3x faster calculations!',
        };
      case TopicType.profitLoss:
        return {
          'title': 'Profit & Loss Exam Shortcuts',
          'trick': '⚡ Ratio & Equating Method:\n'
              '• Profit % = (Profit / CP) × 100; Loss % = (Loss / CP) × 100.\n'
              '• Dishonest Dealer: Profit % = (Error / (True Weight − Error)) × 100%.\n'
              '• Identical SP Rule: When two items sell at same SP, one at x% profit and one at x% loss, overall is ALWAYS a loss of (x / 10)²%.\n'
              '💡 Form the CP : SP ratio directly from the given profit/loss percentage.',
        };
      case TopicType.discount:
        return {
          'title': 'Discount & Schemes Exam Shortcuts',
          'trick': '⚡ Successive Discounts & Free Offers:\n'
              '• Equivalent Discount: d1 + d2 − (d1 × d2 / 100)%.\n'
              '• "Buy x Get y Free": Discount % = [y / (x + y)] × 100%.\n'
              '• MP to CP Bridge: MP / CP = (100 + Profit%) / (100 − Discount%).\n'
              '💡 Use the MP : SP : CP continuous ratio to avoid solving long equations!',
        };
      case TopicType.simpleInterest:
        return {
          'title': 'Simple Interest Shortcuts',
          'trick': '⚡ Rate & Time Proportions:\n'
              '• SI = (P × R × T) / 100. SI earned is identical every year.\n'
              '• If a sum becomes n times in T years: R × T = (n − 1) × 100.\n'
              '• When Principal is constant: SI is directly proportional to (R × T).\n'
              '💡 Compare interest ratios directly to skip finding the principal!',
        };
      case TopicType.compoundInterest:
        return {
          'title': 'Compound Interest Shortcuts',
          'trick': '⚡ Tree Method & Difference Formulas:\n'
              '• 2-Year Difference (CI − SI) = P × (R / 100)².\n'
              '• 3-Year Difference (CI − SI) = P × (R / 100)² × (3 + R / 100).\n'
              '• Effective 2-Year Rate: 2R + (R² / 100)% (e.g. 10% ➔ 21%, 5% ➔ 10.25%).\n'
              '💡 Use Pascal Tree ratios: 2:1 for 2 years; 3:3:1 for 3 years.',
        };
      case TopicType.timeAndWork:
        return {
          'title': 'Time & Work LCM Method',
          'trick': '⚡ LCM Total Work Framework:\n'
              '1. Total Work = LCM of individual times.\n'
              '2. Efficiency (Rate) = Total Work ÷ Time taken.\n'
              '3. Combined Time = Work ÷ (Sum of Efficiencies).\n'
              '• Formula: (M1 × D1 × H1) / W1 = (M2 × D2 × H2) / W2.\n'
              '💡 Keep work in LCM units to avoid painful fractions!',
        };
      case TopicType.pipeCistern:
        return {
          'title': 'Pipe & Cistern Efficiency Rule',
          'trick': '⚡ LCM Capacity Method:\n'
              '1. Capacity of Tank = LCM of all pipe timings.\n'
              '2. Inflow Pipe = Positive Efficiency (+).\n'
              '3. Leak / Drain Pipe = Negative Efficiency (−).\n'
              '4. Net Time = Capacity ÷ Net Efficiency.\n'
              '💡 If tank is half full or emptied, scale total work units accordingly.',
        };
      case TopicType.timeSpeedDistance:
        return {
          'title': 'Time, Speed & Distance Hacks',
          'trick': '⚡ Speed Conversion & Proportion:\n'
              '• km/h to m/s: Multiply by 5/18 | m/s to km/h: Multiply by 18/5.\n'
              '• Average Speed (equal distances) = 2xy / (x + y).\n'
              '• Constant Distance: Speed is inversely proportional to Time (S1/S2 = T2/T1).\n'
              '• Constant Time: Distance is directly proportional to Speed (D1/D2 = S1/S2).',
        };
      case TopicType.train:
        return {
          'title': 'Train Problems Shortcuts',
          'trick': '⚡ Relative Speed & Length Rules:\n'
              '• Passing Pole/Person: Distance = Length of Train.\n'
              '• Passing Platform/Bridge: Distance = Length of Train + Length of Platform.\n'
              '• Opposite Direction: Relative Speed = S1 + S2.\n'
              '• Same Direction: Relative Speed = |S1 − S2|.\n'
              '💡 Always convert speed to m/s when lengths are given in metres!',
        };
      case TopicType.boatStream:
        return {
          'title': 'Boat & Stream Speed Formulas',
          'trick': '⚡ Downstream & Upstream Equations:\n'
              '• Downstream Speed (D) = Speed in Still Water (u) + Stream Speed (v).\n'
              '• Upstream Speed (U) = Speed in Still Water (u) − Stream Speed (v).\n'
              '• Boat Speed in Still Water (u) = (D + U) / 2.\n'
              '• Stream Speed (v) = (D − U) / 2.\n'
              '💡 If ratio of time is given: u / v = (T_up + T_down) / (T_up − T_down).',
        };
      case TopicType.average:
        return {
          'title': 'Deviation Method for Average',
          'trick': '⚡ Net Deviation = 0 Strategy:\n'
              '1. Choose an easy assumed average near the middle of values.\n'
              '2. Calculate difference (+ or −) for each value from the assumed average.\n'
              '3. True Average = Assumed Average + (Sum of Deviations ÷ Total Numbers).\n'
              '💡 In/Out replacement: New Value = Old Value + (Change in Avg × Total Members).',
        };
      case TopicType.age:
        return {
          'title': 'Age Problems Ratio Shortcut',
          'trick': '⚡ Difference Invariance Principle:\n'
              '• The difference between two persons\' ages NEVER changes with time!\n'
              '• If age ratios at two times are given, multiply ratios so the difference between units is equal.\n'
              '• 1 unit of ratio difference = actual years passed.\n'
              '💡 Check options: Verify which option satisfies both past and future ratios!',
        };
      case TopicType.ratioProportion:
        return {
          'title': 'Ratio & Proportion Shortcuts',
          'trick': '⚡ Essential Proportions & Cross Method:\n'
              '• Mean Proportional of a and b = √(ab).\n'
              '• Third Proportional to a and b = b² / a.\n'
              '• Fourth Proportional to a, b, c = (b × c) / a.\n'
              '• Combining A:B and B:C: Make the common term B equal by multiplying across.',
        };
      case TopicType.partnership:
        return {
          'title': 'Partnership Profit Sharing Rule',
          'trick': '⚡ Investment × Time Framework:\n'
              '• Profit Ratio = (Capital 1 × Time 1) : (Capital 2 × Time 2) : (Capital 3 × Time 3).\n'
              '• If investment changes during the year, calculate monthly product sum (Capital × Months).\n'
              '• Active Partner: Deduct managing salary first, then divide remaining profit in capital ratio.',
        };
      case TopicType.mixtureAlligation:
        return {
          'title': 'Rule of Alligation Shortcut',
          'trick': '⚡ Cross-Alligation Diagram:\n'
              '  (Cheaper)          (Dearer)\n'
              '           \\        /\n'
              '             (Mean)\n'
              '           /        \\\n'
              ' (Dearer − Mean) : (Mean − Cheaper)\n'
              '• Result gives the Ratio of Quantities!\n'
              '• Repeated Replacement: Remaining Pure Liquid = Initial × (1 − x/C)ⁿ.',
        };
      case TopicType.geometry:
        return {
          'title': 'Geometry Essential Theorems',
          'trick': '⚡ High-Yield Exam Theorems:\n'
              '• Similar Triangles: Side ratio a:b ➔ Perimeter ratio a:b ➔ Area ratio a²:b².\n'
              '• Angle Bisector Theorem: AB / AC = BD / CD.\n'
              '• Circle Tangent-Secant: PT² = PA × PB.\n'
              '• Direct Common Tangent = √(d² − (r1 − r2)²).\n'
              '• Transverse Common Tangent = √(d² − (r1 + r2)²).',
        };
      case TopicType.coordinateGeometry:
        return {
          'title': 'Coordinate Geometry Formulas',
          'trick': '⚡ Key Coordinate Formulas:\n'
              '• Distance = √((x2 − x1)² + (y2 − y1)²).\n'
              '• Section Formula (internal m:n): ((mx2+nx1)/(m+n), (my2+ny1)/(m+n)).\n'
              '• Slope m = (y2 − y1) / (x2 − x1). Perpendicular lines have m1 × m² = −1.\n'
              '• Area of Triangle = ½ |x1(y2 − y3) + x2(y3 − y1) + x3(y1 − y2)|.',
        };
      case TopicType.linearCircularRace:
        return {
          'title': 'Race & Track Shortcuts',
          'trick': '⚡ Linear & Circular Race Rules:\n'
              '• "A beats B by x metres": When A reaches finish (D), B is at (D − x).\n'
              '• "A beats B by t seconds": B takes t more seconds to reach the finish.\n'
              '• Circular Track: First meeting time = Track Length ÷ Relative Speed.\n'
              '• First meeting at start point = LCM of individual times around the track.',
        };
      case TopicType.permutationCombination:
        return {
          'title': 'Permutations & Combinations Hacks',
          'trick': '⚡ Arrangement vs Selection:\n'
              '• Selection (Order does not matter): nCr = n! / (r! × (n − r)!).\n'
              '• Arrangement (Order matters): nPr = n! / (n − r)!.\n'
              '• Items together: Tie items into 1 block, arrange within the block, then arrange all blocks.\n'
              '• Circular arrangement of n items = (n − 1)!.',
        };
      case TopicType.probability:
        return {
          'title': 'Probability Exam Shortcuts',
          'trick': '⚡ P(Event) = Favourable Outcomes / Total Outcomes:\n'
              '• Complement Rule: P(At least one) = 1 − P(None).\n'
              '• Independent Events: P(A and B) = P(A) × P(B).\n'
              '• Mutually Exclusive: P(A or B) = P(A) + P(B).\n'
              '💡 Calculate the easier complement when facing "at least one" problems!',
        };
      case TopicType.statistics:
        return {
          'title': 'Statistics Empirical Formulas',
          'trick': '⚡ Central Tendency & Dispersion Rules:\n'
              '• Empirical Relationship: Mode = 3 × Median − 2 × Mean.\n'
              '• Variance = (Standard Deviation)².\n'
              '• Coefficient of Variation = (SD / Mean) × 100%.\n'
              '• Shift vs Scale: Adding a constant changes Mean/Median/Mode by that constant, but SD remains unchanged! Multiplying scales SD by |k|.',
        };
      case TopicType.simplification:
        return {
          'title': 'VBODMAS & Simplification Hacks',
          'trick': '⚡ Order of Operations Hierarchy:\n'
              '1. Vinculum (Bar line: a̅−̅b)\n'
              '2. Brackets: (), {}, [] (Innermost first)\n'
              '3. Of (Multiplication with precedence over ÷)\n'
              '4. Division & Multiplication (Left to right)\n'
              '5. Addition & Subtraction (Left to right)\n'
              '💡 Digital Root: Sum digits of LHS and options to verify answers without lengthy calculations!',
        };
      case TopicType.surdsIndices:
        return {
          'title': 'Laws of Indices & Surds',
          'trick': '⚡ Exponent Rules:\n'
              '• aᵐ × aⁿ = aᵐ⁺ⁿ | aᵐ ÷ aⁿ = aᵐ⁻ⁿ | (aᵐ)ⁿ = aᵐⁿ.\n'
              '• a⁰ = 1 | a⁻ⁿ = 1 / aⁿ | a^(p/q) = ᑫ√(aᵖ).\n'
              '• Comparing Surds: Make all root orders equal by taking the LCM of the root indices!',
        };
      case TopicType.dataInterpretation:
        return {
          'title': 'Data Interpretation Speed Hacks',
          'trick': '⚡ DI Calculation Accelerators:\n'
              '• Rounding & Estimation: Round figures to 2 significant digits to quickly compare bar/pie slices.\n'
              '• Pie Chart Conversion: 100% = 360° ➔ 1% = 3.6° | 10% = 36°.\n'
              '• Percentage Growth: (Final − Initial) / Initial × 100%. Check denominator first to eliminate choices.',
        };
      case TopicType.algebra:
        return {
          'title': 'Algebraic Identities & Shortcut Hacks',
          'trick': '⚡ Master Identities & Shortcuts:\n'
              '• (a+b)² − (a−b)² = 4ab | (a+b)² + (a−b)² = 2(a² + b²).\n'
              '• If x + 1/x = k: x² + 1/x² = k² − 2, x³ + 1/x³ = k³ − 3k.\n'
              '• If a + b + c = 0, then a³ + b³ + c³ = 3abc.\n'
              '💡 Option Elimination: Try substituting small values (e.g. x = 1 or a = 1, b = 1) to eliminate 3 wrong choices in 5 seconds!',
        };
      case TopicType.mensuration:
        return {
          'title': 'Mensuration 2D & 3D Speed Hacks',
          'trick': '⚡ Geometric Formulas & Multipliers:\n'
              '• In formulas with π (22/7), the answer is almost always a multiple of 11 (except when r or h has 7 in denominator)!\n'
              '• Volume of Cone = ⅓ × Volume of Cylinder with same r, h.\n'
              '• Sphere Volume = ⁴⁄₃πr³ | Hemisphere CSA = 2πr² | TSA = 3πr².\n'
              '💡 11-Divisibility Check: Sum of odd place digits − sum of even place digits is 0 or multiple of 11!',
        };
      case TopicType.addition:
      case TopicType.subtraction:
      case TopicType.division:
      case TopicType.custom:
        return {
          'title': 'Mental Math Strategy & Estimation',
          'trick': '⚡ Mental Math Strategy:\n'
              '1. Break down complex numbers into friendly place values (tens and units).\n'
              '2. Check unit digits: The last digit often eliminates 2–3 options immediately.\n'
              '3. Use boundary estimation to filter out impossible answers before calculating!',
        };
    }
  }

  Widget _buildQuickTipButton() {
    return InkWell(
      onTap: _showTrickHintSheet,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AppTheme.cyan.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.cyan.withValues(alpha: 0.5)),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lightbulb_outline_rounded, size: 15, color: AppTheme.cyan),
            SizedBox(width: 4),
            Text(
              'Quick Tip',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.bold,
                color: AppTheme.cyan,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.topic.title)),
        body: const Center(child: Text('No questions available')),
      );
    }

    final currentQ = _questions[_currentIndex];
    final state = context.watch<AppStateProvider>();
    final isCalc = state.numpadStyle == 'calculator';

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.topic.title),
        actions: [
          // Mode Switcher: MCQ vs Numpad
          GestureDetector(
            onTap: () {
              setState(() {
                _useNumpad = !_useNumpad;
                _typedAnswer = '';
              });
            },
            child: Container(
              margin: const EdgeInsets.only(right: 6),
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: _useNumpad
                    ? const Color(0xFF8B5CF6).withValues(alpha: 0.25)
                    : AppTheme.surfaceLight.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: _useNumpad ? const Color(0xFF8B5CF6) : Colors.white24,
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _useNumpad ? Icons.dialpad_rounded : Icons.checklist_rtl_rounded,
                    size: 14,
                    color: _useNumpad ? const Color(0xFFA78BFA) : Colors.white70,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _useNumpad ? 'Keypad' : 'MCQ',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: _useNumpad ? const Color(0xFFA78BFA) : Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Timer Mode Selector Pill
          // Timer Mode Selector Pill
          PopupMenuButton<String>(
            tooltip: 'Timer Mode',
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            color: AppTheme.surfaceElevated,
            icon: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: _currentPerQuestionSeconds == null
                    ? const Color(0xFF10B981).withValues(alpha: 0.2)
                    : (_currentPerQuestionSeconds == 5.0
                        ? AppTheme.error.withValues(alpha: 0.2)
                        : AppTheme.accent.withValues(alpha: 0.2)),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: _currentPerQuestionSeconds == null
                      ? const Color(0xFF10B981).withValues(alpha: 0.6)
                      : (_currentPerQuestionSeconds == 5.0
                          ? AppTheme.error
                          : AppTheme.accent),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _currentPerQuestionSeconds == null
                        ? Icons.spa_rounded
                        : (_currentPerQuestionSeconds == 5.0
                            ? Icons.flash_on_rounded
                            : Icons.timer_outlined),
                    size: 14,
                    color: _currentPerQuestionSeconds == null
                        ? const Color(0xFF10B981)
                        : (_currentPerQuestionSeconds == 5.0
                            ? AppTheme.error
                            : AppTheme.accent),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _currentPerQuestionSeconds == null
                        ? 'Easy'
                        : (_currentPerQuestionSeconds == 5.0 ? 'Hard (5s)' : 'Med (10s)'),
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: _currentPerQuestionSeconds == null
                          ? const Color(0xFF10B981)
                          : (_currentPerQuestionSeconds == 5.0
                              ? AppTheme.error
                              : AppTheme.accent),
                    ),
                  ),
                ],
              ),
            ),
            onSelected: (val) {
              try {
                HapticFeedback.selectionClick();
              } catch (_) {}
              if (val == 'easy') {
                _setTimerDifficulty(null);
                ScaffoldMessenger.of(context).clearSnackBars();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Row(
                      children: [
                        Icon(Icons.spa_rounded, color: Color(0xFF10B981), size: 18),
                        SizedBox(width: 8),
                        Text('Easy Mode: Unlimited Time (No Timer)'),
                      ],
                    ),
                    duration: const Duration(milliseconds: 1400),
                    backgroundColor: const Color(0xFF13192B),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                );
              } else if (val == 'hard') {
                _setTimerDifficulty(5.0);
                ScaffoldMessenger.of(context).clearSnackBars();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Row(
                      children: [
                        Icon(Icons.flash_on_rounded, color: AppTheme.error, size: 18),
                        SizedBox(width: 8),
                        Text('Hard Speed: 5s / Q Rapid Blitz!'),
                      ],
                    ),
                    duration: const Duration(milliseconds: 1400),
                    backgroundColor: const Color(0xFF13192B),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                );
              } else {
                _setTimerDifficulty(10.0);
                ScaffoldMessenger.of(context).clearSnackBars();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Row(
                      children: [
                        Icon(Icons.timer_outlined, color: AppTheme.accent, size: 18),
                        SizedBox(width: 8),
                        Text('Medium Pace: 10s / Q Timed Drill'),
                      ],
                    ),
                    duration: const Duration(milliseconds: 1400),
                    backgroundColor: const Color(0xFF13192B),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                );
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                value: 'easy',
                child: Row(
                  children: [
                    const Icon(Icons.spa_rounded, color: Color(0xFF10B981), size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Easy (No Timer)',
                        style: TextStyle(
                          color: _currentPerQuestionSeconds == null ? const Color(0xFF10B981) : Colors.white,
                          fontWeight: _currentPerQuestionSeconds == null ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                    if (_currentPerQuestionSeconds == null)
                      const Icon(Icons.check_rounded, color: Color(0xFF10B981), size: 16),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'medium',
                child: Row(
                  children: [
                    const Icon(Icons.timer_outlined, color: AppTheme.accent, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Medium (10s / Q)',
                        style: TextStyle(
                          color: _currentPerQuestionSeconds == 10.0 ? AppTheme.accent : Colors.white,
                          fontWeight: _currentPerQuestionSeconds == 10.0 ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                    if (_currentPerQuestionSeconds == 10.0)
                      const Icon(Icons.check_rounded, color: AppTheme.accent, size: 16),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'hard',
                child: Row(
                  children: [
                    const Icon(Icons.flash_on_rounded, color: AppTheme.error, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Hard (5s / Q)',
                        style: TextStyle(
                          color: _currentPerQuestionSeconds == 5.0 ? AppTheme.error : Colors.white,
                          fontWeight: _currentPerQuestionSeconds == 5.0 ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                    if (_currentPerQuestionSeconds == 5.0)
                      const Icon(Icons.check_rounded, color: AppTheme.error, size: 16),
                  ],
                ),
              ),
            ],
          ),
          // Voice Coach Toggle Button
          IconButton(
            icon: Icon(
              _isAutoSpeakEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
              color: _isAutoSpeakEnabled ? AppTheme.accent : Colors.white60,
              size: 20,
            ),
            tooltip: _isAutoSpeakEnabled ? 'Voice Reader: ON' : 'Voice Reader: OFF',
            onPressed: () {
              setState(() {
                _isAutoSpeakEnabled = !_isAutoSpeakEnabled;
              });
              if (_isAutoSpeakEnabled) {
                _speakCurrentQuestion();
              } else {
                _flutterTts.stop();
              }
            },
          ),
          if (widget.isTimed)
            Container(
              margin: const EdgeInsets.only(right: 12),
              alignment: Alignment.center,
              child: Row(
                children: [
                  const Icon(Icons.timer_outlined, size: 15, color: AppTheme.warning),
                  const SizedBox(width: 4),
                  Text(
                    '${_secondsElapsed}s',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ],
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Progress indicator & Question Counter
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Question ${_currentIndex + 1}/${_questions.length}',
                    style: const TextStyle(fontSize: 13.5, color: Colors.white70, fontWeight: FontWeight.w600),
                  ),
                  Row(
                    children: [
                      const Icon(Icons.check_circle_outline, color: AppTheme.accent, size: 16),
                      const SizedBox(width: 4),
                      Text('$_correctCount', style: const TextStyle(color: AppTheme.accent, fontWeight: FontWeight.bold)),
                      const SizedBox(width: 12),
                      const Icon(Icons.cancel_outlined, color: AppTheme.error, size: 16),
                      const SizedBox(width: 4),
                      Text('$_wrongCount', style: const TextStyle(color: AppTheme.error, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (_currentIndex + 1) / _questions.length,
                  backgroundColor: AppTheme.surfaceLight,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryLight),
                  minHeight: 5,
                ),
              ),

              // ⚡ Strict Per-Question Countdown Bar
              if (_currentPerQuestionSeconds != null)
                _buildPerQuestionCountdownBar(),

              const Spacer(),

              // Question Flashcard Card
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.surfaceLight),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _useNumpad
                                ? 'TYPE ANSWER DIRECTLY • SPEED DRILL'
                                : (_currentPerQuestionSeconds != null
                                    ? (_currentPerQuestionSeconds! <= 5.0
                                        ? '⚡ HARD SPEED (5s / Q) • RAPID REFLEX'
                                        : '⏱️ MEDIUM PACE (10s / Q) • TIMED DRILL')
                                    : 'RELAXED DRILL • UNLIMITED TIME'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11,
                              color: _useNumpad
                                  ? const Color(0xFFA78BFA)
                                  : (_currentPerQuestionSeconds != null
                                      ? (_currentPerQuestionSeconds! <= 5.0 ? AppTheme.error : AppTheme.accent)
                                      : Colors.white38),
                              letterSpacing: 1.2,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          tooltip: state.isQuestionStarred(currentQ)
                              ? 'Remove from Starred Drills'
                              : 'Star Question for 5× Daily Practice',
                          icon: Icon(
                            state.isQuestionStarred(currentQ)
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                            color: state.isQuestionStarred(currentQ)
                                ? AppTheme.gold
                                : Colors.white38,
                            size: 22,
                          ),
                          onPressed: () {
                            state.toggleStarQuestion(
                              currentQ,
                              topicName: widget.topic.title,
                            );
                            try {
                              HapticFeedback.lightImpact();
                            } catch (_) {}
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (currentQ.examBadge != null && currentQ.examBadge!.trim().isNotEmpty) ...[
                      Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.amber.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.amber.withValues(alpha: 0.5)),
                        ),
                        child: Text(
                          currentQ.examBadge!.replaceAll(RegExp(r'^\[|\]$'), '').trim(),
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.amber),
                        ),
                      ),
                    ],
                    Builder(builder: (context) {
                      final qDiagram = currentQ.diagramType ?? _lookupDiagramForTopic(currentQ.topicId);
                      if (qDiagram == null || qDiagram == 'none') return const SizedBox.shrink();
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: ConceptGeometryVisualizer(
                          diagramType: qDiagram,
                          themeColor: const Color(0xFF06B6D4),
                          height: 140,
                          showControls: true,
                          margin: const EdgeInsets.only(bottom: 12),
                        ),
                      );
                    }),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            MathTextFormatter.formatPowers(currentQ.prompt.replaceAll(RegExp(r'^\s*\[[^\]]+\]\s*'), '')),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: currentQ.prompt.length > 90
                                  ? 15.5
                                  : (currentQ.prompt.length > 50
                                      ? 18
                                      : (currentQ.prompt.length > 25 ? 24 : 34)),
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 0.3,
                              height: 1.35,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: Icon(
                            _isSpeaking ? Icons.volume_up_rounded : Icons.volume_up_outlined,
                            color: _isSpeaking ? AppTheme.accent : Colors.white60,
                            size: 24,
                          ),
                          tooltip: 'Speak Question Aloud',
                          onPressed: _speakCurrentQuestion,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // 🎯 MCQ Options vs ⌨️ Tactile Numpad
              if (!_useNumpad) ...[
                // MCQ Power-ups Toolbar (50:50 Lifeline & Trick Hint)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // 50:50 Lifeline Button
                      InkWell(
                        onTap: _fiftyFiftyRemaining > 0 && !_isAnswered ? _useFiftyFifty : null,
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: _fiftyFiftyRemaining > 0
                                ? Colors.amber.withValues(alpha: 0.15)
                                : Colors.white10,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: _fiftyFiftyRemaining > 0
                                  ? Colors.amber.withValues(alpha: 0.5)
                                  : Colors.white12,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.bolt_rounded,
                                size: 15,
                                color: _fiftyFiftyRemaining > 0 ? Colors.amber : Colors.white38,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '50:50 Lifeline ($_fiftyFiftyRemaining left)',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                  color: _fiftyFiftyRemaining > 0 ? Colors.amber : Colors.white38,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Quick Tip Button (pauses timer)
                      _buildQuickTipButton(),
                    ],
                  ),
                ),

                // Options 2x2 Grid with A, B, C, D badges
                Column(
                  children: [
                    for (int i = 0; i < currentQ.options.length; i += 2)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            Expanded(
                              child: _buildOptionButton(
                                currentQ.options[i],
                                currentQ.correctAnswer,
                                ['A', 'B', 'C', 'D'][i],
                              ),
                            ),
                            const SizedBox(width: 12),
                            if (i + 1 < currentQ.options.length)
                              Expanded(
                                child: _buildOptionButton(
                                  currentQ.options[i + 1],
                                  currentQ.correctAnswer,
                                  ['A', 'B', 'C', 'D'][i + 1],
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ] else ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Center(child: _buildQuickTipButton()),
                ),
                // Numpad Typed Answer Preview Box
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _isAnswered
                        ? (_selectedAnswer == currentQ.correctAnswer
                            ? AppTheme.accent.withValues(alpha: 0.2)
                            : AppTheme.error.withValues(alpha: 0.2))
                        : AppTheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _isAnswered
                          ? (_selectedAnswer == currentQ.correctAnswer
                              ? AppTheme.accent
                              : AppTheme.error)
                          : const Color(0xFF8B5CF6),
                      width: 2,
                    ),
                  ),
                  child: Text(
                    _typedAnswer.isEmpty
                        ? (_isAnswered ? 'Ans: ${currentQ.correctAnswer}' : 'Type Answer...')
                        : _typedAnswer,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                      fontFamily: 'monospace',
                      color: _isAnswered
                          ? (_selectedAnswer == currentQ.correctAnswer
                              ? AppTheme.accent
                              : AppTheme.error)
                          : (_typedAnswer.isEmpty ? Colors.white24 : Colors.white),
                    ),
                  ),
                ),

                const SizedBox(height: 6),

                // Tactile Numpad
                TactileNumpad(
                  isCalculatorLayout: isCalc,
                  onToggleLayout: () {
                    state.updateNumpadStyle(isCalc ? 'phone' : 'calculator');
                  },
                  onDigitPress: _onDigitPress,
                  onBackspace: _onBackspace,
                  onClear: _onClear,
                  onSubmit: () => _onAnswerSelected(_typedAnswer),
                  isSubmitEnabled: _typedAnswer.isNotEmpty && !_isAnswered,
                  submitColor: const Color(0xFF8B5CF6),
                ),
              ],
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildOptionButton(String option, String correct, String letter) {
    final bool isEliminated = _eliminatedOptions.contains(option);
    Color btnColor = AppTheme.surface;
    Color borderColor = AppTheme.surfaceLight;
    Color textColor = Colors.white;

    if (isEliminated) {
      return Opacity(
        opacity: 0.28,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white10,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white12, width: 1.5),
          ),
          child: Text(
            option,
            style: const TextStyle(
              fontSize: 20,
              decoration: TextDecoration.lineThrough,
              color: Colors.white38,
            ),
          ),
        ),
      );
    }

    if (_isAnswered) {
      if (option == correct) {
        btnColor = AppTheme.accent.withValues(alpha: 0.2);
        borderColor = AppTheme.accent;
        textColor = AppTheme.accent;
      } else if (option == _selectedAnswer) {
        btnColor = AppTheme.error.withValues(alpha: 0.2);
        borderColor = AppTheme.error;
        textColor = AppTheme.error;
      }
    }

    return GestureDetector(
      onTap: isEliminated ? null : () => _onAnswerSelected(option),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: btnColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: 1.5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: Colors.white10,
                shape: BoxShape.circle,
              ),
              child: Text(
                letter,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white70),
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                option,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
