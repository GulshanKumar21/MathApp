import '../models/concept_formula_model.dart';
import '../models/math_models.dart';
import 'number_system_concept_data.dart';
import 'divisibility_rules_concept_data.dart';
import 'lcm_hcf_concept_data.dart';

final List<ConceptFormulaModel> numberSystemConceptFormulas = [
  // Concept 1: Classification & Types of Numbers
  ConceptFormulaModel(
    id: 'num_sys_classification',
    pillar: ConceptPillar.numberSystem,
    title: 'Concept 1: Classification & Types of Numbers (संख्याओं का वर्गीकरण)',
    subtitle: 'Natural, Whole, Integers, Prime, Co-prime & Rational Numbers',
    formula: 'Natural: {1,2,3...} | Whole: {0,1,2...} | Prime: Exactly 2 factors | 1–100 = 25 Primes',
    diagramType: 'none',
    keyConditions: [
      'Natural Numbers (प्राकृतिक संख्याएं): 1, 2, 3, 4, ... (all positive integers)',
      'Whole Numbers (पूर्ण संख्याएं): 0, 1, 2, 3, ... (starts with zero)',
      'Prime Numbers (अभाज्य संख्याएं): Numbers having exactly 2 distinct factors (1 and itself). 2 is the ONLY even prime number, and 1 is neither prime nor composite.',
      'Prime Count Anchor: 1 to 50 = 15 primes | 51 to 100 = 10 primes | Total 1 to 100 = 25 primes.',
      'Co-prime Numbers (सह-अभाज्य): Two numbers a and b are co-prime if their HCF = 1 (e.g. 8 and 15).',
    ],
    explanation:
        'Numbers are categorized hierarchically into Real Numbers which branch into Rational (p/q, q≠0) and Irrational (non-terminating, non-repeating like √2, √3, π). Prime numbers are the building blocks of arithmetic. In competitive exams (SSC CGL/CHSL), direct questions are asked on prime counts between ranges, co-prime pairs, and parity of sums.',
    solvedExamples: [
      SolvedExampleModel(
        problem: 'How many prime numbers exist between 1 and 100?',
        steps: [
          'Step 1: Primes between 1 and 50 are 2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47 (Total = 15).',
          'Step 2: Primes between 51 and 100 are 53, 59, 61, 67, 71, 73, 79, 83, 89, 97 (Total = 10).',
          'Step 3: Total primes 1 to 100 = 15 + 10 = 25 primes.',
        ],
        answer: '25',
        shortcutTip: 'Memory Anchor: 1–50 = 15 primes, 51–100 = 10 primes. Total = 25!',
      ),
      SolvedExampleModel(
        problem: 'If p and q are prime numbers such that p + q = 99, find p × q.',
        steps: [
          'Step 1: The sum of two numbers is 99 (an odd number).',
          'Step 2: An odd number can only be formed by (Even + Odd).',
          'Step 3: The only even prime number in mathematics is 2! So p = 2.',
          'Step 4: q = 99 − 2 = 97 (which is a valid prime).',
          'Step 5: Product p × q = 2 × 97 = 194.',
        ],
        answer: '194',
        shortcutTip: 'Sum of two primes is ODD ⇒ One prime MUST BE 2!',
      ),
    ],
    practiceQuestions: [
      QuestionModel(
        id: 'num_class_q1',
        topicId: 'num_sys_classification',
        prompt: 'Which of the following is the smallest prime number? (निम्न में से सबसे छोटी अभाज्य संख्या कौन सी है?)',
        options: ['0', '1', '2', '3'],
        correctAnswer: '2',
        explanation: 'Shortcut: 2 is the smallest prime and the only even prime. 1 is neither prime nor composite.',
        difficulty: 1,
        examBadge: 'Basic Foundation',
      ),
      QuestionModel(
        id: 'num_class_q2',
        topicId: 'num_sys_classification',
        prompt: 'How many prime numbers are there between 50 and 100? (50 और 100 के बीच कुल कितनी अभाज्य संख्याएँ हैं?)',
        options: ['9', '10', '11', '12'],
        correctAnswer: '10',
        explanation: 'Shortcut: 1–50 has 15 primes, 51–100 has 10 primes. Total 1–100 is 25.',
        difficulty: 1,
        examBadge: 'SSC CGL Tier-1',
      ),
      QuestionModel(
        id: 'num_class_q3',
        topicId: 'num_sys_classification',
        prompt: 'If the sum of two prime numbers is 85, what is their product? (यदि दो अभाज्य संख्याओं का योग 85 है, तो उनका गुणनफल क्या होगा?)',
        options: ['166', '170', '164', '168'],
        correctAnswer: '166',
        explanation: 'Odd sum 85 ⇒ One prime must be 2. Second prime = 85 - 2 = 83. Product = 2 × 83 = 166.',
        difficulty: 2,
        examBadge: 'Parity Trap',
      ),
      QuestionModel(
        id: 'num_class_q4',
        topicId: 'num_sys_classification',
        prompt: 'Which of the following pairs is co-prime? (निम्न में से कौन सा युग्म सह-अभाज्य है?)',
        options: ['(14, 35)', '(18, 25)', '(21, 42)', '(39, 65)'],
        correctAnswer: '(18, 25)',
        explanation: 'Co-prime numbers have HCF = 1. Factors of 18 (2×3²) and 25 (5²) share no common factor other than 1.',
        difficulty: 1,
        examBadge: 'Co-prime Check',
      ),
    ],
  ),

  // Concept 2: Series Summation Formulas
  ConceptFormulaModel(
    id: 'num_sys_series_sum',
    pillar: ConceptPillar.numberSystem,
    title: 'Concept 2: Series Summation Formulas (श्रेणी योग सूत्र)',
    subtitle: 'Sum of Natural, Even, Odd, Squares & Cubes',
    formula: 'Σn = n(n+1)/2 | Even = n(n+1) | Odd = n² | Σn² = n(n+1)(2n+1)/6 | Σn³ = [n(n+1)/2]²',
    diagramType: 'none',
    keyConditions: [
      'Sum of first n consecutive natural numbers = n(n + 1) / 2.',
      'Sum of first n consecutive even numbers = n(n + 1). (e.g. 2 + 4 + ... + 2n)',
      'Sum of first n consecutive odd numbers = n². (e.g. 1 + 3 + ... + (2n − 1))',
      'Sum of squares of first n natural numbers = n(n + 1)(2n + 1) / 6.',
      'Sum of cubes of first n natural numbers = [n(n + 1) / 2]² = (Σn)²',
    ],
    explanation:
        'Series summation formulas are among the highest ROI topics in SSC arithmetic. When dealing with ranges that do not start from 1 (e.g. 21 to 50), always compute Sum(1 to 50) − Sum(1 to 20) instead of summing terms manually.',
    solvedExamples: [
      SolvedExampleModel(
        problem: 'Find the sum of all natural numbers from 1 to 41.',
        steps: [
          'Step 1: Formula: Σn = n(n + 1) / 2.',
          'Step 2: Here n = 41.',
          'Step 3: Sum = (41 × 42) / 2 = 41 × 21 = 861.',
        ],
        answer: '861',
        shortcutTip: 'Direct: 41 × 21 = 861!',
      ),
      SolvedExampleModel(
        problem: 'Find the sum of odd numbers from 1 to 100.',
        steps: [
          'Step 1: In 1 to 100, exactly half the numbers are odd, so n = 50.',
          'Step 2: Formula for first n odd numbers = n².',
          'Step 3: Sum = 50² = 2500.',
        ],
        answer: '2500',
        shortcutTip: 'Count of odd numbers = 50 ⇒ Sum = 50² = 2500!',
      ),
    ],
    practiceQuestions: [
      ...NumberSystemConceptData.questions.take(5),
    ],
  ),

  // Concept 3: Unit Digit & Cyclicity Rules
  ConceptFormulaModel(
    id: 'num_sys_unit_digit',
    pillar: ConceptPillar.numberSystem,
    title: 'Concept 3: Unit Digit & Cyclicity Rules (इकाई का अंक व चक्रियता)',
    subtitle: 'Cyclicity 1, 2, 4 & Factorial Endings',
    formula: '0,1,5,6 → Cycle 1 | 4,9 → Cycle 2 (Even/Odd) | 2,3,7,8 → Cycle 4 (Power mod 4)',
    diagramType: 'none',
    keyConditions: [
      'Group 1 (Cyclicity 1): Units {0, 1, 5, 6} raised to any positive power always retain their exact unit digit.',
      'Group 2 (Cyclicity 2): For 4: 4ᵒᵈᵈ = 4, 4ᵉᵛᵉⁿ = 6. For 9: 9ᵒᵈᵈ = 9, 9ᵉᵛᵉⁿ = 1.',
      'Group 3 (Cyclicity 4): For {2, 3, 7, 8}, divide power by 4. If remainder r > 0, unit digit = (base)ʳ. If r = 0, use power 4!',
      'Factorials Rule: n! ends in 0 for all n ≥ 5 (because it contains factors 2 and 5). Also, n! is divisible by 4 for all n ≥ 4.',
    ],
    explanation:
        'Unit digit of any product depends solely on the product of the unit digits of individual terms. For powers, every base repeats its unit digit in cycles of 1, 2, or 4. To find the remainder of any massive exponent when divided by 4, only divide its last two digits!',
    solvedExamples: [
      SolvedExampleModel(
        problem: 'Find the unit digit of 3⁷²⁴⁹⁵.',
        steps: [
          'Step 1: Base unit digit is 3 (cyclicity is 4).',
          'Step 2: Divide exponent 72495 by 4: Only divide last two digits 95 by 4.',
          'Step 3: 95 mod 4 = 3 (remainder = 3).',
          'Step 4: Unit digit is 3³ = 27 → 7.',
        ],
        answer: '7',
        shortcutTip: '95 mod 4 = 3 ⇒ 3³ = 27 ⇒ Unit digit = 7!',
      ),
    ],
    practiceQuestions: [
      ...NumberSystemConceptData.questions.where((q) => q.id.contains('ud')),
    ],
  ),

  // Concept 4: Trailing Zeroes & Factorials
  ConceptFormulaModel(
    id: 'num_sys_trailing_zeroes',
    pillar: ConceptPillar.numberSystem,
    title: 'Concept 4: Trailing Zeroes & Factorials (शून्यों की संख्या)',
    subtitle: 'Product of 2 & 5 Count in Factorials',
    formula: 'Trailing Zeroes in N! = ⌊N/5⌋ + ⌊N/25⌋ + ⌊N/125⌋ + ...',
    diagramType: 'none',
    keyConditions: [
      'Zero is formed by the product of 2 and 5 (2 × 5 = 10).',
      'In any continuous factorial N!, the number of 2s is always far greater than 5s, so number of trailing zeroes = number of 5s.',
      'Formula: Divide N successively by 5, 25, 125, ... and sum the integer quotients.',
      'Example: 100! has 100/5 + 100/25 = 20 + 4 = 24 trailing zeroes.',
    ],
    explanation:
        'In factorial products or continuous series, every zero at the end is contributed by one pair of factors 2 and 5. By Legendre\'s Formula, we count the highest exponent of 5 dividing N! by repeatedly dividing by powers of 5 until the quotient becomes zero.',
    solvedExamples: [
      SolvedExampleModel(
        problem: 'Find the number of trailing zeroes in 125!',
        steps: [
          'Step 1: Divide 125 by 5: 125 / 5 = 25.',
          'Step 2: Divide 25 by 5: 25 / 5 = 5.',
          'Step 3: Divide 5 by 5: 5 / 5 = 1.',
          'Step 4: Total trailing zeroes = 25 + 5 + 1 = 31.',
        ],
        answer: '31',
        shortcutTip: '125/5 = 25; 25/5 = 5; 5/5 = 1 ⇒ 25 + 5 + 1 = 31 zeroes!',
      ),
    ],
    practiceQuestions: [
      QuestionModel(
        id: 'num_tz_q1',
        topicId: 'num_sys_trailing_zeroes',
        prompt: 'Find the number of trailing zeroes at the end of 100! (100! के अंत में शून्यों की संख्या क्या होगी?)',
        options: ['20', '22', '24', '25'],
        correctAnswer: '24',
        explanation: 'Formula: 100/5 = 20; 20/5 = 4. Total zeroes = 20 + 4 = 24.',
        difficulty: 1,
        examBadge: 'Classic SSC PYQ',
      ),
      QuestionModel(
        id: 'num_tz_q2',
        topicId: 'num_sys_trailing_zeroes',
        prompt: 'Find the number of trailing zeroes in 125! (125! के अंत में शून्यों की संख्या क्या होगी?)',
        options: ['30', '31', '32', '35'],
        correctAnswer: '31',
        explanation: '125/5 = 25; 25/5 = 5; 5/5 = 1. Total = 25 + 5 + 1 = 31 zeroes.',
        difficulty: 2,
        examBadge: 'Repeated PYQ',
      ),
      QuestionModel(
        id: 'num_tz_q3',
        topicId: 'num_sys_trailing_zeroes',
        prompt: 'How many zeroes are there at the end of (25 × 32 × 45 × 60)? [(25 × 32 × 45 × 60) के अंत में कितने शून्य होंगे?]',
        options: ['3', '4', '5', '6'],
        correctAnswer: '4',
        explanation: 'Count factors of 5: 25 (two 5s) + 45 (one 5) + 60 (one 5) = 4 fives. Ample factors of 2 from 32. Zeroes = min(count 2, count 5) = 4.',
        difficulty: 2,
        examBadge: 'Product Trap',
      ),
      QuestionModel(
        id: 'num_tz_q4',
        topicId: 'num_sys_trailing_zeroes',
        prompt: 'Find the number of trailing zeroes in 200! (200! के अंत में शून्यों की संख्या क्या होगी?)',
        options: ['48', '49', '50', '52'],
        correctAnswer: '49',
        explanation: '200/5 = 40; 40/5 = 8; 8/5 = 1. Total zeroes = 40 + 8 + 1 = 49.',
        difficulty: 2,
        examBadge: 'SSC CPO',
      ),
    ],
  ),

  // Concept 5: Prime & Power Divisibility Rules
  ConceptFormulaModel(
    id: 'num_sys_divisibility_core',
    pillar: ConceptPillar.numberSystem,
    title: 'Concept 5: Prime & Power Divisibility Rules (विभाज्यता नियम)',
    subtitle: '2, 3, 4, 5, 8, 9, 11 & Digital Sum Cancellation',
    formula: 'Div by 8: Last 3 digits | Div by 9: Digital Sum | Div by 11: |OddSum - EvenSum| = 0 or 11k',
    diagramType: 'none',
    keyConditions: [
      'Powers of 2: 2¹ (last 1 digit), 2²=4 (last 2 digits), 2³=8 (last 3 digits), 2⁴=16 (last 4 digits).',
      'Rule of 8 Topper Hack: If 3rd digit from right (hundreds) is EVEN, check last 2 digits. If ODD, check (last 2 digits + 4)!',
      'Rule of 3 & 9: Sum of digits must be divisible by 3 or 9. In exams, use 9-cancellation to cancel pairs summing to 9 immediately.',
      'Rule of 11: Difference between sum of digits at odd places and even places must be 0, 11, 22, ...',
    ],
    explanation:
        'Divisibility rules allow checking divisibility of multi-digit numbers in under 3 seconds without long division. Digital sum 9-cancellation is the most powerful technique for eliminating wrong options in arithmetic.',
    solvedExamples: [
      SolvedExampleModel(
        problem: 'What digit replaces x in 948x251 so that it is completely divisible by 9?',
        steps: [
          'Step 1: Apply 9-cancellation on digits: 9, 4, 8, x, 2, 5, 1.',
          'Step 2: Cancel (9), cancel (4 + 5 = 9), cancel (8 + 1 = 9).',
          'Step 3: Remaining digit is 2 + x = 9.',
          'Step 4: x = 9 − 2 = 7.',
        ],
        answer: '7',
        shortcutTip: 'Cancel 9, (4+5), (8+1) ⇒ 2 + x = 9 ⇒ x = 7 in 2 seconds!',
      ),
    ],
    practiceQuestions: [
      ...DivisibilityRulesConceptData.questions.take(5),
    ],
  ),

  // Concept 6: Composite Divisors & Co-prime Splitting
  ConceptFormulaModel(
    id: 'num_sys_composite_divisors',
    pillar: ConceptPillar.numberSystem,
    title: 'Concept 6: Composite Divisors & Co-prime Splitting (संयुक्त भाजक)',
    subtitle: '72 (8×9), 88 (8×11), 90 (9×10), 144 (9×16) & Repeating Blocks',
    formula: '72 = 8 × 9 | 88 = 8 × 11 | ABCABC = ABC × 1001 (1001 = 7 × 11 × 13)',
    diagramType: 'none',
    keyConditions: [
      'Co-prime Splitting: A composite divisor N must be split into two co-prime factors A and B (gcd(A,B) = 1).',
      'Divisibility by 72: Number must be divisible by both 8 (last 3 digits) AND 9 (digital sum).',
      'Divisibility by 88: Number must be divisible by both 8 (last 3 digits) AND 11 (|odd − even|).',
      'Repeating Pattern 1: Any 6-digit number of the form ABCABC = ABC × 1001, hence ALWAYS divisible by 7, 11, 13 and 1001.',
      'Repeating Pattern 2: Any 4-digit number of the form ABAB = AB × 101, hence ALWAYS divisible by 101.',
    ],
    explanation:
        'Every SSC CGL Tier-1 and Tier-2 paper contains questions testing divisibility by 72 or 88 with variables x and y. The standard strategy is to first find y using the rule of 8 (last 3 digits), and then find x using 9 (digital sum) or 11 (alternating difference).',
    solvedExamples: [
      SolvedExampleModel(
        problem: 'If 785x3678y is divisible by 72, find the value of (x + y).',
        steps: [
          'Step 1: 72 = 8 × 9. First test 8 on last 3 digits: 78y.',
          'Step 2: 78y / 8: 78 / 8 = 9 rem 6. Next digit 6y must be divisible by 8 ⇒ y = 4 (since 64/8 = 8).',
          'Step 3: Number is 785x36784. Apply 9-cancellation: 7+8+5+x+3+6+7+8+4.',
          'Step 4: Cancel (3+6=9), (5+4=9), (7+8+7+8 = 30 ⇒ 3+0 = 3). So 3 + x = 9 ⇒ x = 6.',
          'Step 5: x + y = 6 + 4 = 10.',
        ],
        answer: '10',
        shortcutTip: 'Check 8 on 78y ⇒ y=4. Check 9 on sum ⇒ x=6. x+y = 10!',
      ),
    ],
    practiceQuestions: [
      ...DivisibilityRulesConceptData.questions.skip(5).take(5),
    ],
  ),

  // Concept 7: Remainder Theorems & Algebraic Divisibility
  ConceptFormulaModel(
    id: 'num_sys_remainder_theorem',
    pillar: ConceptPillar.numberSystem,
    title: 'Concept 7: Remainder Theorems & Algebraic Divisibility (शेषफल प्रमेय)',
    subtitle: 'Polynomial Remainder, (aⁿ ± bⁿ) Rules & Successive Division',
    formula: '(aⁿ - bⁿ) div by (a - b) | (aⁿ + bⁿ) div by (a + b) [n odd] | Rem of N² = r² mod D',
    diagramType: 'none',
    keyConditions: [
      'Algebraic Identity 1: (aⁿ − bⁿ) is ALWAYS divisible by (a − b) for all natural numbers n.',
      'Algebraic Identity 2: (aⁿ − bⁿ) is also divisible by (a + b) when n is EVEN.',
      'Algebraic Identity 3: (aⁿ + bⁿ) is divisible by (a + b) only when n is ODD.',
      'Remainder Property: If number N leaves remainder r when divided by D, then N² leaves remainder (r² mod D).',
      'Successive Division: When quotient of first division is divided by second divisor, reconstruct number from bottom up.',
    ],
    explanation:
        'Remainder theorems in number theory allow rapid evaluation of massive powers. For questions of the form (aⁿ ± bⁿ), apply binomial expansion or standard algebraic divisibility identities to find factors directly without evaluating large exponents.',
    solvedExamples: [
      SolvedExampleModel(
        problem: 'A number when divided by 6 leaves remainder 3. What will be the remainder when its square is divided by 6?',
        steps: [
          'Step 1: Let the remainder be r = 3.',
          'Step 2: Square of remainder = r² = 3² = 9.',
          'Step 3: Divide 9 by 6: 9 mod 6 = 3.',
        ],
        answer: '3',
        shortcutTip: 'Remainder of square = r² mod D = 3² / 6 = 9 / 6 ⇒ Remainder = 3!',
      ),
    ],
    practiceQuestions: [
      QuestionModel(
        id: 'num_rem_q1',
        topicId: 'num_sys_remainder_theorem',
        prompt: 'A number when divided by 6 leaves remainder 3. What is the remainder when the square of this number is divided by 6? (एक संख्या को 6 से भाग देने पर 3 शेष बचता है। उस संख्या के वर्ग को 6 से भाग देने पर क्या शेष बचेगा?)',
        options: ['1', '2', '3', '0'],
        correctAnswer: '3',
        explanation: 'Shortcut: r² mod D = 3² mod 6 = 9 mod 6 = 3.',
        difficulty: 1,
        examBadge: 'Direct Formula',
      ),
      QuestionModel(
        id: 'num_rem_q2',
        topicId: 'num_sys_remainder_theorem',
        prompt: '(49¹⁵ − 1) is completely divisible by which of the following? [(49¹⁵ − 1) निम्न में से किससे पूर्णतः विभाज्य है?]',
        options: ['50', '51', '8', '14'],
        correctAnswer: '8',
        explanation: '(aⁿ − bⁿ) is always divisible by (a − b). Here (49¹⁵ − 1¹⁵) is divisible by 49 − 1 = 48. Since 48 is divisible by 8, the expression is divisible by 8.',
        difficulty: 2,
        examBadge: 'SSC CGL Tier-1',
      ),
      QuestionModel(
        id: 'num_rem_q3',
        topicId: 'num_sys_remainder_theorem',
        prompt: '(17³⁷ + 29³⁷) is completely divisible by which of the following? [(17³⁷ + 29³⁷) निम्न में से किससे पूर्णतः विभाज्य है?]',
        options: ['23', '24', '25', '26'],
        correctAnswer: '23',
        explanation: 'When n is odd, (aⁿ + bⁿ) is divisible by (a + b). Here 37 is odd, so divisible by 17 + 29 = 46. 46 is divisible by 23.',
        difficulty: 2,
        examBadge: 'Odd Power Rule',
      ),
      QuestionModel(
        id: 'num_rem_q4',
        topicId: 'num_sys_remainder_theorem',
        prompt: 'A number when divided by 899 gives remainder 63. If the same number is divided by 29, what will be the remainder? (एक संख्या को 899 से भाग देने पर 63 शेषफल आता है। उसी संख्या को 29 से भाग देने पर क्या शेषफल आएगा?)',
        options: ['5', '3', '4', '2'],
        correctAnswer: '5',
        explanation: 'Shortcut: First check if 899 is divisible by 29 (899 = 29 × 31, yes). Then simply divide old remainder 63 by 29: 63 = 29 × 2 + 5. Remainder = 5.',
        difficulty: 1,
        examBadge: 'Repeated PYQ',
      ),
    ],
  ),

  // Concept 8: LCM & HCF Identities & Fractional Ratios
  ConceptFormulaModel(
    id: 'num_sys_lcm_hcf_core',
    pillar: ConceptPillar.numberSystem,
    title: 'Concept 8: LCM & HCF Identities & Fractional Ratios (ल.स.प. व म.स.प.)',
    subtitle: 'Product Formula, Co-prime Ratios & Bell Rings',
    formula: 'LCM × HCF = a × b | Fractions: LCM(Num)/HCF(Den) & HCF(Num)/LCM(Den)',
    diagramType: 'none',
    keyConditions: [
      'Product Identity: For two numbers a and b: LCM × HCF = a × b.',
      'Divisibility Property: HCF of numbers always divides their LCM completely.',
      'Co-prime Ratio Model: If two numbers are in ratio x : y (co-prime) with HCF = H, then numbers are Hx, Hy and LCM = Hxy.',
      'Fractions LCM = LCM of Numerators / HCF of Denominators.',
      'Fractions HCF = HCF of Numerators / LCM of Denominators.',
      'Traffic lights / Bells: Bells tolling at intervals t₁, t₂, t₃ will toll together again after LCM(t₁, t₂, t₃) seconds.',
    ],
    explanation:
        'LCM and HCF questions in competitive exams predominantly revolve around two models: the product identity (LCM × HCF = First × Second) and remainder models where a fixed remainder is left upon division. For fractions, remember the rhyme: whatever you want to find (LCM or HCF), put that on the numerator and the opposite on the denominator!',
    solvedExamples: [
      SolvedExampleModel(
        problem: 'The HCF of two numbers is 41 and their LCM is 1722. If one number is 287, find the other.',
        steps: [
          'Step 1: Formula: First Number × Second Number = LCM × HCF.',
          'Step 2: 287 × Second Number = 1722 × 41.',
          'Step 3: Second Number = (1722 × 41) / 287.',
          'Step 4: 287 / 41 = 7. Second Number = 1722 / 7 = 246.',
        ],
        answer: '246',
        shortcutTip: 'Second = (1722 × 41) / 287 = 1722 / 7 = 246!',
      ),
    ],
    practiceQuestions: [
      ...LcmHcfConceptData.questions.take(5),
    ],
  ),
];
