import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/math_models.dart';
import '../../theme/app_theme.dart';
import '../../data/dynamic_question_engine.dart';
import '../../data/divisibility_rules_concept_data.dart';
import '../../data/square_root_surds_concept_data.dart';
import '../../data/trigonometry_solutions_data.dart';
import '../../data/percentage_pyq_data.dart';
import '../../data/profit_loss_pyq_data.dart';
import '../../data/discount_pyq_data.dart';
import '../../data/age_pyq_data.dart';
import '../../data/average_pyq_data.dart';
import '../../data/boat_stream_pyq_data.dart';
import '../../data/compound_interest_pyq_data.dart';
import '../../data/coordinate_geometry_pyq_data.dart';
import '../../data/data_interpretation_pyq_data.dart';
import '../../data/geometry_pyq_data.dart';
import '../../data/lcm_hcf_pyq_data.dart';
import '../../data/race_pyq_data.dart';
import '../../data/mixture_alligation_pyq_data.dart';
import '../../data/number_system_pyq_data.dart';
import '../../data/partnership_pyq_data.dart';
import '../../data/permutation_combination_pyq_data.dart';
import '../../data/pipe_cistern_pyq_data.dart';
import '../../data/probability_pyq_data.dart';
import '../../data/train_pyq_data.dart';
import '../../data/time_speed_distance_pyq_data.dart';
import '../../data/time_work_pyq_data.dart';
import '../../data/surds_indices_pyq_data.dart';
import '../../data/statistics_pyq_data.dart';
import '../../data/simplification_pyq_data.dart';
import '../../data/simple_interest_pyq_data.dart';
import '../../data/ratio_proportion_pyq_data.dart';
import '../../data/algebra_pyq_data.dart';
import '../../data/trigonometry_pyq_data.dart';
import '../../data/mensuration_pyq_data.dart';
import '../practice/practice_quiz_screen.dart';

/// 🎯 Dedicated Topic Drill Selection & Practice Hub:
/// Opens before starting practice for:
/// - Fractions & %
/// - LCM & HCF
/// - Divisibility Rules
/// - Number System
/// - Pythagorean Triples
/// - Square Root & Surds
/// - Trigonometry
/// Allows students to choose:
/// 1. Specific sub-topic / difficulty category (Foundation, Advanced, Exam Special, Mixed Sprint)
/// 2. Questions count (10, 20, 30 questions)
/// 3. Speed Timer Mode (Easy No Timer, Medium 10s/Q, Hard 5s/Q)
class TopicDrillSelectionScreen extends StatefulWidget {
  final TopicType type;

  const TopicDrillSelectionScreen({
    super.key,
    required this.type,
  });

  @override
  State<TopicDrillSelectionScreen> createState() => _TopicDrillSelectionScreenState();
}

class _TopicDrillSelectionScreenState extends State<TopicDrillSelectionScreen> {
  int _questionCount = 10;
  QuizTimerDifficulty _timerDifficulty = QuizTimerDifficulty.medium;

  // -------------------------------------------------------------
  // TOPIC BRANDING & METADATA
  // -------------------------------------------------------------
  String get _topicTitle {
    switch (widget.type) {
      case TopicType.fractions:
        return 'Fractions & % Drills';
      case TopicType.lcmHcf:
        return 'LCM & HCF Master Drills';
      case TopicType.divisibility:
        return 'Divisibility Rules Drills';
      case TopicType.numberSystem:
        return 'Number System Drills';
      case TopicType.triples:
        return 'Pythagorean Triples Drills';
      case TopicType.squareRootSurds:
        return 'Square Root & Surds Drills';
      case TopicType.trigonometry:
        return 'Trigonometry Drills';
      case TopicType.percentage:
        return 'Percentage Mastery Drills';
      case TopicType.profitLoss:
        return 'Profit & Loss Master Drills';
      case TopicType.discount:
        return 'Discount & Schemes Drills';
      case TopicType.age:
        return 'Age Problems Drills | आयु';
      case TopicType.average:
        return 'Average Master Drills | औसत';
      case TopicType.boatStream:
        return 'Boat & Stream Drills | नाव-धारा';
      case TopicType.compoundInterest:
        return 'Compound Interest Drills | CI';
      case TopicType.coordinateGeometry:
        return 'Co-ordinate Geometry Drills';
      case TopicType.dataInterpretation:
        return 'Data Interpretation Drills | DI';
      case TopicType.geometry:
        return 'Geometry Master Drills | ज्यामिति';
      case TopicType.linearCircularRace:
        return 'Linear & Circular Race Drills';
      case TopicType.mixtureAlligation:
        return 'Mixture & Alligation Drills';
      case TopicType.partnership:
        return 'Partnership Drills | साझेदारी';
      case TopicType.permutationCombination:
        return 'Permutation & Combination Drills';
      case TopicType.pipeCistern:
        return 'Pipe & Cistern Drills | नल-टंकी';
      case TopicType.probability:
        return 'Probability Master Drills | प्रायिकता';
      case TopicType.train:
        return 'Train Master Drills | रेलगाड़ी';
      case TopicType.timeSpeedDistance:
        return 'Time, Speed & Distance Drills | समय-दूरी';
      case TopicType.timeAndWork:
        return 'Time & Work Master Drills | समय-कार्य';
      case TopicType.surdsIndices:
        return 'Surds & Indices Drills | घातांक-करणी';
      case TopicType.statistics:
        return 'Statistics Master Drills | सांख्यिकी';
      case TopicType.simplification:
        return 'Simplification & VBODMAS Drills';
      case TopicType.simpleInterest:
        return 'Simple Interest Master Drills | SI';
      case TopicType.ratioProportion:
        return 'Ratio & Proportion Drills | अनुपात';
      case TopicType.algebra:
        return 'Algebra Master Drills | बीजगणित (113 PYQs)';
      case TopicType.mensuration:
        return 'Mensuration 2D & 3D Drills | क्षेत्रमिति (209 PYQs)';
      default:
        return 'Speed Practice Drills';
    }
  }

  String get _topicSubtitle {
    switch (widget.type) {
      case TopicType.fractions:
        return '1/2 to 1/25 Percentage Values, Decimals & High-Speed Multipliers';
      case TopicType.lcmHcf:
        return 'Prime Factors, Fractions, Co-prime & 4 Remainder Patterns';
      case TopicType.divisibility:
        return '2–16, 72, 88, 144 & Remainder Shortcuts for SSC & Railway';
      case TopicType.numberSystem:
        return 'Unit Digits, Series Summation Σn, Cyclicity & Trailing Zeroes';
      case TopicType.triples:
        return 'Base Triples (3-4-5, 5-12-13...) & Scaled Hypotenuse Speed Drills';
      case TopicType.squareRootSurds:
        return 'Infinite Radicals, Unit Digit Extraction & Conjugate Surds';
      case TopicType.trigonometry:
        return 'Standard Angles, Complementary Pairs & Pythagorean Identities';
      case TopicType.percentage:
        return '17 Types: More/Less, Consumption, Savings, Population & Elections (333 PYQs)';
      case TopicType.profitLoss:
        return '17 Types: CP/SP Multipliers, Reselling, Same SP & Dishonest Dealer (252 PYQs)';
      case TopicType.discount:
        return '8 Types: Successive Discounts, Buy X Get Y Free & Markup Ratio (142 PYQs)';
      case TopicType.age:
        return '4 Types: Present Age, Ratios, Years Ago/Hence & Scaled Multipliers (57 PYQs)';
      case TopicType.average:
        return '11 Types: Consecutive Numbers, Weighted Mean, Replacement & Deviations (151 PYQs)';
      case TopicType.boatStream:
        return '6 Types: Downstream/Upstream, Round Trip Formula & Still Water Speed (68 PYQs)';
      case TopicType.compoundInterest:
        return '11 Types: 2-4 Years Tree Method, Half-Yearly, CI-SI Diff & Installments (149 PYQs)';
      case TopicType.coordinateGeometry:
        return '12 Types: Distance, Midpoint, Slope, Area & Reflections (115 PYQs)';
      case TopicType.dataInterpretation:
        return '4 Types: Pie Charts, Line Graphs, Bar Graphs & Tables (52 PYQs)';
      case TopicType.geometry:
        return '11 Types: Triangles, Circles, Quadrilaterals, Tangents & Theorems (173 PYQs)';
      case TopicType.linearCircularRace:
        return '2 Types: Linear Starts, Dead Heats & Circular Track Meets (50 PYQs)';
      case TopicType.mixtureAlligation:
        return '6 Types: Replacements, Dilution, Profit/Loss & Cross Alligation (98 PYQs)';
      case TopicType.partnership:
        return '5 Types: Capital × Time Ratio, Active vs Sleeping Partners (53 PYQs)';
      case TopicType.permutationCombination:
        return '2 Types: Permutations nPr & Combinations nCr Formulas (34 PYQs)';
      case TopicType.pipeCistern:
        return '6 Types: Inlets/Outlets, Alternate Filling, Capacities & Leakage (81 PYQs)';
      case TopicType.probability:
        return '7 Types: Coins, Dice, Cards, Colored Balls & Set Theory (79 PYQs)';
      case TopicType.train:
        return '6 Types: Poles, Platforms, Relative Speed & Collision Meets (72 PYQs)';
      case TopicType.timeSpeedDistance:
        return '10 Types: km/h ↔ m/s, Average Speed, Stoppage & Late/Early (154 PYQs)';
      case TopicType.timeAndWork:
        return '11 Types: LCM Work, Leaving Mid-Way, MDH Formula & Wages (183 PYQs)';
      case TopicType.surdsIndices:
        return '2 Types: Law of Exponents, Infinite Radicals & Comparison (43 PYQs)';
      case TopicType.statistics:
        return '8 Types: Range, Mean, Median, Mode = 3M − 2X̄ & Variance (86 PYQs)';
      case TopicType.simplification:
        return '7 Types: VBODMAS, Vinculum, Decimals & Surd Equations (83 PYQs)';
      case TopicType.simpleInterest:
        return '10 Types: SI = PRT/100, Times Sum Formula & Installments (138 PYQs)';
      case TopicType.ratioProportion:
        return '8 Types: A:B:C:D, Mean Proportional, Coins & Cross Method (142 PYQs)';
      case TopicType.algebra:
        return '6 Types: Linear/Quadratic, x + 1/x Reciprocals, Sum of Cubes & Identities (113 PYQs)';
      case TopicType.mensuration:
        return '7 Types: 2D Triangles, Rectangles, Circles & 3D Solids, Volume/CSA (209 PYQs)';
      default:
        return 'Targeted speed calculation practice for competitive exams';
    }
  }

  String get _symbol {
    switch (widget.type) {
      case TopicType.fractions:
        return '%';
      case TopicType.lcmHcf:
        return 'HCF';
      case TopicType.divisibility:
        return '÷';
      case TopicType.numberSystem:
        return 'Σn';
      case TopicType.triples:
        return 'Δ';
      case TopicType.squareRootSurds:
        return '√x';
      case TopicType.trigonometry:
        return 'sin';
      case TopicType.percentage:
        return '%';
      case TopicType.profitLoss:
        return '₹';
      case TopicType.discount:
        return '🏷️';
      case TopicType.age:
        return '⏳';
      case TopicType.average:
        return 'X̄';
      case TopicType.boatStream:
        return '⛵';
      case TopicType.compoundInterest:
        return 'CI';
      case TopicType.coordinateGeometry:
        return '(x,y)';
      case TopicType.dataInterpretation:
        return '📊';
      case TopicType.geometry:
        return '∠';
      case TopicType.linearCircularRace:
        return '🏁';
      case TopicType.mixtureAlligation:
        return '🧪';
      case TopicType.partnership:
        return '🤝';
      case TopicType.permutationCombination:
        return 'nCr';
      case TopicType.pipeCistern:
        return '💧';
      case TopicType.probability:
        return 'P(E)';
      case TopicType.train:
        return '🚂';
      case TopicType.timeSpeedDistance:
        return 'km/h';
      case TopicType.timeAndWork:
        return 'W=E×T';
      case TopicType.surdsIndices:
        return 'ⁿ√x';
      case TopicType.statistics:
        return 'σ²';
      case TopicType.simplification:
        return '÷×+−';
      case TopicType.simpleInterest:
        return 'SI';
      case TopicType.ratioProportion:
        return 'a:b';
      case TopicType.algebra:
        return 'x²';
      case TopicType.mensuration:
        return '📐';
      default:
        return '⚡';
    }
  }

  Color get _themeColor {
    switch (widget.type) {
      case TopicType.fractions:
        return const Color(0xFF34D399); // Mint Emerald
      case TopicType.lcmHcf:
        return const Color(0xFF06B6D4); // Cyan Accent
      case TopicType.divisibility:
        return const Color(0xFFEAB308); // Amber Gold
      case TopicType.numberSystem:
        return const Color(0xFF10B981); // Emerald Green
      case TopicType.triples:
        return const Color(0xFFA78BFA); // Soft Purple
      case TopicType.squareRootSurds:
        return const Color(0xFFF97316); // Vibrant Orange
      case TopicType.trigonometry:
        return const Color(0xFFEC4899); // Pink Violet
      case TopicType.percentage:
        return const Color(0xFF3B82F6); // Royal Blue
      case TopicType.profitLoss:
        return const Color(0xFF10B981); // Emerald Green
      case TopicType.discount:
        return const Color(0xFFF59E0B); // Amber Gold
      case TopicType.age:
        return const Color(0xFFF43F5E); // Rose Coral
      case TopicType.average:
        return const Color(0xFF3B82F6); // Royal Blue
      case TopicType.boatStream:
        return const Color(0xFF06B6D4); // Cyan
      case TopicType.compoundInterest:
        return const Color(0xFF10B981); // Emerald Green
      case TopicType.coordinateGeometry:
        return const Color(0xFF6366F1); // Indigo
      case TopicType.dataInterpretation:
        return const Color(0xFF8B5CF6); // Violet
      case TopicType.geometry:
        return const Color(0xFFEC4899); // Pink
      case TopicType.linearCircularRace:
        return const Color(0xFFF97316); // Orange
      case TopicType.mixtureAlligation:
        return const Color(0xFF14B8A6); // Teal
      case TopicType.partnership:
        return const Color(0xFFEAB308); // Gold
      case TopicType.permutationCombination:
        return const Color(0xFF8B5CF6); // Purple
      case TopicType.pipeCistern:
        return const Color(0xFF0EA5E9); // Sky Blue
      case TopicType.probability:
        return const Color(0xFFA855F7); // Purple Accent
      case TopicType.train:
        return const Color(0xFFF43F5E); // Rose
      case TopicType.timeSpeedDistance:
        return const Color(0xFF3B82F6); // Blue
      case TopicType.timeAndWork:
        return const Color(0xFF10B981); // Emerald
      case TopicType.surdsIndices:
        return const Color(0xFFF97316); // Orange
      case TopicType.statistics:
        return const Color(0xFFE11D48); // Crimson
      case TopicType.simplification:
        return const Color(0xFF06B6D4); // Cyan
      case TopicType.simpleInterest:
        return const Color(0xFFEAB308); // Amber
      case TopicType.ratioProportion:
        return const Color(0xFF8B5CF6); // Purple
      case TopicType.algebra:
        return const Color(0xFFA855F7); // Purple Violet
      case TopicType.mensuration:
        return const Color(0xFF06B6D4); // Cyan Accent
      default:
        return AppTheme.accent;
    }
  }

  IconData get _icon {
    switch (widget.type) {
      case TopicType.fractions:
        return Icons.percent_rounded;
      case TopicType.lcmHcf:
        return Icons.hub_rounded;
      case TopicType.divisibility:
        return Icons.fact_check_rounded;
      case TopicType.numberSystem:
        return Icons.tag_rounded;
      case TopicType.triples:
        return Icons.change_history_rounded;
      case TopicType.squareRootSurds:
        return Icons.functions_rounded;
      case TopicType.trigonometry:
        return Icons.architecture_rounded;
      case TopicType.percentage:
        return Icons.percent_rounded;
      case TopicType.profitLoss:
        return Icons.currency_rupee_rounded;
      case TopicType.discount:
        return Icons.local_offer_rounded;
      case TopicType.age:
        return Icons.hourglass_bottom_rounded;
      case TopicType.average:
        return Icons.balance_rounded;
      case TopicType.boatStream:
        return Icons.sailing_rounded;
      case TopicType.compoundInterest:
        return Icons.trending_up_rounded;
      case TopicType.coordinateGeometry:
        return Icons.timeline_rounded;
      case TopicType.dataInterpretation:
        return Icons.pie_chart_rounded;
      case TopicType.geometry:
        return Icons.category_rounded;
      case TopicType.linearCircularRace:
        return Icons.directions_run_rounded;
      case TopicType.mixtureAlligation:
        return Icons.science_rounded;
      case TopicType.partnership:
        return Icons.handshake_rounded;
      case TopicType.permutationCombination:
        return Icons.shuffle_rounded;
      case TopicType.pipeCistern:
        return Icons.water_drop_rounded;
      case TopicType.probability:
        return Icons.casino_rounded;
      case TopicType.train:
        return Icons.train_rounded;
      case TopicType.timeSpeedDistance:
        return Icons.speed_rounded;
      case TopicType.timeAndWork:
        return Icons.engineering_rounded;
      case TopicType.surdsIndices:
        return Icons.square_foot_rounded;
      case TopicType.statistics:
        return Icons.bar_chart_rounded;
      case TopicType.simplification:
        return Icons.calculate_rounded;
      case TopicType.simpleInterest:
        return Icons.payments_rounded;
      case TopicType.ratioProportion:
        return Icons.balance_rounded;
      case TopicType.algebra:
        return Icons.functions_rounded;
      case TopicType.mensuration:
        return Icons.architecture_rounded;
      default:
        return Icons.calculate_rounded;
    }
  }

  // -------------------------------------------------------------
  // 4 CATEGORIES FOR EACH TOPIC
  // -------------------------------------------------------------
  List<Map<String, String>> get _categories {
    switch (widget.type) {
      case TopicType.fractions:
        return [
          {
            'level': 'LEVEL 1 • FOUNDATION',
            'title': 'Core Standard Fractions (1/2 to 1/10)',
            'desc': 'Fundamental benchmark percentages tested in every paper.',
            'formula': '1/2 = 50%  •  1/4 = 25%  •  1/6 = 16.67%  •  1/8 = 12.5%',
            'trick': '⚡ Halve & Quarter: 1/8 is half of 1/4 (12.5%). 1/6 is half of 1/3 (16.67%).',
          },
          {
            'level': 'LEVEL 2 • ADVANCED',
            'title': 'Advanced Fractions (1/11 to 1/25)',
            'desc': 'Crucial high-scoring fractions for compound interest and profit/loss.',
            'formula': '1/11 = 9.09%  •  1/12 = 8.33%  •  1/14 = 7.14%  •  1/16 = 6.25%',
            'trick': '⚡ Reciprocal Pairing: 1/9 = 11.11% and 1/11 = 9.09% flip numbers symmetrically!',
          },
          {
            'level': 'LEVEL 3 • MULTIPLES',
            'title': 'Fractional Multiples & Decimals',
            'desc': 'Multiples like 3/8, 5/8, 7/8, 2/3, 4/7 and 5/6.',
            'formula': '3/8 = 37.5%  •  5/8 = 62.5%  •  7/8 = 87.5%  •  5/6 = 83.33%',
            'trick': '⚡ Base Multiplier: 3/8 = 3 × 12.5% = 37.5%. 5/8 = 5 × 12.5% = 62.5%.',
          },
          {
            'level': 'LEVEL 4 • FULL SPRINT',
            'title': 'All-in-One Full Mixed Speed Drill',
            'desc': 'Rapid-fire randomized mix of all fractions, decimals, and percentages.',
            'formula': '1/2 to 1/25 & all multiples mixed randomly',
            'trick': '⚡ Speed Blitz: Solve within 5 seconds without paper calculation!',
          },
        ];

      case TopicType.lcmHcf:
        return [
          {
            'level': 'LEVEL 1 • FOUNDATION',
            'title': 'Basic Numbers LCM & HCF',
            'desc': 'Prime factorization, highest powers, and difference shortcut.',
            'formula': 'HCF = lowest prime powers  |  LCM = highest prime powers',
            'trick': '⚡ Difference Hack: HCF is ALWAYS either the difference between numbers or its factor!',
          },
          {
            'level': 'LEVEL 2 • FRACTIONS',
            'title': 'LCM & HCF of Fractions',
            'desc': 'Fractional inputs with numerators and denominators.',
            'formula': 'LCM = LCM(Numerators) / HCF(Denominators)\nHCF = HCF(Numerators) / LCM(Denominators)',
            'trick': '⚡ Fraction Rule: What you need (LCM/HCF) goes on TOP for numerators!',
          },
          {
            'level': 'LEVEL 3 • PRODUCT & CO-PRIME',
            'title': 'Co-Prime & Product Relationships',
            'desc': 'Product = LCM × HCF, ratio of numbers x : y, and sum of pairs.',
            'formula': 'First × Second = LCM × HCF  |  Numbers = H·x and H·y',
            'trick': '⚡ Ratio Method: If numbers are in ratio a:b, LCM = HCF × a × b!',
          },
          {
            'level': 'LEVEL 4 • REMAINDER CASES',
            'title': '4 Classic Remainder Cases & Mixed Drills',
            'desc': 'Same remainder in each case, negative difference (N − R), and bells ringing.',
            'formula': 'N = LCM(a, b, c) × k + r  |  N = LCM(a, b, c) × k − d',
            'trick': '⚡ Bells Ringing Hack: Always find LCM of time intervals in seconds, then convert to minutes.',
          },
        ];

      case TopicType.divisibility:
        return [
          {
            'level': 'LEVEL 1 • POWERS OF 2 & 5',
            'title': 'Powers of 2 & 5 (2, 4, 8, 16 & 5, 25)',
            'desc': 'Last 1, 2, 3, 4 digits rules and odd/even third digit shortcuts.',
            'formula': 'Div 4: Last 2 digits  |  Div 8: Last 3 digits  |  Div 16: Last 4 digits',
            'trick': '⚡ 8\'s Topper Trick: If 3rd digit from right is ODD, just add 4 to last 2 digits and check ÷ 8!',
          },
          {
            'level': 'LEVEL 2 • DIGITAL SUM',
            'title': 'Sum of Digits Rules (3, 9, 27)',
            'desc': 'Casting out nines and digital root cancellation.',
            'formula': 'Div 3: Sum of digits ÷ 3  |  Div 9: Digital Root = 9 or 0',
            'trick': '⚡ Casting Out Nines: Strike out 9 and pairs adding to 9 (1+8, 2+7, 3+6, 4+5) instantly!',
          },
          {
            'level': 'LEVEL 3 • SPECIAL PRIME RULES',
            'title': 'Alternating & Osculation Rules (7, 11, 13)',
            'desc': 'Alternating sum difference and 3-digit block oscillation.',
            'formula': 'Div 11: (Odd place sum − Even place sum) ÷ 11\nDiv 7: a − 2b  |  Div 13: a + 4b',
            'trick': '⚡ 3-Digit Block Method: (Block 1 − Block 2 + Block 3) checks 7, 11, and 13 simultaneously!',
          },
          {
            'level': 'LEVEL 4 • COMPOSITE EXAM DIVISORS',
            'title': 'Composite Divisors (72, 88, 99, 144)',
            'desc': 'Find missing digits x & y in numbers divisible by composite exam benchmarks.',
            'formula': '72 = 8 × 9  |  88 = 8 × 11  |  99 = 9 × 11  |  144 = 9 × 16',
            'trick': '⚡ Co-Prime Split: Always test 8 first to fix the last digit, then test 9 or 11 to fix the rest!',
          },
        ];

      case TopicType.numberSystem:
        return [
          {
            'level': 'LEVEL 1 • UNIT DIGITS',
            'title': 'Unit Digits & Cyclicity (Power mod 4)',
            'desc': 'Cyclicity of 2, 3, 7, 8 (cycle of 4), 4 & 9 (cycle of 2), and 0, 1, 5, 6.',
            'formula': 'Unit Digit: Last digit power mod 4 (Remainder 0 ➔ power 4)',
            'trick': '⚡ Divide power by 4! If remainder is 0, use power 4. 7⁴ ends in 1, 3⁴ ends in 1, 2⁴ ends in 6.',
          },
          {
            'level': 'LEVEL 2 • TRAILING ZEROES',
            'title': 'Number of Trailing Zeroes in Products & Factorials',
            'desc': 'Counting highest power of 5 in n! and factor products.',
            'formula': 'Zeroes in n! = ⌊n/5⌋ + ⌊n/25⌋ + ⌊n/125⌋ + …',
            'trick': '⚡ Successive Division: Divide n by 5, then that quotient by 5, and sum all quotients!',
          },
          {
            'level': 'LEVEL 3 • SERIES SUMMATION',
            'title': 'Series Summation (Σn, Σn², Σn³)',
            'desc': 'Natural numbers, first n even/odd, and squares/cubes formulas.',
            'formula': 'Σn = n(n+1)/2  |  Σn² = n(n+1)(2n+1)/6  |  Σn³ = [n(n+1)/2]²',
            'trick': '⚡ Even/Odd Sums: First n odd numbers sum to n². First n even numbers sum to n(n+1).',
          },
          {
            'level': 'LEVEL 4 • FACTORS & THEOREMS',
            'title': 'Factors Count, Sum & Remainder Theorems',
            'desc': 'Total factors (p+1)(q+1), odd/even factors, and Wilson/Euler remainders.',
            'formula': 'Total Factors: If N = aᵖ · bᑫ · cʳ, Count = (p+1)(q+1)(r+1)',
            'trick': '⚡ For Odd Factors: Drop the power of 2 completely and multiply the remaining (q+1)(r+1)!',
          },
        ];

      case TopicType.triples:
        return [
          {
            'level': 'LEVEL 1 • PRIMARY TRIPLES',
            'title': 'Primary Base Triples (3-4-5, 5-12-13...)',
            'desc': 'The 5 most frequently tested right-angled triangle triples.',
            'formula': '(3, 4, 5)  •  (5, 12, 13)  •  (7, 24, 25)  •  (8, 15, 17)  •  (9, 40, 41)',
            'trick': '⚡ Odd Number Generator: For odd number m, other sides are (m²−1)/2 and (m²+1)/2!',
          },
          {
            'level': 'LEVEL 2 • HIGHER TRIPLES',
            'title': 'Higher & Tier-II Triples',
            'desc': 'Advanced triples asked in SSC CGL Tier-II and CDS exams.',
            'formula': '(11, 60, 61)  •  (12, 35, 37)  •  (13, 84, 85)  •  (16, 63, 65)  •  (20, 21, 29)',
            'trick': '⚡ Consecutive Hypotenuse: Notice 60-61, 84-85, 40-41 differ by only 1!',
          },
          {
            'level': 'LEVEL 3 • SCALED MULTIPLIERS',
            'title': 'Scaled Multipliers (2×, 3×, 5× Base Triples)',
            'desc': 'Triples scaled by a constant factor k.',
            'formula': 'k × (3, 4, 5) ➔ 6-8-10, 9-12-15, 12-16-20, 15-20-25',
            'trick': '⚡ Reduce First: Divide given numbers by their HCF to reveal the base triple immediately!',
          },
          {
            'level': 'LEVEL 4 • MIXED SPRINT',
            'title': 'Rapid Hypotenuse & Leg Speed Sprint',
            'desc': 'Instant recall of missing side in right-angled triangles and rectangles.',
            'formula': 'Hypotenuse c = √(a² + b²)  |  Leg a = √(c² − b²)',
            'trick': '⚡ 3-Second Recall: Recognize the family without squaring big numbers.',
          },
        ];

      case TopicType.squareRootSurds:
        return [
          {
            'level': 'LEVEL 1 • PERFECT ROOTS',
            'title': 'Perfect Square Roots (1 to 10,000)',
            'desc': 'Unit digit elimination and tens place pairing for instant extraction.',
            'formula': 'Last digits: 1➔1/9, 4➔2/8, 5➔5, 6➔4/6, 9➔3/7, 0➔0',
            'trick': '⚡ 2-Digit Strike: Drop last 2 digits, find biggest square below rest, pick unit digit by parity!',
          },
          {
            'level': 'LEVEL 2 • NON-PERFECT APPROX',
            'title': 'Non-Perfect Root Approximations',
            'desc': 'Differential approximation formula for roots like √10, √29, √47.',
            'formula': '√(A ± b) ≈ √A ± b / (2√A), where A is nearest perfect square',
            'trick': '⚡ Fast Mental Root: For √29, A=25, b=4. √29 ≈ 5 + 4/(2×5) = 5.4 in 2 seconds!',
          },
          {
            'level': 'LEVEL 3 • INFINITE RADICALS',
            'title': 'Infinite Radical Series & Patterns',
            'desc': 'Standard SSC patterns of √(x + √(x + …)) and √(x · √(x · …)).',
            'formula': '√(n(n+1) + √(n(n+1) + …)) = n+1  |  √(x · √(x · …)) = x',
            'trick': '⚡ Factorize into Consecutive Numbers: For √(12 + √(12 + …)), 12 = 3×4 ➔ Ans: 4 (larger)!',
          },
          {
            'level': 'LEVEL 4 • SURDS COMPARISON',
            'title': 'Surds Rationalization & Size Comparison',
            'desc': 'Comparing (√a + √b) vs (√c + √d) when sum or difference is constant.',
            'formula': 'Rationalize: 1 / (√a + √b) = (√a − √b) / (a − b)',
            'trick': '⚡ If (a+b) is equal, the pair with the LARGEST product (a×b) is LARGER!',
          },
        ];

      case TopicType.trigonometry:
        return [
          {
            'level': 'LEVEL 1 • TABLE VALUES',
            'title': 'Standard Table Values (0°, 30°, 45°, 60°, 90°)',
            'desc': 'Ratios of sin, cos, tan, cot, sec, and cosec.',
            'formula': 'sin: 0, 1/2, 1/√2, √3/2, 1  |  tan: 0, 1/√3, 1, √3, ∞',
            'trick': '⚡ 0-1-2-3-4 Rule: Take square root of (n/4) for n = 0,1,2,3,4 to generate all sin values!',
          },
          {
            'level': 'LEVEL 2 • COMPLEMENTARY PAIRS',
            'title': 'Complementary Angles (Sum = 90°)',
            'desc': 'Product of tan A · tan B = 1, sin²A + sin²B = 1 when A + B = 90°.',
            'formula': 'If A + B = 90°: tan A · tan B = 1  |  sin A = cos B',
            'trick': '⚡ Symmetry Cancellation: In tan 10° ··· tan 80°, all complementary pairs multiply to 1!',
          },
          {
            'level': 'LEVEL 3 • IDENTITIES & CONJUGATES',
            'title': 'Pythagorean Identities & Conjugate Rules',
            'desc': 'sec²θ − tan²θ = 1 and cosec²θ − cot²θ = 1.',
            'formula': 'If sec θ + tan θ = k, then sec θ − tan θ = 1/k\nsec θ = (k² + 1)/(2k)',
            'trick': '⚡ Reciprocal Inversion: If sec + tan = 5, then sec − tan is directly 1/5 = 0.2!',
          },
          {
            'level': 'LEVEL 4 • MAXIMA & FULL SPRINT',
            'title': 'Maximum & Minimum Values & Mixed Sprint',
            'desc': 'Bounds for a sin θ + b cos θ and a sin²θ + b cosec²θ.',
            'formula': 'Max / Min of (a sin θ + b cos θ) = ± √(a² + b²)\nMin of (a sin²θ + b cosec²θ) = 2√(ab)',
            'trick': '⚡ 2√ab Shortcut: Whenever term and its reciprocal are squared, minimum is 2√(ab)!',
          },
        ];

      case TopicType.percentage:
        return [
          {
            'level': 'LEVEL 1 • FOUNDATION',
            'title': 'Basic Questions & More or Less',
            'desc': 'Types I & II: Standard conversions, comparisons & percentage differences.',
            'formula': '% More = [Diff / Smaller] × 100  |  % Less = [Diff / Greater] × 100',
            'trick': '⚡ Denominator Rule: "से" or "than" वाला मान हमेशा हर (denominator) में आता है!',
          },
          {
            'level': 'LEVEL 2 • CONSUMPTION & SAVINGS',
            'title': 'Price, Consumption, Savings & Deviation',
            'desc': 'Types III, IV & VIII: Constant expenditure, income-savings ratio and deviation.',
            'formula': 'P × C = E  |  If Price ↑ a/b ⇒ Consumption ↓ a/(a + b)',
            'trick': '⚡ AB Rule: +1/4 increase is balanced by -1/5 decrease without touching pen!',
          },
          {
            'level': 'LEVEL 3 • ELECTIONS & SUCCESSIVE',
            'title': 'Population, Elections, Tax & Successive',
            'desc': 'Types VII, IX, X & XIII: Compounding growth, winner-loser margin and income tax.',
            'formula': 'Net Change = x + y + (xy / 100)%  |  Winner% − Loser% = Margin%',
            'trick': '⚡ Majority Rule: Margin % = 2W − 100% of valid votes polled.',
          },
          {
            'level': 'LEVEL 4 • FULL SPRINT (ALL 17 TYPES)',
            'title': '17 Types Verified Mixed PYQ Sprint',
            'desc': 'Rapid-fire randomized mix of all 333 verified PYQs across SSC, Railway & Banking.',
            'formula': 'All 17 Types: Fresh Fruits, Venn Diagrams, Area/Volume & Misc',
            'trick': '⚡ Exam Blitz: Master speed by solving questions within 10 seconds each!',
          },
        ];

      case TopicType.profitLoss:
        return [
          {
            'level': 'LEVEL 1 • FOUNDATION & SP RULES',
            'title': 'Basic Questions & SP to SP Changes',
            'desc': 'Types I, II & III: Cost price, selling price, and difference in % profit.',
            'formula': 'SP = CP × (100 ± P/L)% / 100  |  Profit on SP 1/n = 1/(n − 1) on CP',
            'trick': '⚡ SP Multiplier: 20% profit on SP is 25% true profit on CP!',
          },
          {
            'level': 'LEVEL 2 • CP OF X = SP OF Y',
            'title': 'CP of X = SP of Y & Article Counts',
            'desc': 'Types IV, VI & VIII: Inverted price-article relationships and transaction counts.',
            'formula': 'CP / SP = Y / X  |  Profit % = (X − Y) / Y × 100',
            'trick': '⚡ Base is Sold Quantity: Always divide by Y (articles sold), never by X!',
          },
          {
            'level': 'LEVEL 3 • SAME SP & DISHONEST DEALER',
            'title': 'Same SP (SP₁ = SP₂) & Dishonest Shopkeeper',
            'desc': 'Types XI, XII & XV: Equal SP transactions and weight-cheating tricks.',
            'formula': 'Same SP: Net Loss = (x / 10)² %  |  Gain% = [Error / False Weight] × 100',
            'trick': '⚡ Dishonest Base: Divide only by the weight that left the shop (900g, not 1000g)!',
          },
          {
            'level': 'LEVEL 4 • FULL SPRINT (ALL 17 TYPES)',
            'title': '17 Types Verified Mixed PYQ Sprint',
            'desc': 'Rapid-fire randomized mix of all 252 verified PYQs across SSC, Railway & Banking.',
            'formula': 'All 17 Types: Reselling, Numerical CP = P%, Both CP & SP change',
            'trick': '⚡ Topper Speed: Eliminate distractors by inspecting unit digits and multipliers!',
          },
        ];

      case TopicType.discount:
        return [
          {
            'level': 'LEVEL 1 • BASIC & SUCCESSIVE',
            'title': 'Basic Questions & Two/Three Successive Discounts',
            'desc': 'Types I, II & III: Single equivalent discount, successive reductions and MP:SP.',
            'formula': 'D_net = d₁ + d₂ − (d₁·d₂ / 100)%  |  SP = MP × (1 − d₁/100) × (1 − d₂/100)',
            'trick': '⚡ 2-Second Hack: 20% and 10% successive = 20 + 10 − 2 = 28% mentally!',
          },
          {
            'level': 'LEVEL 2 • BUY X GET Y FREE',
            'title': 'Buy X Get Y Free & Scheme Discounts',
            'desc': 'Type IV: Retail promotional schemes and effective net discount rates.',
            'formula': 'Discount % = [Free Items / Total Items Handed Over] × 100 = [Y / (X + Y)] × 100',
            'trick': '⚡ Total Count Trap: "Buy 4 Get 1 Free" is 1/5 = 20%, NOT 1/4 (25%)!',
          },
          {
            'level': 'LEVEL 3 • MARKUP & GOLDEN RATIO',
            'title': 'Markup Above CP & MP/CP Golden Ratio',
            'desc': 'Types V, VI & VII: Relationship between Marked Price, Cost Price, Profit and Discount.',
            'formula': 'MP / CP = (100 + P%) / (100 − D%)  |  If D = 0%, then MP = SP',
            'trick': '⚡ Golden Ratio: For 20% profit after 10% discount, MP/CP = 120/90 = 4/3 in 1 line!',
          },
          {
            'level': 'LEVEL 4 • FULL SPRINT (ALL 8 TYPES)',
            'title': '8 Types Verified Mixed PYQ Sprint',
            'desc': 'Rapid-fire randomized mix of all 142 verified PYQs across SSC, Railway & Banking.',
            'formula': 'All 8 Types: Initial & Final, No Discount Given, True Savings',
            'trick': '⚡ Speed Blitz: Solve exam-level questions with 5-second mental shortcuts!',
          },
        ];

      case TopicType.age:
        return [
          {
            'level': 'LEVEL 1 • FOUNDATION',
            'title': 'Basic Age Questions',
            'desc': 'Type I: Simple linear relations, sum and difference of ages.',
            'formula': 'Present Age = x | Age t years ago = x − t | Age t years hence = x + t',
            'trick': '⚡ Constant Difference: The age difference between two persons NEVER changes with time!',
          },
          {
            'level': 'LEVEL 2 • RATIOS & YEARS SHIFT',
            'title': 'Two Ratios & Years Ago / Hence',
            'desc': 'Types II & III: Ratio comparisons across past, present, and future.',
            'formula': 'Cross Multiplication: (a·k ± t) / (b·k ± t) = c / d',
            'trick': '⚡ Vertical Difference Method: Equalize unit difference between ratios to solve in 5 seconds!',
          },
          {
            'level': 'LEVEL 3 • MULTIPLES & EQUATIONS',
            'title': 'Years More or Less by Times',
            'desc': 'Type III: "Son was n times father\'s age" and product of ages.',
            'formula': 'Age₁ = n × Age₂ ± k',
            'trick': '⚡ Option Elimination: Check which option gives an integer age after adding/subtracting years!',
          },
          {
            'level': 'LEVEL 4 • FULL SPRINT (ALL 4 TYPES)',
            'title': 'All 57 Verified Age PYQs Sprint',
            'desc': 'Type IV & All Types: Rapid-fire randomized mix from SSC, Railway & Banking.',
            'formula': 'All 4 Verified Types: Complete Age Mastery',
            'trick': '⚡ Speed Blitz: Solve within 10 seconds by testing age options directly!',
          },
        ];

      case TopicType.average:
        return [
          {
            'level': 'LEVEL 1 • CONSECUTIVE NUMBERS',
            'title': 'Consecutive Natural, Even & Odd Numbers',
            'desc': 'Types I & II: Middle term property and symmetric spacing.',
            'formula': 'Avg of Arithmetic Series = (First + Last) / 2 = Exact Middle Term',
            'trick': '⚡ Middle Term Hack: For odd number of consecutive terms, average is directly the middle term!',
          },
          {
            'level': 'LEVEL 2 • JOINING & LEAVING',
            'title': 'Person Joining, Leaving & Replacement',
            'desc': 'Types IV & V: Deviation effect on group average.',
            'formula': 'New Weight = Old Avg ± (Change in Avg × New Total Members)',
            'trick': '⚡ Deviation Shortcut: Replaced Value = Removed Value + (Net Change × N)!',
          },
          {
            'level': 'LEVEL 3 • WEIGHTED & CRICKET',
            'title': 'Weighted Average & Cricket Batsman / Bowler',
            'desc': 'Types III, VI & VIII: Innings average, bowling average, and corrected wrong data.',
            'formula': 'Weighted Avg = (n₁A₁ + n₂A₂) / (n₁ + n₂) | Correct Avg = (Wrong Sum + Right − Wrong) / N',
            'trick': '⚡ Cricket Inning Hack: (Old Average) = (Score in nth inning) − (n × Increase in average)!',
          },
          {
            'level': 'LEVEL 4 • FULL SPRINT (ALL 11 TYPES)',
            'title': 'All 151 Verified Average PYQs Sprint',
            'desc': 'Types VII, IX, X, XI: Complete randomized speed drill across all 11 types.',
            'formula': 'All 11 Types: Ages, Numbers, Alligations & Miscellaneous',
            'trick': '⚡ Exam Blitz: Master net zero deviation (Σ deviation = 0) without large multiplications!',
          },
        ];

      case TopicType.boatStream:
        return [
          {
            'level': 'LEVEL 1 • STILL WATER & STREAM',
            'title': 'Basic Questions (Downstream & Upstream)',
            'desc': 'Type I: Still water speed u and stream speed v.',
            'formula': 'Downstream D = u + v | Upstream U = u − v | u = (D + U)/2 | v = (D − U)/2',
            'trick': '⚡ Half-Sum & Half-Diff: Speed in still water is half the sum; stream speed is half the difference!',
          },
          {
            'level': 'LEVEL 2 • TOTAL TIME & DISTANCE',
            'title': 'Two Speeds & Total Time Given',
            'desc': 'Types II & III: Round trip distance and time relations.',
            'formula': 'Distance D = [(u² − v²) / (2u)] × Total Time (t)',
            'trick': '⚡ Round Trip Formula: D = (u² − v²)t / (2u). Direct 1-step solution without forming equations!',
          },
          {
            'level': 'LEVEL 3 • TWO TIMES & TWICE UPSTREAM',
            'title': 'Two Times Given & Simultaneous Conditions',
            'desc': 'Types IV & V: Multi-leg journeys and linear elimination.',
            'formula': 'd₁/U + d₂/D = t₁  and  d₃/U + d₄/D = t₂',
            'trick': '⚡ HCF Factor Trick: Downstream speed D is always a common factor of downstream distances!',
          },
          {
            'level': 'LEVEL 4 • FULL SPRINT (ALL 6 TYPES)',
            'title': 'All 68 Verified Boat & Stream PYQs',
            'desc': 'Type VI & All: Comprehensive rapid speed test for SSC & Railway.',
            'formula': 'All 6 Types: Complete River & Flow Speed Mastery',
            'trick': '⚡ Speed Blitz: Solve river problems in under 15 seconds!',
          },
        ];

      case TopicType.compoundInterest:
        return [
          {
            'level': 'LEVEL 1 • 2 & 3 YEARS COMPOUNDING',
            'title': 'CI for 2, 3 & 4 Years & Half-Yearly',
            'desc': 'Types I, II & III: Effective rate method and successive percentage.',
            'formula': '2-Yr Net Rate = 2R + (R²/100)% | Half-yearly: Rate = R/2, Time = 2T',
            'trick': '⚡ 2-Year Ratio: (2 : 1) Tree Method. 3-Year Ratio: (3 : 3 : 1) for instant CI!',
          },
          {
            'level': 'LEVEL 2 • CI VS SI DIFFERENCE',
            'title': 'Difference Between CI and SI (2 & 3 Years)',
            'desc': 'Types V & VI: Direct difference formulas tested in almost every SSC paper.',
            'formula': '2-Yr Diff = P × (R / 100)² | 3-Yr Diff = P × (R / 100)² × (300 + R) / 100',
            'trick': '⚡ P(R/100)² Shortcut: If 2-year difference is ₹D, D = P(R/100)² directly gives P or R!',
          },
          {
            'level': 'LEVEL 3 • N TIMES & EQUAL AMOUNTS',
            'title': 'N Times After T Years & Equal Amounts',
            'desc': 'Types VII, VIII & IX: Geometric compounding growth rate.',
            'formula': 'If Amount becomes N times in T yrs, it becomes N^k times in (k × T) yrs!',
            'trick': '⚡ Power Rule: If money doubles in 3 years, it becomes 8 (2³) times in 3 × 3 = 9 years!',
          },
          {
            'level': 'LEVEL 4 • FULL SPRINT & INSTALLMENTS',
            'title': 'All 149 Verified CI PYQs Sprint',
            'desc': 'Types X, XI: Equal annual installments and mixed multi-year problems.',
            'formula': 'P = x/(1 + R/100) + x/(1 + R/100)² | All 11 Types',
            'trick': '⚡ Installment Hack: Check option divisible by (100 + R) to find the installment directly!',
          },
        ];

      case TopicType.coordinateGeometry:
        return [
          {
            'level': 'LEVEL 1 • DISTANCE & MIDPOINT',
            'title': 'Distance Formula & Midpoint',
            'desc': 'Types I & II: Distance between two points and center of line segment.',
            'formula': 'd = √[(x₂ − x₁)² + (y₂ − y₁)²] | M = ((x₁ + x₂)/2, (y₁ + y₂)/2)',
            'trick': '⚡ Triplet Shortcut: If Δx = 3 and Δy = 4, distance is 5 immediately without squaring!',
          },
          {
            'level': 'LEVEL 2 • SECTION & CENTROID',
            'title': 'Section Formula & Triangle Centroid',
            'desc': 'Types III & IV: Ratio division by axes and intersection of medians.',
            'formula': 'Ratio by x-axis = −y₁ : y₂ | Centroid G = ((Σx)/3, (Σy)/3)',
            'trick': '⚡ Axis Ratio Hack: x-axis divides in ratio −y₁/y₂; y-axis divides in ratio −x₁/x₂!',
          },
          {
            'level': 'LEVEL 3 • SLOPE & DISTANCES',
            'title': 'Slope, Parallel Distance & Perpendicular',
            'desc': 'Types V, VI & VII: Line gradients and distances.',
            'formula': 'Slope m = −a/b | Parallel d = |c₁ − c₂| / √(a² + b²) | Perp d = |ax₁ + by₁ + c| / √(a² + b²)',
            'trick': '⚡ Perpendicular Condition: m₁ × m₂ = −1 (Negative Reciprocal)!',
          },
          {
            'level': 'LEVEL 4 • FULL SPRINT (ALL 12 TYPES)',
            'title': 'All 115 Verified Coordinate Geometry PYQs',
            'desc': 'Types VIII to XII: Shoelace Area, Incenter, Orthocenter, Reflections & Graph.',
            'formula': 'Origin Shift Area: ½ |x₁y₂ − x₂y₁| | Reflection in x=k: (2k − x, y)',
            'trick': '⚡ 5-Second Area Hack: Shift one point to (0,0) and take cross product!',
          },
        ];

      case TopicType.dataInterpretation:
        return [
          {
            'level': 'LEVEL 1 • PIE CHARTS',
            'title': 'Pie Chart (Degrees & Percentages)',
            'desc': 'Type I: 360° to 100% conversions and central angle calculations.',
            'formula': '1% = 3.6° | Central Angle = (Value / Total) × 360°',
            'trick': '⚡ 3.6° Factor: Multiply % by 3.6 to get degrees; divide degrees by 3.6 to get %!',
          },
          {
            'level': 'LEVEL 2 • LINE & BAR GRAPHS',
            'title': 'Line Graphs & Bar Graphs',
            'desc': 'Types II & III: Trend analysis, % increase/decrease across consecutive years.',
            'formula': '% Growth = [(Final − Initial) / Initial] × 100',
            'trick': '⚡ Visual Height Ratio: Compare bars directly to avoid summing raw multi-digit numbers!',
          },
          {
            'level': 'LEVEL 3 • TABULAR DIAGRAMS',
            'title': 'Tabular DI (Multi-Column)',
            'desc': 'Type IV: Complex multi-variable tabular data with ratios and averages.',
            'formula': 'Row Sum / Column Sum & Ratio Comparison',
            'trick': '⚡ Rounded Deviation: Round numbers to nearest 10 or 100 for 5-second approximations!',
          },
          {
            'level': 'LEVEL 4 • FULL SPRINT (ALL 4 TYPES)',
            'title': 'All 52 Verified DI PYQs Sprint',
            'desc': 'Full rapid DI exam simulation for SSC CGL, CHSL, Railway & Banking.',
            'formula': 'All 4 Authentic DI Types: Pie, Bar, Line & Table',
            'trick': '⚡ Speed Blitz: Solve calculation-heavy DI questions by eliminating with unit digits!',
          },
        ];

      case TopicType.geometry:
        return [
          {
            'level': 'LEVEL 1 • LINES & ANGLES',
            'title': 'Lines, Angles & Complementary / Supplementary',
            'desc': 'Types I & II: Transversals, parallel lines and angle properties.',
            'formula': 'Comp: A + B = 90° | Supp: A + B = 180° | Vertically Opp Angles Equal',
            'trick': '⚡ Z-Angle Hack: Alternate interior angles along parallel lines are always equal (Z-shape)!',
          },
          {
            'level': 'LEVEL 2 • TRIANGLES & SIMILARITY',
            'title': 'Triangles, Sine/Cosine Rule & Similarity',
            'desc': 'Types III to VI: Thales theorem, similarity ratios, and area ratios.',
            'formula': 'Area₁ / Area₂ = (Side₁ / Side₂)² = (Height₁ / Height₂)² = (Median₁ / Median₂)²!',
            'trick': '⚡ Area Squares Side: If sides are in ratio 2:3, area is in ratio 4:9!',
          },
          {
            'level': 'LEVEL 3 • CIRCLES & QUADRILATERALS',
            'title': 'Circles, Tangents & Quadrilaterals',
            'desc': 'Types IX & X: Secant-tangent theorem, cyclic quadrilaterals, chords.',
            'formula': 'PA × PB = PT² | Cyclic Quad: Opposite Angles Sum = 180°',
            'trick': '⚡ Tangent-Secant: (Outside × Whole) = Tangent² (PA · PB = PT²)!',
          },
          {
            'level': 'LEVEL 4 • FULL SPRINT (ALL 11 TYPES)',
            'title': 'All 173 Verified Geometry PYQs Sprint',
            'desc': 'Types VII, VIII, XI: Centroids, Orthocenter, Incenter, Regular Polygons & Misc.',
            'formula': 'Polygon Diagonals = n(n − 3)/2 | Sum of Interior Angles = (n − 2) × 180°',
            'trick': '⚡ Exam Blitz: Master standard SSC geometry theorems in under 15 seconds!',
          },
        ];

      case TopicType.linearCircularRace:
        return [
          {
            'level': 'LEVEL 1 • LINEAR RACE HEADSTARTS',
            'title': 'Linear Race (Distance & Time Headstarts)',
            'desc': 'Type I: "A beats B by x meters" or "A gives B a start of t seconds".',
            'formula': 'Time Taken by A = Time Taken by B (when starting together)',
            'trick': '⚡ Ratio Method: Speed Ratio A:B = Distance A : Distance B (for same time)!',
          },
          {
            'level': 'LEVEL 2 • CIRCULAR RACE',
            'title': 'Circular Track Race (Same & Opposite Direction)',
            'desc': 'Type II: Meeting at starting point & meeting anywhere on circular track.',
            'formula': 'First Meet at Start = LCM(L/v₁, L/v₂) | First Meet Anywhere = L / Relative Speed',
            'trick': '⚡ Relative Speed: Same direction (v₁ − v₂), Opposite direction (v₁ + v₂)!',
          },
          {
            'level': 'LEVEL 3 • DEAD HEATS & COMPLEX RUNS',
            'title': 'Dead Heats, Multi-Runner & Scaling',
            'desc': 'Types I & II: 3-runner races (A, B, C) where A beats B and B beats C.',
            'formula': 'Compound Ratio: (Speed A / Speed B) × (Speed B / Speed C) = Speed A / Speed C',
            'trick': '⚡ Continuous Ratio: Write A:B and B:C to find A:C in 1 line!',
          },
          {
            'level': 'LEVEL 4 • FULL SPRINT (ALL 50 PYQS)',
            'title': 'All 50 Verified Race PYQs Sprint',
            'desc': 'Complete verified Linear & Circular Race question bank.',
            'formula': 'All Race Scenarios: Speed, Distance & Time Mastery',
            'trick': '⚡ Speed Blitz: Master track race problems without equations!',
          },
        ];

      case TopicType.mixtureAlligation:
        return [
          {
            'level': 'LEVEL 1 • BASIC ALLIGATION',
            'title': 'Rule of Alligation & Price Blending',
            'desc': 'Types I & IV: Cross-subtraction method for mixing two varieties.',
            'formula': 'Ratio (Cheaper : Dearer) = (d − m) : (m − c)',
            'trick': '⚡ Cross Difference: Subtract diagonally to get quantity ratio in 3 seconds!',
          },
          {
            'level': 'LEVEL 2 • ADDING & REMOVING',
            'title': 'Adding or Removing from a Mixture',
            'desc': 'Type II: Changing one component while other remains unchanged.',
            'formula': 'Constant Component: Quantity₁ × %₁ = Quantity₂ × %₂',
            'trick': '⚡ Unchanged Component Rule: Equate the ingredient that was NEVER added or removed!',
          },
          {
            'level': 'LEVEL 3 • REPLACEMENT FORMULA',
            'title': 'Successive Replacement of Liquid',
            'desc': 'Type III: Drawing out x liters and replacing with water n times.',
            'formula': 'Remaining Liquid / Initial Total = [1 − (x / C)]^n',
            'trick': '⚡ (1 − x/C)^n Formula: After 2 replacements of 10L from 100L, Remaining = 100 × (9/10)² = 81L!',
          },
          {
            'level': 'LEVEL 4 • FULL SPRINT (ALL 6 TYPES)',
            'title': 'All 98 Verified Mixture PYQs Sprint',
            'desc': 'Types V & VI: Mixed vessels, profit/loss mixtures and 100% verified bank.',
            'formula': 'All 6 Verified Types: Complete Mixture & Alligation Mastery',
            'trick': '⚡ Exam Blitz: Solve multi-vessel questions with direct ratio LCM balancing!',
          },
        ];

      case TopicType.partnership:
        return [
          {
            'level': 'LEVEL 1 • SIMPLE PARTNERSHIP',
            'title': 'Capital × Time Profit Ratio',
            'desc': 'Type I: Basic investment for equal and unequal time periods.',
            'formula': 'Profit Ratio = (C₁ × T₁) : (C₂ × T₂) : (C₃ × T₃)',
            'trick': '⚡ Golden Rule: Profit is ALWAYS distributed in the ratio of (Capital × Time)!',
          },
          {
            'level': 'LEVEL 2 • JOINING & LEAVING',
            'title': 'Partners Joining, Leaving or Altering Capital',
            'desc': 'Type II: Changing investment mid-year.',
            'formula': 'Effective Capital = (C₁ × m₁) + (C₂ × m₂)',
            'trick': '⚡ Month-Weighting: Multiply each capital amount by the exact months it remained invested!',
          },
          {
            'level': 'LEVEL 3 • WORKING PARTNER & DONATIONS',
            'title': 'Managing Partner Salary & Charity Donations',
            'desc': 'Types III & IV: Active partner commission and net divisible profit.',
            'formula': 'Divisible Profit = Total Profit − Salary − Donation',
            'trick': '⚡ Deduct First: Deduct management fee and charity before applying capital ratio!',
          },
          {
            'level': 'LEVEL 4 • FULL SPRINT (ALL 5 TYPES)',
            'title': 'All 53 Verified Partnership PYQs Sprint',
            'desc': 'Type V & All: Complete randomized partnership drill.',
            'formula': 'All 5 Types: Complete Partnership Mastery',
            'trick': '⚡ Speed Blitz: Solve partnership profit sharing within 10 seconds!',
          },
        ];

      case TopicType.permutationCombination:
        return [
          {
            'level': 'LEVEL 1 • FUNDAMENTAL COUNTING & PERMUTATION',
            'title': 'Arrangements (nPr) & Word Problems',
            'desc': 'Type I: Factorial rules, vowel together, and letter arrangements.',
            'formula': 'nPr = n! / (n − r)! | Arrangements with repeats = n! / (p! · q!)',
            'trick': '⚡ Tie Together (String Method): When vowels must stay together, treat them as 1 single block!',
          },
          {
            'level': 'LEVEL 2 • COMBINATIONS (nCr)',
            'title': 'Selections (nCr) & Team Formation',
            'desc': 'Type II: Committee selection, card hands, handshakes and geometry diagonals.',
            'formula': 'nCr = n! / [r! × (n − r)!] | Diagonals = n(n − 3)/2 | Handshakes = n(n − 1)/2',
            'trick': '⚡ Handshake Formula: n(n − 1)/2! 10 people shake hands = 10 × 9 / 2 = 45 handshakes!',
          },
          {
            'level': 'LEVEL 3 • AT LEAST / AT MOST CONDITIONS',
            'title': 'Conditional Selections (At Least One)',
            'desc': 'Types I & II: Complementary counting (Total − None).',
            'formula': 'At Least One = Total Cases − No One Included',
            'trick': '⚡ Subtract the Opposite: Calculating "none" and subtracting from total is 5× faster!',
          },
          {
            'level': 'LEVEL 4 • FULL SPRINT (ALL 34 PYQS)',
            'title': 'All 34 Verified P & C PYQs Sprint',
            'desc': 'Complete verified Permutations & Combinations bank.',
            'formula': 'All Types: Arrangements & Selections Mastery',
            'trick': '⚡ Speed Blitz: Solve P&C questions with mental factorials!',
          },
        ];

      case TopicType.pipeCistern:
        return [
          {
            'level': 'LEVEL 1 • INLETS & OUTLETS',
            'title': 'Complete Filling or Emptying',
            'desc': 'Type I: Positive and negative work efficiencies.',
            'formula': 'Total Work = LCM of times | Net Efficiency = Inlets − Outlets',
            'trick': '⚡ Negative Sign Hack: Always treat emptying pipes as negative efficiency (−)!',
          },
          {
            'level': 'LEVEL 2 • CLOSING AFTER SOME TIME',
            'title': 'Pipes Closed Mid-Way & Alternate Hours',
            'desc': 'Types II & III: Sequential operation and alternating filling.',
            'formula': 'Remaining Work / Remaining Efficiency = Extra Time',
            'trick': '⚡ Pair Efficiency: In alternate hours, find work done in 2-hour cycles first!',
          },
          {
            'level': 'LEVEL 3 • LEAKAGE & CAPACITY',
            'title': 'Leak in Tank & Tank Capacity (Liters)',
            'desc': 'Types IV, V & VI: Finding volume given rate of flow per minute.',
            'formula': 'Capacity = (Time taken by emptying pipe in mins) × (Flow rate in L/min)',
            'trick': '⚡ Capacity Rule: First find time taken by the leak pipe alone, then multiply by flow rate!',
          },
          {
            'level': 'LEVEL 4 • FULL SPRINT (ALL 6 TYPES)',
            'title': 'All 81 Verified Pipe & Cistern PYQs',
            'desc': 'All 6 Types: Complete randomized pipe & cistern speed test.',
            'formula': 'All 6 Verified Types: Complete Cistern & Tank Mastery',
            'trick': '⚡ Speed Blitz: Solve tank problems in under 15 seconds with LCM unit capacity!',
          },
        ];

      case TopicType.probability:
        return [
          {
            'level': 'LEVEL 1 • COINS & DICE',
            'title': 'Coins & Single / Double Dice',
            'desc': 'Types I, II & III: Sample spaces 2^n and 6^n.',
            'formula': 'P(E) = n(E) / n(S) | Sum of 2 dice: 7 is most probable (6/36 = 1/6)',
            'trick': '⚡ 2-Dice Sum Pyramid: Sum 2➔1, 3➔2, 4➔3, 5➔4, 6➔5, 7➔6, 8➔5, 9➔4, 10➔3, 11➔2, 12➔1!',
          },
          {
            'level': 'LEVEL 2 • CARDS & COLORED BALLS',
            'title': 'Pack of 52 Cards & Marbles in Urn',
            'desc': 'Types IV & V: Red/Black, Face cards, Aces and without replacement.',
            'formula': 'P(Ball) = Fav Balls / Total Balls | P(A and B) = P(A) × P(B|A)',
            'trick': '⚡ Face Cards: 12 face cards (4 Jack, 4 Queen, 4 King) in 52 cards ➔ 12/52 = 3/13!',
          },
          {
            'level': 'LEVEL 3 • SET THEORY & AT LEAST ONE',
            'title': 'Addition Theorem & Independent Events',
            'desc': 'Types VI & VII: P(A ∪ B) = P(A) + P(B) − P(A ∩ B).',
            'formula': 'P(At least 1) = 1 − P(None) | Independent: P(A ∩ B) = P(A) × P(B)',
            'trick': '⚡ Complement Hack: P(At least one hit) = 1 − P(Both miss)!',
          },
          {
            'level': 'LEVEL 4 • FULL SPRINT (ALL 7 TYPES)',
            'title': 'All 79 Verified Probability PYQs',
            'desc': 'All 7 Types: Complete randomized probability speed drill.',
            'formula': 'All 7 Verified Types: Complete Probability Mastery',
            'trick': '⚡ Exam Blitz: Master probability shortcuts without exhaustive tree diagrams!',
          },
        ];

      case TopicType.train:
        return [
          {
            'level': 'LEVEL 1 • POLES & POSTS',
            'title': 'Train Crossing Stationary Points',
            'desc': 'Types I & II: Distance is train length (L). Speed in m/s = km/h × 5/18.',
            'formula': 'Time = Length of Train / Speed  |  D = L1 + L2 (Platforms)',
            'trick': '⚡ Zero-Length Shortcut: A pole, man, or signal tree has 0 distance! Only train length counts.',
          },
          {
            'level': 'LEVEL 2 • PLATFORMS & BRIDGES',
            'title': 'Platforms, Bridges & Tunnels',
            'desc': 'Type II: Train crossing stationary objects of finite length.',
            'formula': 'Time = (Train Length + Platform Length) / Train Speed',
            'trick': '⚡ Platform Diff: When a train crosses two platforms, (L1 − L2) / (T1 − T2) = Speed directly!',
          },
          {
            'level': 'LEVEL 3 • RELATIVE SPEED',
            'title': 'Two Trains (Same & Opposite Directions)',
            'desc': 'Types III & IV: Relative speed S1 + S2 (opposite) or S1 − S2 (same).',
            'formula': 'Opposite: (L1 + L2) / (S1 + S2)  |  Same: (L1 + L2) / (S1 − S2)',
            'trick': '⚡ Lengths Always Add: (L1 + L2) is ALWAYS positive in numerator, only speeds add or subtract!',
          },
          {
            'level': 'LEVEL 4 • FULL SPRINT (ALL 6 TYPES)',
            'title': 'All 72 Verified Train PYQs',
            'desc': 'Complete randomized train speed drill covering all exam patterns.',
            'formula': 'All 6 Verified Types: Comprehensive Train Mastery',
            'trick': '⚡ Exam Blitz: Master conversion (5/18 and 18/5) mentally without pen & paper!',
          },
        ];

      case TopicType.timeSpeedDistance:
        return [
          {
            'level': 'LEVEL 1 • CONVERSIONS & MOTION',
            'title': 'Basic Motion & Unit Conversions',
            'desc': 'Types I, II & III: km/h ↔ m/s conversions and constant speed motion.',
            'formula': '1 km/h = 5/18 m/s  |  Distance = Speed × Time',
            'trick': '⚡ Table of 18 & 5: 18 km/h = 5 m/s, 36 km/h = 10 m/s, 54 km/h = 15 m/s, 72 km/h = 20 m/s!',
          },
          {
            'level': 'LEVEL 2 • AVERAGE SPEED & STOPPAGE',
            'title': 'Average Speed & Stoppage Minutes',
            'desc': 'Types IV, V & VI: Equal distances, harmonic mean, and stoppage time per hour.',
            'formula': 'Avg Speed = 2xy / (x + y)  |  Stoppage = (Fast − Slow) / Fast × 60 min',
            'trick': '⚡ Stoppage Hack: Stoppage per hour is ALWAYS difference in speeds divided by speed without stoppage!',
          },
          {
            'level': 'LEVEL 3 • LATE/EARLY & DISTANCE FORMULA',
            'title': 'Late vs Early & Proportional Speeds',
            'desc': 'Types VII, VIII, IX & X: Product over difference distance formula.',
            'formula': 'D = (S1 × S2 / |S1 − S2|) × (ΔT in hours)',
            'trick': '⚡ Late/Early Time Delta: (Late + Early) ➔ ADD times. (Late + Late) or (Early + Early) ➔ SUBTRACT!',
          },
          {
            'level': 'LEVEL 4 • FULL SPRINT (ALL 10 TYPES)',
            'title': 'All 154 Verified TSD PYQs',
            'desc': 'Complete randomized Time, Speed & Distance PYQ mastery sprint.',
            'formula': 'All 10 Verified Types: Complete TSD Mastery',
            'trick': '⚡ Speed Blitz: Solve complex travel problems using inverse speed-time ratio!',
          },
        ];

      case TopicType.timeAndWork:
        return [
          {
            'level': 'LEVEL 1 • INDIVIDUAL WORK & LCM',
            'title': 'Basic Work Units & Joint Working',
            'desc': 'Types I, II & III: Total work as LCM of individual times.',
            'formula': 'Total Work = LCM(T1, T2)  |  Efficiency = Work / Time',
            'trick': '⚡ LCM Method: Never use 1/x fractions! Assume total work = LCM and work in whole integer units.',
          },
          {
            'level': 'LEVEL 2 • LEAVING & ALTERNATE DAYS',
            'title': 'Leaving Mid-Way & Alternate Working',
            'desc': 'Types IV, V & VI: Work done before/after departure and 2-day cycles.',
            'formula': 'Left Days Before: Add imaginary work  |  Left Days After: Subtract completed work',
            'trick': '⚡ Leaving Before Hack: If person leaves 3 days BEFORE completion, ADD their 3 days work to total!',
          },
          {
            'level': 'LEVEL 3 • MDH FORMULA & WAGES',
            'title': 'Men, Women, Boys & Wage Division',
            'desc': 'Types VII, VIII, IX, X & XI: MDH / W chain rule and efficiency wages.',
            'formula': '(M1 × D1 × H1) / W1 = (M2 × D2 × H2) / W2  |  Wages ∝ Efficiency',
            'trick': '⚡ MDH Rule: Men, Days, Hours on top; Work (rupees, walls, toys) ALWAYS in denominator!',
          },
          {
            'level': 'LEVEL 4 • FULL SPRINT (ALL 11 TYPES)',
            'title': 'All 183 Verified Time & Work PYQs',
            'desc': 'Complete randomized Time & Work speed practice bank.',
            'formula': 'All 11 Verified Types: Complete Work & Efficiency Mastery',
            'trick': '⚡ Exam Blitz: Master alternate days and efficiency ratios in 10 seconds!',
          },
        ];

      case TopicType.surdsIndices:
        return [
          {
            'level': 'LEVEL 1 • LAWS OF EXPONENTS',
            'title': 'Product, Quotient & Power of Powers',
            'desc': 'Type I: Exponent rules a^m × a^n, (a^m)^n and fractional powers.',
            'formula': 'a^m × a^n = a^(m+n)  |  a^m / a^n = a^(m−n)  |  a^(−n) = 1/a^n',
            'trick': '⚡ Base Equivalence: When bases are equal (a^x = a^y), powers must be equal (x = y)!',
          },
          {
            'level': 'LEVEL 2 • INFINITE RADICALS',
            'title': 'Infinite Nested Surds',
            'desc': 'Type I: √(x√(x√(x...))) and √(x + √(x + √(x...))).',
            'formula': '√(x√(x...)) = x  |  √(x + √(x...)) = consecutive factors larger factor',
            'trick': '⚡ Consecutive Factor Hack: For √(12 + √(12...)), factor 12 = 3 × 4. Plus gives 4, minus gives 3!',
          },
          {
            'level': 'LEVEL 3 • COMPARISON & RATIONALIZATION',
            'title': 'Comparing Surds & Conjugate Rationalization',
            'desc': 'Type II: LCM of radical indices and (√a − √b) conjugate multiplier.',
            'formula': 'LCM of roots  |  1 / (√a + √b) = (√a − √b) / (a − b)',
            'trick': '⚡ Surd Comparison: Equalize radical orders by taking LCM of root degrees (2, 3, 4, 6)!',
          },
          {
            'level': 'LEVEL 4 • FULL SPRINT (ALL 43 PYQS)',
            'title': 'All 43 Verified Surds & Indices PYQs',
            'desc': 'Complete surds, powers, and infinite radicals mastery drill.',
            'formula': 'Complete Surds & Indices Bank',
            'trick': '⚡ Speed Blitz: Spot difference of squares in denominator for instant rationalization!',
          },
        ];

      case TopicType.statistics:
        return [
          {
            'level': 'LEVEL 1 • RANGE & MEAN',
            'title': 'Range, Arithmetic Mean & Weighted Mean',
            'desc': 'Types I & II: Spread and central tendency of raw and frequency data.',
            'formula': 'Range = Maximum − Minimum  |  Mean (X̄) = Σx / n',
            'trick': '⚡ Range Speed Hack: Scan only highest and lowest numbers, ignore everything in between!',
          },
          {
            'level': 'LEVEL 2 • MEDIAN & MODE',
            'title': 'Ordered Median & Highest Frequency Mode',
            'desc': 'Types III & IV: Positional middle value and most repeated observation.',
            'formula': 'Odd n: ((n+1)/2)th term  |  Even n: Average of (n/2)th and (n/2 + 1)th terms',
            'trick': '⚡ Median Order: Always sort observations in ascending order first before counting!',
          },
          {
            'level': 'LEVEL 3 • EMPIRICAL RELATION & VARIANCE',
            'title': 'Mode = 3 Median − 2 Mean & Standard Deviation',
            'desc': 'Types V, VI, VII & VIII: Karl Pearson empirical relation and dispersion.',
            'formula': 'Mode = 3 Median − 2 Mean  |  Variance = Σ(x − X̄)² / n  |  SD (σ) = √Variance',
            'trick': '⚡ Empirical 3-2-1 Hook: Mode (4 letters) = 3 Median (6 letters) − 2 Mean (4 letters)!',
          },
          {
            'level': 'LEVEL 4 • FULL SPRINT (ALL 8 TYPES)',
            'title': 'All 86 Verified Statistics PYQs',
            'desc': 'Complete randomized statistics drill with all SSC/Railway patterns.',
            'formula': 'All 8 Verified Types: Complete Statistics Mastery',
            'trick': '⚡ Exam Blitz: Direct substitution in Mode = 3M − 2X̄ solves 90% of exam questions in 5s!',
          },
        ];

      case TopicType.simplification:
        return [
          {
            'level': 'LEVEL 1 • VBODMAS ORDER',
            'title': 'Vinculum & Standard Operator Precedence',
            'desc': 'Types I & II: V-B-O-D-M-A-S strictly from left to right.',
            'formula': 'V (Bar) ➔ B (Brackets) ➔ O (Of / Orders) ➔ D (÷) ➔ M (×) ➔ A (+) ➔ S (−)',
            'trick': '⚡ Vinculum First: Bar bracket (a − b) above numbers MUST be calculated before any minus signs!',
          },
          {
            'level': 'LEVEL 2 • NESTED BRACKETS & FRACTIONS',
            'title': 'Nested (), {}, [] & Continued Fractions',
            'desc': 'Types III & IV: Inside-out evaluation and ladder fractions 1/(1 + 1/x).',
            'formula': 'Evaluate () round ➔ {} curly ➔ [] square brackets',
            'trick': '⚡ Ladder Shortcut: Start at bottom-most step of continued fraction and invert upward!',
          },
          {
            'level': 'LEVEL 3 • ALGEBRAIC IDENTITIES IN ARITHMETIC',
            'title': 'Identities (a³+b³, a³−b³, (a+b)²−(a−b)²)',
            'desc': 'Types V, VI & VII: Large number cancellation through algebra.',
            'formula': '(a³ + b³) / (a² − ab + b²) = a + b  |  (a + b)² − (a − b)² = 4ab',
            'trick': '⚡ Pattern Spotting: Never multiply three-digit decimals! Always recognize algebraic cancellation.',
          },
          {
            'level': 'LEVEL 4 • FULL SPRINT (ALL 7 TYPES)',
            'title': 'All 83 Verified Simplification PYQs',
            'desc': 'Complete randomized simplification & VBODMAS speed test.',
            'formula': 'All 7 Verified Types: Complete VBODMAS Mastery',
            'trick': '⚡ Speed Blitz: Calculate division and multiplication simultaneously left-to-right!',
          },
        ];

      case TopicType.simpleInterest:
        return [
          {
            'level': 'LEVEL 1 • DIRECT SI & AMOUNT',
            'title': 'Core SI = PRT / 100 & Amount Formula',
            'desc': 'Types I, II & III: Principal, rate percent per annum, and total amount.',
            'formula': 'SI = (P × R × T) / 100  |  Amount = P + SI = P(1 + RT/100)',
            'trick': '⚡ Effective Rate: SI is purely linear! R% for T years = (R × T)% of Principal.',
          },
          {
            'level': 'LEVEL 2 • TIMES SUM PATTERNS',
            'title': 'Sum Becomes "n Times" in T Years',
            'desc': 'Types IV, V & VI: Money doubles, triples, or becomes n times.',
            'formula': 'R = (n − 1) / T × 100%  |  T = (n − 1) / R × 100',
            'trick': '⚡ n − 1 Hack: If sum triples (3x), Interest is 2x! Rate = 2 / T × 100%.',
          },
          {
            'level': 'LEVEL 3 • RATE CHANGES & SPLIT PRINCIPAL',
            'title': 'Rate Variations & Equal Amount Schemes',
            'desc': 'Types VII, VIII, IX & X: Delta R increases and splitting P into parts.',
            'formula': 'ΔSI = P × ΔR × T / 100  |  P1 : P2 = (1 / R1·T1) : (1 / R2·T2)',
            'trick': '⚡ Rate Diff Trick: Never compute two separate SIs! Just multiply P by difference in rates.',
          },
          {
            'level': 'LEVEL 4 • FULL SPRINT (ALL 10 TYPES)',
            'title': 'All 138 Verified Simple Interest PYQs',
            'desc': 'Complete randomized SI practice bank covering all competitive patterns.',
            'formula': 'All 10 Verified Types: Complete Simple Interest Mastery',
            'trick': '⚡ Exam Blitz: Linear interest allows instant ratio breakdown without algebra!',
          },
        ];

      case TopicType.ratioProportion:
        return [
          {
            'level': 'LEVEL 1 • COMBINING RATIOS (A:B:C:D)',
            'title': 'Combining Split Ratios & Continued Proportions',
            'desc': 'Types I & II: Merging A:B, B:C and C:D into single continuous ratio.',
            'formula': 'A:B = a:b, B:C = c:d ➔ A:B:C = (a·c) : (b·c) : (b·d)',
            'trick': '⚡ N-Method: Multiply downwards (a×c), cross (b×c), downwards (b×d) for instant A:B:C!',
          },
          {
            'level': 'LEVEL 2 • PROPORTIONALS (MEAN, 3RD, 4TH)',
            'title': 'Mean, Third & Fourth Proportional',
            'desc': 'Types III, IV & V: Continued proportions and geometric extremes.',
            'formula': 'Mean = √(a · b)  |  Third = b² / a  |  Fourth = (b · c) / a',
            'trick': '⚡ Direct Formulas: Mean Proportional is square root of product; 3rd is square of second ÷ first!',
          },
          {
            'level': 'LEVEL 3 • COINS & INCOME-EXPENDITURE',
            'title': 'Coins in Bag & Cross Multiplication Method',
            'desc': 'Types VI, VII & VIII: Value ratios and income − expenditure = savings.',
            'formula': 'Total Coins Value = Σ(Count Ratio × Coin Value)  |  Cross Multiplication',
            'trick': '⚡ Coin Unit Value: Multiply ratio of coins by rupee value (₹1=1, 50p=0.5, 25p=0.25) to get value units!',
          },
          {
            'level': 'LEVEL 4 • FULL SPRINT (ALL 8 TYPES)',
            'title': 'All 142 Verified Ratio & Proportion PYQs',
            'desc': 'Complete randomized Ratio & Proportion PYQ mastery sprint.',
            'formula': 'All 8 Verified Types: Complete Ratio Mastery',
            'trick': '⚡ Speed Blitz: Solve income-savings problems via cross multiplication in under 15 seconds!',
          },
        ];

      case TopicType.algebra:
        return [
          {
            'level': 'LEVEL 1 • IDENTITIES & EXPANSIONS',
            'title': 'Squares, Cubes & Higher Powers (a ± b)²',
            'desc': 'Difference of squares, perfect square trinomials & power expansions.',
            'formula': 'a² − b² = (a+b)(a−b)  |  (a+b)³ = a³ + b³ + 3ab(a+b)',
            'trick': '⚡ Identity Reflex: (a+b)² − (a−b)² = 4ab saves 20 seconds of expansion!',
          },
          {
            'level': 'LEVEL 2 • RECIPROCALS (x + 1/x)',
            'title': 'Reciprocal Powers 2, 3, 5, 7 Patterns',
            'desc': 'x + 1/x = k shortcuts for squaring, cubing, and cascading.',
            'formula': 'x² + 1/x² = k² − 2  |  x³ + 1/x³ = k³ − 3k',
            'trick': '⚡ k-Formula: For power 5, use (x²+1/x²)(x³+1/x³) − (x+1/x)!',
          },
          {
            'level': 'LEVEL 3 • EQUATIONS & ROOTS',
            'title': 'Linear, Quadratic & Conditional a³+b³+c³ = 3abc',
            'desc': 'Root relations, factor theorem and zero-sum conditionals.',
            'formula': 'If a + b + c = 0 ➔ a³ + b³ + c³ = 3abc',
            'trick': '⚡ Zero-Sum Trick: Always check if terms sum to 0 before expanding cubic expressions!',
          },
          {
            'level': 'LEVEL 4 • FULL ALGEBRA SPRINT',
            'title': 'All 113 Verified SSC CGL 2026 PYQs',
            'desc': 'Complete randomized 2026 Tier-1 Algebra PYQ mastery sprint.',
            'formula': 'All 53 Shifts CGL 2026 Algebra Coverage',
            'trick': '⚡ Speed Blitz: Substitute small integer values (e.g. x=1 or a=b=1) to eliminate 3 options!',
          },
        ];

      case TopicType.mensuration:
        return [
          {
            'level': 'LEVEL 1 • 2D PLANE FIGURES',
            'title': 'Rectangle, Square, Triangle, Circle & Pathways',
            'desc': 'Perimeter, area, inradius, circumradius and outer/inner paths.',
            'formula': 'Rectangle = l×b  |  Circle = πr²  |  Heron\'s Formula',
            'trick': '⚡ 11-Divisibility Check: Areas involving π (22/7) are almost always multiples of 11!',
          },
          {
            'level': 'LEVEL 2 • 3D CYLINDER & CONE',
            'title': 'Cylinder, Hollow Cylinder, Cone & Frustum',
            'desc': 'Curved surface area, total surface area, slant height & volume.',
            'formula': 'Cylinder V = πr²h  |  Cone V = ⅓πr²h  |  l = √(r² + h²)',
            'trick': '⚡ Triplet Slant Height: Radius and height usually form Pythagorean triplets (3-4-5, 5-12-13)!',
          },
          {
            'level': 'LEVEL 3 • 3D SPHERE, CUBE & CUBOID',
            'title': 'Sphere, Hemisphere, Cube & Cuboid Solids',
            'desc': 'Solid and hollow spheres, hemisphere bowls and space diagonals.',
            'formula': 'Sphere V = ⁴⁄₃πr³  |  Hemisphere CSA = 2πr²  |  Cube d = a√3',
            'trick': '⚡ Melting & Recasting: Volume remains invariant when recasting solids!',
          },
          {
            'level': 'LEVEL 4 • FULL MENSURATION SPRINT',
            'title': 'All 209 Verified SSC CGL 2026 2D/3D PYQs',
            'desc': 'Complete randomized 2026 Tier-1 Mensuration PYQ mastery sprint.',
            'formula': 'All 53 Shifts CGL 2026 Mensuration Coverage',
            'trick': '⚡ Speed Blitz: Combine 11-divisibility with unit digit checks for instant 5-second answers!',
          },
        ];

      default:
        return [
          {
            'level': 'LEVEL 1 • FOUNDATION',
            'title': 'Core Standard Drill',
            'desc': 'Foundational questions to build speed and accuracy.',
            'formula': 'Standard competitive exam formulation',
            'trick': '⚡ Focus on 5-second rapid mental calculation.',
          },
        ];
    }
  }

  // -------------------------------------------------------------
  // QUESTION GENERATION ENGINE (CATEGORY TARGETED)
  // -------------------------------------------------------------
  List<QuestionModel> _getQuestionsForCategory(int categoryIndex, int count) {
    switch (widget.type) {
      case TopicType.fractions:
        return _generateFractionCategoryQuestions(categoryIndex, count);

      case TopicType.triples:
        return _generateTriplesCategoryQuestions(categoryIndex, count);

      case TopicType.divisibility:
        final all = List<QuestionModel>.from(DivisibilityRulesConceptData.questions)..shuffle();
        return all.take(count).toList();
      case TopicType.age:
        return _getAgeCategoryQuestions(categoryIndex, count);

      case TopicType.average:
        return _getAverageCategoryQuestions(categoryIndex, count);

      case TopicType.boatStream:
        return _getBoatStreamCategoryQuestions(categoryIndex, count);

      case TopicType.compoundInterest:
        return _getCompoundInterestCategoryQuestions(categoryIndex, count);

      case TopicType.coordinateGeometry:
        return _getCoordinateGeometryCategoryQuestions(categoryIndex, count);

      case TopicType.dataInterpretation:
        return _getDataInterpretationCategoryQuestions(categoryIndex, count);

      case TopicType.geometry:
        return _getGeometryCategoryQuestions(categoryIndex, count);

      case TopicType.lcmHcf:
        return _getLcmHcfCategoryQuestions(categoryIndex, count);

      case TopicType.linearCircularRace:
        return _getRaceCategoryQuestions(categoryIndex, count);

      case TopicType.mixtureAlligation:
        return _getMixtureAlligationCategoryQuestions(categoryIndex, count);

      case TopicType.numberSystem:
        return _getNumberSystemCategoryQuestions(categoryIndex, count);

      case TopicType.partnership:
        return _getPartnershipCategoryQuestions(categoryIndex, count);

      case TopicType.permutationCombination:
        return _getPermutationCombinationCategoryQuestions(categoryIndex, count);

      case TopicType.pipeCistern:
        return _getPipeCisternCategoryQuestions(categoryIndex, count);

      case TopicType.probability:
        return _getProbabilityCategoryQuestions(categoryIndex, count);


      case TopicType.squareRootSurds:
        final all = List<QuestionModel>.from(SquareRootSurdsConceptData.questions)..shuffle();
        return all.take(count).toList();

      case TopicType.trigonometry:
        final all = [
          ...TrigonometryPyqData.allQuestions,
          ...TrigonometrySolutionsData.questions,
        ]..shuffle();
        return all.take(count).toList();

      case TopicType.algebra:
        final all = List<QuestionModel>.from(AlgebraPyqData.allQuestions)..shuffle();
        return all.take(count).toList();

      case TopicType.mensuration:
        final all = List<QuestionModel>.from(MensurationPyqData.allQuestions)..shuffle();
        return all.take(count).toList();

      case TopicType.percentage:
        return _getPercentageCategoryQuestions(categoryIndex, count);

      case TopicType.profitLoss:
        return _getProfitLossCategoryQuestions(categoryIndex, count);

      case TopicType.discount:
        return _getDiscountCategoryQuestions(categoryIndex, count);

      case TopicType.train:
        return _getTrainCategoryQuestions(categoryIndex, count);

      case TopicType.timeSpeedDistance:
        return _getTimeSpeedDistanceCategoryQuestions(categoryIndex, count);

      case TopicType.timeAndWork:
        return _getTimeWorkCategoryQuestions(categoryIndex, count);

      case TopicType.surdsIndices:
        return _getSurdsIndicesCategoryQuestions(categoryIndex, count);

      case TopicType.statistics:
        return _getStatisticsCategoryQuestions(categoryIndex, count);

      case TopicType.simplification:
        return _getSimplificationCategoryQuestions(categoryIndex, count);

      case TopicType.simpleInterest:
        return _getSimpleInterestCategoryQuestions(categoryIndex, count);

      case TopicType.ratioProportion:
        return _getRatioProportionCategoryQuestions(categoryIndex, count);

      default:
        return DynamicQuestionEngine.generateUniqueQuestions(type: widget.type, count: count);
    }
  }

  List<QuestionModel> _getPercentageCategoryQuestions(int categoryIndex, int count) {
    List<QuestionModel> pool;
    if (categoryIndex == 0) {
      pool = PercentagePyqData.allQuestions
          .where((q) => q.topicId == 'type_i' || q.topicId == 'type_ii')
          .toList();
    } else if (categoryIndex == 1) {
      pool = PercentagePyqData.allQuestions
          .where((q) => q.topicId == 'type_iii' || q.topicId == 'type_iv' || q.topicId == 'type_viii')
          .toList();
    } else if (categoryIndex == 2) {
      pool = PercentagePyqData.allQuestions
          .where((q) => q.topicId == 'type_vii' || q.topicId == 'type_ix' || q.topicId == 'type_x' || q.topicId == 'type_xiii')
          .toList();
    } else {
      pool = List<QuestionModel>.from(PercentagePyqData.allQuestions);
    }
    if (pool.isEmpty) pool = List<QuestionModel>.from(PercentagePyqData.allQuestions);
    pool.shuffle();
    return pool.take(count).toList();
  }

  List<QuestionModel> _getProfitLossCategoryQuestions(int categoryIndex, int count) {
    List<QuestionModel> pool;
    if (categoryIndex == 0) {
      pool = ProfitLossPyqData.allQuestions
          .where((q) => q.topicId == 'type_i' || q.topicId == 'type_ii' || q.topicId == 'type_iii')
          .toList();
    } else if (categoryIndex == 1) {
      pool = ProfitLossPyqData.allQuestions
          .where((q) => q.topicId == 'type_iv' || q.topicId == 'type_vi' || q.topicId == 'type_viii')
          .toList();
    } else if (categoryIndex == 2) {
      pool = ProfitLossPyqData.allQuestions
          .where((q) => q.topicId == 'type_xi' || q.topicId == 'type_xii' || q.topicId == 'type_xv')
          .toList();
    } else {
      pool = List<QuestionModel>.from(ProfitLossPyqData.allQuestions);
    }
    if (pool.isEmpty) pool = List<QuestionModel>.from(ProfitLossPyqData.allQuestions);
    pool.shuffle();
    return pool.take(count).toList();
  }

  List<QuestionModel> _getDiscountCategoryQuestions(int categoryIndex, int count) {
    List<QuestionModel> pool;
    if (categoryIndex == 0) {
      pool = DiscountPyqData.allQuestions
          .where((q) => q.topicId == 'type_i' || q.topicId == 'type_ii' || q.topicId == 'type_iii')
          .toList();
    } else if (categoryIndex == 1) {
      pool = DiscountPyqData.allQuestions
          .where((q) => q.topicId == 'type_iv')
          .toList();
    } else if (categoryIndex == 2) {
      pool = DiscountPyqData.allQuestions
          .where((q) => q.topicId == 'type_v' || q.topicId == 'type_vi' || q.topicId == 'type_vii')
          .toList();
    } else {
      pool = List<QuestionModel>.from(DiscountPyqData.allQuestions);
    }
    if (pool.isEmpty) pool = List<QuestionModel>.from(DiscountPyqData.allQuestions);
    pool.shuffle();
    return pool.take(count).toList();
  }


  List<QuestionModel> _getAgeCategoryQuestions(int categoryIndex, int count) {
    List<QuestionModel> pool;
    if (categoryIndex == 0) {
      pool = AgePyqData.allQuestions.where((q) => q.topicId == 'type_i').toList();
    } else if (categoryIndex == 1) {
      pool = AgePyqData.allQuestions.where((q) => q.topicId == 'type_ii').toList();
    } else if (categoryIndex == 2) {
      pool = AgePyqData.allQuestions.where((q) => q.topicId == 'type_iii').toList();
    } else {
      pool = List<QuestionModel>.from(AgePyqData.allQuestions);
    }
    if (pool.isEmpty) pool = List<QuestionModel>.from(AgePyqData.allQuestions);
    pool.shuffle();
    return pool.take(count).toList();
  }

  List<QuestionModel> _getAverageCategoryQuestions(int categoryIndex, int count) {
    List<QuestionModel> pool;
    if (categoryIndex == 0) {
      pool = AveragePyqData.allQuestions.where((q) => q.topicId == 'type_i' || q.topicId == 'type_ii').toList();
    } else if (categoryIndex == 1) {
      pool = AveragePyqData.allQuestions.where((q) => q.topicId == 'type_iv' || q.topicId == 'type_v').toList();
    } else if (categoryIndex == 2) {
      pool = AveragePyqData.allQuestions.where((q) => q.topicId == 'type_iii' || q.topicId == 'type_vi' || q.topicId == 'type_viii').toList();
    } else {
      pool = List<QuestionModel>.from(AveragePyqData.allQuestions);
    }
    if (pool.isEmpty) pool = List<QuestionModel>.from(AveragePyqData.allQuestions);
    pool.shuffle();
    return pool.take(count).toList();
  }

  List<QuestionModel> _getBoatStreamCategoryQuestions(int categoryIndex, int count) {
    List<QuestionModel> pool;
    if (categoryIndex == 0) {
      pool = BoatStreamPyqData.allQuestions.where((q) => q.topicId == 'type_i').toList();
    } else if (categoryIndex == 1) {
      pool = BoatStreamPyqData.allQuestions.where((q) => q.topicId == 'type_ii' || q.topicId == 'type_iii').toList();
    } else if (categoryIndex == 2) {
      pool = BoatStreamPyqData.allQuestions.where((q) => q.topicId == 'type_iv' || q.topicId == 'type_v').toList();
    } else {
      pool = List<QuestionModel>.from(BoatStreamPyqData.allQuestions);
    }
    if (pool.isEmpty) pool = List<QuestionModel>.from(BoatStreamPyqData.allQuestions);
    pool.shuffle();
    return pool.take(count).toList();
  }

  List<QuestionModel> _getCompoundInterestCategoryQuestions(int categoryIndex, int count) {
    List<QuestionModel> pool;
    if (categoryIndex == 0) {
      pool = CompoundInterestPyqData.allQuestions.where((q) => q.topicId == 'type_i' || q.topicId == 'type_ii' || q.topicId == 'type_iii').toList();
    } else if (categoryIndex == 1) {
      pool = CompoundInterestPyqData.allQuestions.where((q) => q.topicId == 'type_v' || q.topicId == 'type_vi').toList();
    } else if (categoryIndex == 2) {
      pool = CompoundInterestPyqData.allQuestions.where((q) => q.topicId == 'type_iv' || q.topicId == 'type_vii' || q.topicId == 'type_viii' || q.topicId == 'type_ix').toList();
    } else {
      pool = List<QuestionModel>.from(CompoundInterestPyqData.allQuestions);
    }
    if (pool.isEmpty) pool = List<QuestionModel>.from(CompoundInterestPyqData.allQuestions);
    pool.shuffle();
    return pool.take(count).toList();
  }

  List<QuestionModel> _getCoordinateGeometryCategoryQuestions(int categoryIndex, int count) {
    List<QuestionModel> pool;
    if (categoryIndex == 0) {
      pool = CoordinateGeometryPyqData.allQuestions.where((q) => q.topicId == 'type_i' || q.topicId == 'type_ii').toList();
    } else if (categoryIndex == 1) {
      pool = CoordinateGeometryPyqData.allQuestions.where((q) => q.topicId == 'type_iii' || q.topicId == 'type_iv').toList();
    } else if (categoryIndex == 2) {
      pool = CoordinateGeometryPyqData.allQuestions.where((q) => q.topicId == 'type_v' || q.topicId == 'type_vi' || q.topicId == 'type_vii').toList();
    } else {
      pool = List<QuestionModel>.from(CoordinateGeometryPyqData.allQuestions);
    }
    if (pool.isEmpty) pool = List<QuestionModel>.from(CoordinateGeometryPyqData.allQuestions);
    pool.shuffle();
    return pool.take(count).toList();
  }

  List<QuestionModel> _getDataInterpretationCategoryQuestions(int categoryIndex, int count) {
    List<QuestionModel> pool;
    if (categoryIndex == 0) {
      pool = DataInterpretationPyqData.allQuestions.where((q) => q.topicId == 'type_i').toList();
    } else if (categoryIndex == 1) {
      pool = DataInterpretationPyqData.allQuestions.where((q) => q.topicId == 'type_ii' || q.topicId == 'type_iii').toList();
    } else if (categoryIndex == 2) {
      pool = DataInterpretationPyqData.allQuestions.where((q) => q.topicId == 'type_iv').toList();
    } else {
      pool = List<QuestionModel>.from(DataInterpretationPyqData.allQuestions);
    }
    if (pool.isEmpty) pool = List<QuestionModel>.from(DataInterpretationPyqData.allQuestions);
    pool.shuffle();
    return pool.take(count).toList();
  }

  List<QuestionModel> _getGeometryCategoryQuestions(int categoryIndex, int count) {
    List<QuestionModel> pool;
    if (categoryIndex == 0) {
      pool = GeometryPyqData.allQuestions.where((q) => q.topicId == 'type_i' || q.topicId == 'type_ii').toList();
    } else if (categoryIndex == 1) {
      pool = GeometryPyqData.allQuestions.where((q) => q.topicId == 'type_iii' || q.topicId == 'type_iv' || q.topicId == 'type_v' || q.topicId == 'type_vi').toList();
    } else if (categoryIndex == 2) {
      pool = GeometryPyqData.allQuestions.where((q) => q.topicId == 'type_ix' || q.topicId == 'type_x').toList();
    } else {
      pool = List<QuestionModel>.from(GeometryPyqData.allQuestions);
    }
    if (pool.isEmpty) pool = List<QuestionModel>.from(GeometryPyqData.allQuestions);
    pool.shuffle();
    return pool.take(count).toList();
  }

  List<QuestionModel> _getLcmHcfCategoryQuestions(int categoryIndex, int count) {
    List<QuestionModel> pool;
    if (categoryIndex == 0) {
      pool = LcmHcfPyqData.allQuestions.where((q) => q.topicId == 'type_i' || q.topicId == 'type_ii').toList();
    } else if (categoryIndex == 1) {
      pool = LcmHcfPyqData.allQuestions.where((q) => q.topicId == 'type_iii' || q.topicId == 'type_iv').toList();
    } else if (categoryIndex == 2) {
      pool = LcmHcfPyqData.allQuestions.where((q) => q.topicId == 'type_v' || q.topicId == 'type_vi' || q.topicId == 'type_vii').toList();
    } else {
      pool = List<QuestionModel>.from(LcmHcfPyqData.allQuestions);
    }
    if (pool.isEmpty) pool = List<QuestionModel>.from(LcmHcfPyqData.allQuestions);
    pool.shuffle();
    return pool.take(count).toList();
  }

  List<QuestionModel> _getRaceCategoryQuestions(int categoryIndex, int count) {
    List<QuestionModel> pool;
    if (categoryIndex == 0) {
      pool = RacePyqData.allQuestions.where((q) => q.topicId == 'type_i').toList();
    } else if (categoryIndex == 1) {
      pool = RacePyqData.allQuestions.where((q) => q.topicId == 'type_ii').toList();
    } else if (categoryIndex == 2) {
      pool = RacePyqData.allQuestions.where((q) => q.topicId == 'type_i' || q.topicId == 'type_ii').toList();
    } else {
      pool = List<QuestionModel>.from(RacePyqData.allQuestions);
    }
    if (pool.isEmpty) pool = List<QuestionModel>.from(RacePyqData.allQuestions);
    pool.shuffle();
    return pool.take(count).toList();
  }

  List<QuestionModel> _getMixtureAlligationCategoryQuestions(int categoryIndex, int count) {
    List<QuestionModel> pool;
    if (categoryIndex == 0) {
      pool = MixtureAlligationPyqData.allQuestions.where((q) => q.topicId == 'type_i' || q.topicId == 'type_iv').toList();
    } else if (categoryIndex == 1) {
      pool = MixtureAlligationPyqData.allQuestions.where((q) => q.topicId == 'type_ii').toList();
    } else if (categoryIndex == 2) {
      pool = MixtureAlligationPyqData.allQuestions.where((q) => q.topicId == 'type_iii').toList();
    } else {
      pool = List<QuestionModel>.from(MixtureAlligationPyqData.allQuestions);
    }
    if (pool.isEmpty) pool = List<QuestionModel>.from(MixtureAlligationPyqData.allQuestions);
    pool.shuffle();
    return pool.take(count).toList();
  }

  List<QuestionModel> _getNumberSystemCategoryQuestions(int categoryIndex, int count) {
    List<QuestionModel> pool;
    if (categoryIndex == 0) {
      pool = NumberSystemPyqData.allQuestions.where((q) => q.topicId == 'type_i' || q.topicId == 'type_iv').toList();
    } else if (categoryIndex == 1) {
      pool = NumberSystemPyqData.allQuestions.where((q) => q.topicId == 'type_ii' || q.topicId == 'type_iii').toList();
    } else if (categoryIndex == 2) {
      pool = NumberSystemPyqData.allQuestions.where((q) => q.topicId == 'type_v' || q.topicId == 'type_vi' || q.topicId == 'type_vii' || q.topicId == 'type_viii').toList();
    } else {
      pool = List<QuestionModel>.from(NumberSystemPyqData.allQuestions);
    }
    if (pool.isEmpty) pool = List<QuestionModel>.from(NumberSystemPyqData.allQuestions);
    pool.shuffle();
    return pool.take(count).toList();
  }

  List<QuestionModel> _getPartnershipCategoryQuestions(int categoryIndex, int count) {
    List<QuestionModel> pool;
    if (categoryIndex == 0) {
      pool = PartnershipPyqData.allQuestions.where((q) => q.topicId == 'type_i').toList();
    } else if (categoryIndex == 1) {
      pool = PartnershipPyqData.allQuestions.where((q) => q.topicId == 'type_ii').toList();
    } else if (categoryIndex == 2) {
      pool = PartnershipPyqData.allQuestions.where((q) => q.topicId == 'type_iii' || q.topicId == 'type_iv').toList();
    } else {
      pool = List<QuestionModel>.from(PartnershipPyqData.allQuestions);
    }
    if (pool.isEmpty) pool = List<QuestionModel>.from(PartnershipPyqData.allQuestions);
    pool.shuffle();
    return pool.take(count).toList();
  }

  List<QuestionModel> _getPermutationCombinationCategoryQuestions(int categoryIndex, int count) {
    List<QuestionModel> pool;
    if (categoryIndex == 0) {
      pool = PermutationCombinationPyqData.allQuestions.where((q) => q.topicId == 'type_i').toList();
    } else if (categoryIndex == 1) {
      pool = PermutationCombinationPyqData.allQuestions.where((q) => q.topicId == 'type_ii').toList();
    } else if (categoryIndex == 2) {
      pool = PermutationCombinationPyqData.allQuestions;
    } else {
      pool = List<QuestionModel>.from(PermutationCombinationPyqData.allQuestions);
    }
    if (pool.isEmpty) pool = List<QuestionModel>.from(PermutationCombinationPyqData.allQuestions);
    pool.shuffle();
    return pool.take(count).toList();
  }

  List<QuestionModel> _getPipeCisternCategoryQuestions(int categoryIndex, int count) {
    List<QuestionModel> pool;
    if (categoryIndex == 0) {
      pool = PipeCisternPyqData.allQuestions.where((q) => q.topicId == 'type_i').toList();
    } else if (categoryIndex == 1) {
      pool = PipeCisternPyqData.allQuestions.where((q) => q.topicId == 'type_ii' || q.topicId == 'type_iii').toList();
    } else if (categoryIndex == 2) {
      pool = PipeCisternPyqData.allQuestions.where((q) => q.topicId == 'type_iv' || q.topicId == 'type_v' || q.topicId == 'type_vi').toList();
    } else {
      pool = List<QuestionModel>.from(PipeCisternPyqData.allQuestions);
    }
    if (pool.isEmpty) pool = List<QuestionModel>.from(PipeCisternPyqData.allQuestions);
    pool.shuffle();
    return pool.take(count).toList();
  }

  List<QuestionModel> _getProbabilityCategoryQuestions(int categoryIndex, int count) {
    List<QuestionModel> pool;
    if (categoryIndex == 0) {
      pool = ProbabilityPyqData.allQuestions.where((q) => q.topicId == 'type_i' || q.topicId == 'type_ii' || q.topicId == 'type_iii').toList();
    } else if (categoryIndex == 1) {
      pool = ProbabilityPyqData.allQuestions.where((q) => q.topicId == 'type_iv' || q.topicId == 'type_v').toList();
    } else if (categoryIndex == 2) {
      pool = ProbabilityPyqData.allQuestions.where((q) => q.topicId == 'type_vi' || q.topicId == 'type_vii').toList();
    } else {
      pool = List<QuestionModel>.from(ProbabilityPyqData.allQuestions);
    }
    if (pool.isEmpty) pool = List<QuestionModel>.from(ProbabilityPyqData.allQuestions);
    pool.shuffle();
    return pool.take(count).toList();
  }

  List<QuestionModel> _getTrainCategoryQuestions(int categoryIndex, int count) {
    List<QuestionModel> pool;
    if (categoryIndex == 0) {
      pool = TrainPyqData.allQuestions.where((q) => q.topicId == 'type_i' || q.topicId == 'type_ii').toList();
    } else if (categoryIndex == 1) {
      pool = TrainPyqData.allQuestions.where((q) => q.topicId == 'type_iii' || q.topicId == 'type_iv').toList();
    } else if (categoryIndex == 2) {
      pool = TrainPyqData.allQuestions.where((q) => q.topicId == 'type_v' || q.topicId == 'type_vi').toList();
    } else {
      pool = List<QuestionModel>.from(TrainPyqData.allQuestions);
    }
    if (pool.isEmpty) pool = List<QuestionModel>.from(TrainPyqData.allQuestions);
    pool.shuffle();
    return pool.take(count).toList();
  }

  List<QuestionModel> _getTimeSpeedDistanceCategoryQuestions(int categoryIndex, int count) {
    List<QuestionModel> pool;
    if (categoryIndex == 0) {
      pool = TimeSpeedDistancePyqData.allQuestions.where((q) => q.topicId == 'type_i' || q.topicId == 'type_ii' || q.topicId == 'type_iii').toList();
    } else if (categoryIndex == 1) {
      pool = TimeSpeedDistancePyqData.allQuestions.where((q) => q.topicId == 'type_iv' || q.topicId == 'type_v' || q.topicId == 'type_vi').toList();
    } else if (categoryIndex == 2) {
      pool = TimeSpeedDistancePyqData.allQuestions.where((q) => q.topicId == 'type_vii' || q.topicId == 'type_viii' || q.topicId == 'type_ix' || q.topicId == 'type_x').toList();
    } else {
      pool = List<QuestionModel>.from(TimeSpeedDistancePyqData.allQuestions);
    }
    if (pool.isEmpty) pool = List<QuestionModel>.from(TimeSpeedDistancePyqData.allQuestions);
    pool.shuffle();
    return pool.take(count).toList();
  }

  List<QuestionModel> _getTimeWorkCategoryQuestions(int categoryIndex, int count) {
    List<QuestionModel> pool;
    if (categoryIndex == 0) {
      pool = TimeWorkPyqData.allQuestions.where((q) => q.topicId == 'type_i' || q.topicId == 'type_ii' || q.topicId == 'type_iii').toList();
    } else if (categoryIndex == 1) {
      pool = TimeWorkPyqData.allQuestions.where((q) => q.topicId == 'type_iv' || q.topicId == 'type_v' || q.topicId == 'type_vi').toList();
    } else if (categoryIndex == 2) {
      pool = TimeWorkPyqData.allQuestions.where((q) => q.topicId == 'type_vii' || q.topicId == 'type_viii' || q.topicId == 'type_ix' || q.topicId == 'type_x' || q.topicId == 'type_xi').toList();
    } else {
      pool = List<QuestionModel>.from(TimeWorkPyqData.allQuestions);
    }
    if (pool.isEmpty) pool = List<QuestionModel>.from(TimeWorkPyqData.allQuestions);
    pool.shuffle();
    return pool.take(count).toList();
  }

  List<QuestionModel> _getSurdsIndicesCategoryQuestions(int categoryIndex, int count) {
    List<QuestionModel> pool;
    if (categoryIndex == 0) {
      pool = SurdsIndicesPyqData.allQuestions.where((q) => q.topicId == 'type_i').toList();
    } else if (categoryIndex == 1) {
      pool = SurdsIndicesPyqData.allQuestions.where((q) => q.topicId == 'type_ii').toList();
    } else if (categoryIndex == 2) {
      pool = SurdsIndicesPyqData.allQuestions.where((q) => q.topicId == 'type_i' || q.topicId == 'type_ii').toList();
    } else {
      pool = List<QuestionModel>.from(SurdsIndicesPyqData.allQuestions);
    }
    if (pool.isEmpty) pool = List<QuestionModel>.from(SurdsIndicesPyqData.allQuestions);
    pool.shuffle();
    return pool.take(count).toList();
  }

  List<QuestionModel> _getStatisticsCategoryQuestions(int categoryIndex, int count) {
    List<QuestionModel> pool;
    if (categoryIndex == 0) {
      pool = StatisticsPyqData.allQuestions.where((q) => q.topicId == 'type_i' || q.topicId == 'type_ii').toList();
    } else if (categoryIndex == 1) {
      pool = StatisticsPyqData.allQuestions.where((q) => q.topicId == 'type_iii' || q.topicId == 'type_iv').toList();
    } else if (categoryIndex == 2) {
      pool = StatisticsPyqData.allQuestions.where((q) => q.topicId == 'type_v' || q.topicId == 'type_vi' || q.topicId == 'type_vii' || q.topicId == 'type_viii').toList();
    } else {
      pool = List<QuestionModel>.from(StatisticsPyqData.allQuestions);
    }
    if (pool.isEmpty) pool = List<QuestionModel>.from(StatisticsPyqData.allQuestions);
    pool.shuffle();
    return pool.take(count).toList();
  }

  List<QuestionModel> _getSimplificationCategoryQuestions(int categoryIndex, int count) {
    List<QuestionModel> pool;
    if (categoryIndex == 0) {
      pool = SimplificationPyqData.allQuestions.where((q) => q.topicId == 'type_i' || q.topicId == 'type_ii').toList();
    } else if (categoryIndex == 1) {
      pool = SimplificationPyqData.allQuestions.where((q) => q.topicId == 'type_iii' || q.topicId == 'type_iv').toList();
    } else if (categoryIndex == 2) {
      pool = SimplificationPyqData.allQuestions.where((q) => q.topicId == 'type_v' || q.topicId == 'type_vi' || q.topicId == 'type_vii').toList();
    } else {
      pool = List<QuestionModel>.from(SimplificationPyqData.allQuestions);
    }
    if (pool.isEmpty) pool = List<QuestionModel>.from(SimplificationPyqData.allQuestions);
    pool.shuffle();
    return pool.take(count).toList();
  }

  List<QuestionModel> _getSimpleInterestCategoryQuestions(int categoryIndex, int count) {
    List<QuestionModel> pool;
    if (categoryIndex == 0) {
      pool = SimpleInterestPyqData.allQuestions.where((q) => q.topicId == 'type_i' || q.topicId == 'type_ii' || q.topicId == 'type_iii').toList();
    } else if (categoryIndex == 1) {
      pool = SimpleInterestPyqData.allQuestions.where((q) => q.topicId == 'type_iv' || q.topicId == 'type_v' || q.topicId == 'type_vi').toList();
    } else if (categoryIndex == 2) {
      pool = SimpleInterestPyqData.allQuestions.where((q) => q.topicId == 'type_vii' || q.topicId == 'type_viii' || q.topicId == 'type_ix' || q.topicId == 'type_x').toList();
    } else {
      pool = List<QuestionModel>.from(SimpleInterestPyqData.allQuestions);
    }
    if (pool.isEmpty) pool = List<QuestionModel>.from(SimpleInterestPyqData.allQuestions);
    pool.shuffle();
    return pool.take(count).toList();
  }

  List<QuestionModel> _getRatioProportionCategoryQuestions(int categoryIndex, int count) {
    List<QuestionModel> pool;
    if (categoryIndex == 0) {
      pool = RatioProportionPyqData.allQuestions.where((q) => q.topicId == 'type_i' || q.topicId == 'type_ii').toList();
    } else if (categoryIndex == 1) {
      pool = RatioProportionPyqData.allQuestions.where((q) => q.topicId == 'type_iii' || q.topicId == 'type_iv' || q.topicId == 'type_v').toList();
    } else if (categoryIndex == 2) {
      pool = RatioProportionPyqData.allQuestions.where((q) => q.topicId == 'type_vi' || q.topicId == 'type_vii' || q.topicId == 'type_viii').toList();
    } else {
      pool = List<QuestionModel>.from(RatioProportionPyqData.allQuestions);
    }
    if (pool.isEmpty) pool = List<QuestionModel>.from(RatioProportionPyqData.allQuestions);
    pool.shuffle();
    return pool.take(count).toList();
  }

  List<QuestionModel> _generateFractionCategoryQuestions(int categoryIndex, int count) {
    final rnd = math.Random();
    final allTable = [
      {'f': '1/2', 'p': '50%', 'd': '0.5'},
      {'f': '1/3', 'p': '33.33%', 'd': '0.333'},
      {'f': '1/4', 'p': '25%', 'd': '0.25'},
      {'f': '1/5', 'p': '20%', 'd': '0.2'},
      {'f': '1/6', 'p': '16.67%', 'd': '0.167'},
      {'f': '1/7', 'p': '14.29%', 'd': '0.143'},
      {'f': '1/8', 'p': '12.5%', 'd': '0.125'},
      {'f': '1/9', 'p': '11.11%', 'd': '0.111'},
      {'f': '1/10', 'p': '10%', 'd': '0.1'},
      {'f': '1/11', 'p': '9.09%', 'd': '0.091'},
      {'f': '1/12', 'p': '8.33%', 'd': '0.083'},
      {'f': '1/13', 'p': '7.69%', 'd': '0.077'},
      {'f': '1/14', 'p': '7.14%', 'd': '0.071'},
      {'f': '1/15', 'p': '6.67%', 'd': '0.067'},
      {'f': '1/16', 'p': '6.25%', 'd': '0.0625'},
      {'f': '1/17', 'p': '5.88%', 'd': '0.059'},
      {'f': '1/18', 'p': '5.56%', 'd': '0.056'},
      {'f': '1/19', 'p': '5.26%', 'd': '0.053'},
      {'f': '1/20', 'p': '5%', 'd': '0.05'},
      {'f': '1/24', 'p': '4.17%', 'd': '0.042'},
      {'f': '1/25', 'p': '4%', 'd': '0.04'},
      {'f': '3/8', 'p': '37.5%', 'd': '0.375'},
      {'f': '5/8', 'p': '62.5%', 'd': '0.625'},
      {'f': '7/8', 'p': '87.5%', 'd': '0.875'},
      {'f': '2/3', 'p': '66.67%', 'd': '0.667'},
      {'f': '3/4', 'p': '75%', 'd': '0.75'},
      {'f': '4/5', 'p': '80%', 'd': '0.8'},
      {'f': '4/7', 'p': '57.14%', 'd': '0.571'},
      {'f': '5/6', 'p': '83.33%', 'd': '0.833'},
    ];

    List<Map<String, String>> subset;
    if (categoryIndex == 0) {
      // 1/2 to 1/10
      subset = allTable.take(9).toList();
    } else if (categoryIndex == 1) {
      // 1/11 to 1/25
      subset = allTable.sublist(9, 21);
    } else if (categoryIndex == 2) {
      // Multiples
      subset = allTable.sublist(21);
    } else {
      // All
      subset = allTable;
    }

    List<QuestionModel> questions = [];
    final pool = List<Map<String, String>>.from(subset)..shuffle(rnd);
    for (int i = 0; i < count; i++) {
      final item = pool[i % pool.length];
      final askDecimal = rnd.nextBool();
      final target = askDecimal ? item['d']! : item['p']!;

      final Set<String> opts = {target};
      while (opts.length < 4) {
        final other = allTable[rnd.nextInt(allTable.length)];
        opts.add(askDecimal ? other['d']! : other['p']!);
      }
      final listOpts = opts.toList()..shuffle(rnd);

      questions.add(
        QuestionModel(
          id: 'frac_drill_${categoryIndex}_$i',
          topicId: 'fractions',
          prompt: '${item['f']} in ${askDecimal ? 'decimal' : 'percentage'} = ?',
          correctAnswer: target,
          options: listOpts,
          explanation: '${item['f']} = ${item['p']} = ${item['d']}',
          examBadge: 'Speed Percentage Drill',
          difficulty: 1,
        ),
      );
    }
    return questions;
  }

  List<QuestionModel> _generateTriplesCategoryQuestions(int categoryIndex, int count) {
    final rnd = math.Random();
    final List<List<int>> baseTriples = [
      [3, 4, 5],
      [5, 12, 13],
      [7, 24, 25],
      [8, 15, 17],
      [9, 40, 41],
    ];
    final List<List<int>> higherTriples = [
      [11, 60, 61],
      [12, 35, 37],
      [13, 84, 85],
      [16, 63, 65],
      [20, 21, 29],
      [28, 45, 53],
    ];
    final List<List<int>> scaledTriples = [
      [6, 8, 10],
      [9, 12, 15],
      [12, 16, 20],
      [15, 20, 25],
      [10, 24, 26],
      [14, 48, 50],
      [16, 30, 34],
    ];

    List<List<int>> subset;
    if (categoryIndex == 0) {
      subset = baseTriples;
    } else if (categoryIndex == 1) {
      subset = higherTriples;
    } else if (categoryIndex == 2) {
      subset = scaledTriples;
    } else {
      subset = [...baseTriples, ...higherTriples, ...scaledTriples];
    }

    List<QuestionModel> questions = [];
    final pool = List<List<int>>.from(subset)..shuffle(rnd);
    for (int i = 0; i < count; i++) {
      final triple = pool[i % pool.length];
      final askHypo = rnd.nextBool();
      String prompt;
      String ans;

      if (askHypo) {
        prompt = 'In a right triangle with legs ${triple[0]} and ${triple[1]}, find Hypotenuse (कर्ण).';
        ans = '${triple[2]}';
      } else {
        prompt = 'In a right triangle with hypotenuse ${triple[2]} and one leg ${triple[0]}, find other leg.';
        ans = '${triple[1]}';
      }

      final int correctVal = int.parse(ans);
      final Set<String> opts = {ans};
      while (opts.length < 4) {
        final offset = (rnd.nextInt(5) + 1) * (rnd.nextBool() ? 1 : -1);
        final dummy = correctVal + offset;
        if (dummy > 0 && dummy != correctVal) {
          opts.add(dummy.toString());
        }
      }

      questions.add(
        QuestionModel(
          id: 'triple_drill_${categoryIndex}_$i',
          topicId: 'triples',
          prompt: prompt,
          correctAnswer: ans,
          options: opts.toList()..shuffle(rnd),
          explanation: 'Pythagorean Triplet: (${triple[0]}, ${triple[1]}, ${triple[2]}) where ${triple[0]}² + ${triple[1]}² = ${triple[2]}²',
          examBadge: 'Pythagorean Triplet Drill',
          difficulty: 1,
        ),
      );
    }
    return questions;
  }

  // -------------------------------------------------------------
  // LAUNCH PRACTICE QUIZ
  // -------------------------------------------------------------
  void _startDrill(int categoryIndex) {
    try {
      HapticFeedback.mediumImpact();
    } catch (_) {}

    final cat = _categories[categoryIndex];
    final categoryTitle = cat['title'] ?? 'Speed Drill';

    final questions = _getQuestionsForCategory(categoryIndex, _questionCount);

    final double? perQuestionSeconds = switch (_timerDifficulty) {
      QuizTimerDifficulty.easy => null,
      QuizTimerDifficulty.medium => 10.0,
      QuizTimerDifficulty.hard => 5.0,
    };
    final bool isTimed = _timerDifficulty != QuizTimerDifficulty.easy;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PracticeQuizScreen(
          topic: TopicModel(
            id: '${widget.type.name}_cat$categoryIndex',
            title: '$_topicTitle: $categoryTitle',
            subtitle: 'Targeted Speed Practice Drill',
            type: widget.type,
            iconName: 'calculate_rounded',
          ),
          customQuestions: questions,
          onRegenerateQuestions: () => _getQuestionsForCategory(categoryIndex, _questionCount),
          isTimed: isTimed,
          perQuestionSeconds: perQuestionSeconds,
          questionCount: _questionCount,
          initialUseNumpad: _timerDifficulty == QuizTimerDifficulty.hard,
        ),
      ),
    );
  }

  // -------------------------------------------------------------
  // UI BUILD
  // -------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final color = _themeColor;

    return Scaffold(
      backgroundColor: const Color(0xFF090D16),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white12),
            ),
            child: const Icon(Icons.arrow_back_ios_new_rounded, size: 16, color: Colors.white),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: color.withValues(alpha: 0.4)),
              ),
              child: Icon(_icon, color: color, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _topicTitle,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Hero Header Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    color.withValues(alpha: 0.22),
                    const Color(0xFF13192B),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: color.withValues(alpha: 0.35), width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.15),
                    blurRadius: 18,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [color, color.withValues(alpha: 0.6)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: color.withValues(alpha: 0.4),
                          blurRadius: 16,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        _symbol,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Select Drill Mode & Level',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _topicSubtitle,
                          style: TextStyle(fontSize: 11.5, color: Colors.white.withValues(alpha: 0.7), height: 1.3),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // 2. Quick Settings Bar (Questions Count & Timer Speed Mode)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF13192B),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.tune_rounded, color: Colors.white70, size: 16),
                      const SizedBox(width: 8),
                      const Text(
                        'Questions Count:',
                        style: TextStyle(color: Colors.white70, fontSize: 12.5, fontWeight: FontWeight.bold),
                      ),
                      const Spacer(),
                      _buildCountChip(10),
                      const SizedBox(width: 6),
                      _buildCountChip(20),
                      const SizedBox(width: 6),
                      _buildCountChip(30),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(color: Colors.white12, height: 1),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.speed_rounded, color: Colors.white70, size: 16),
                      const SizedBox(width: 8),
                      const Text(
                        'Speed Timer Pace:',
                        style: TextStyle(color: Colors.white70, fontSize: 12.5, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _buildTimerDifficultyButton(
                          difficulty: QuizTimerDifficulty.easy,
                          title: 'Easy',
                          sub: 'No Timer',
                          color: const Color(0xFF10B981),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildTimerDifficultyButton(
                          difficulty: QuizTimerDifficulty.medium,
                          title: 'Medium',
                          sub: '10s / Q',
                          color: const Color(0xFFF59E0B),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildTimerDifficultyButton(
                          difficulty: QuizTimerDifficulty.hard,
                          title: 'Hard',
                          sub: '5s / Q',
                          color: const Color(0xFFEF4444),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // 3. Section Title
            const Text(
              '🎯 Choose Practice Category & Start Drill:',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.white70, letterSpacing: 0.3),
            ),
            const SizedBox(height: 10),

            // 4. Category Cards
            ..._categories.asMap().entries.map((entry) {
              final idx = entry.key;
              final cat = entry.value;
              return _buildCategoryCard(idx, cat, color);
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryCard(int index, Map<String, String> cat, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF13192B),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.09)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Level badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: color.withValues(alpha: 0.4)),
            ),
            child: Text(
              cat['level'] ?? '',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w900,
                color: color,
                letterSpacing: 0.8,
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Title & Description
          Text(
            cat['title'] ?? '',
            style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w900, color: Colors.white),
          ),
          const SizedBox(height: 3),
          Text(
            cat['desc'] ?? '',
            style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.65), height: 1.3),
          ),
          const SizedBox(height: 12),

          // Formula Preview
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF0A0F1D),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white12),
            ),
            child: Text(
              cat['formula'] ?? '',
              style: TextStyle(
                fontSize: 12,
                fontFamily: 'monospace',
                fontWeight: FontWeight.w700,
                color: color,
                height: 1.35,
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Short Topper Trick
          if (cat['trick'] != null)
            Text(
              cat['trick']!,
              style: const TextStyle(fontSize: 11.5, color: Color(0xFFFBBF24), height: 1.3),
            ),
          const SizedBox(height: 14),

          // Start Drill CTA Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 3,
                shadowColor: color.withValues(alpha: 0.4),
              ),
              icon: const Icon(Icons.bolt_rounded, size: 18),
              label: Text(
                'Start Drill ($_questionCount Questions)',
                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w900, letterSpacing: 0.2),
              ),
              onPressed: () => _startDrill(index),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCountChip(int count) {
    final isSelected = _questionCount == count;
    final color = _themeColor;

    return InkWell(
      onTap: () => setState(() => _questionCount = count),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.22) : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isSelected ? color : Colors.white12),
        ),
        child: Text(
          '$count Qs',
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600,
            color: isSelected ? Colors.white : Colors.white60,
          ),
        ),
      ),
    );
  }

  Widget _buildTimerDifficultyButton({
    required QuizTimerDifficulty difficulty,
    required String title,
    required String sub,
    required Color color,
  }) {
    final isSelected = _timerDifficulty == difficulty;

    return InkWell(
      onTap: () => setState(() => _timerDifficulty = difficulty),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.2) : Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? color : Colors.white12,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: isSelected ? color : Colors.white70,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              sub,
              style: TextStyle(
                fontSize: 10,
                color: isSelected ? Colors.white : Colors.white38,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
