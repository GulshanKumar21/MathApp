// 🎯 STATISTICS (सांख्यिकी) CONCEPT FORMULAS
// High-Yield Formula Repository with Examiner Traps and Authentic PYQs

import '../models/concept_formula_model.dart';
import '../models/math_models.dart';

final List<ConceptFormulaModel> statisticsConceptFormulas = [
  ConceptFormulaModel(
    id: 'stat_range',
    pillar: ConceptPillar.statistics,
    title: 'Range (परास / परिसर)',
    subtitle: 'Difference between highest and lowest observation',
    formula: 'Range = Maximum Value − Minimum Value\nCoefficient of Range = (Max − Min) / (Max + Min)',
    diagramType: null,
    keyConditions: [
      'Simple measure of dispersion, depends only on extreme values.',
      'Range is sensitive to outliers and does not consider intermediate values.',
    ],
    explanation: 'Range measures how spread out values are in a dataset. Always sort or scan for the true global maximum and global minimum.',
    solvedExamples: [
      SolvedExampleModel(
        problem: 'Find the range of the observations: 12, 25, 4, 18, 39, 21, 7.',
        steps: [
          'Identify Maximum value: 39',
          'Identify Minimum value: 4',
          'Range = 39 − 4 = 35',
        ],
        answer: '35',
        shortcutTip: 'Quickly find max and min only; do not waste time sorting all intermediate numbers.',
      ),
    ],
    practiceQuestions: [
      QuestionModel(
        id: 'stat_q_range_1',
        topicId: 'type_i',
        examBadge: 'RRB NTPC CBT-I',
        prompt: 'Find the range of the dataset: 14, 28, 9, 32, 17, 45, 21, 6.\n\nदिए गए आंकड़ों का परास (Range) ज्ञात कीजिए: 14, 28, 9, 32, 17, 45, 21, 6.',
        options: ['39', '36', '41', '38'],
        correctAnswer: '39',
        explanation: 'Max = 45, Min = 6. Range = 45 − 6 = 39.',
        difficulty: 1,
      ),
    ],
  ),
  ConceptFormulaModel(
    id: 'stat_mean',
    pillar: ConceptPillar.statistics,
    title: 'Arithmetic Mean (समांतर माध्य)',
    subtitle: 'Sum of all observations divided by count',
    formula: 'Mean (x̄) = (Σ xᵢ) / N\nFor Frequency distribution: x̄ = (Σ fᵢxᵢ) / (Σ fᵢ)',
    diagramType: null,
    keyConditions: [
      'If each observation is increased/decreased by k, Mean becomes x̄ ± k.',
      'If each observation is multiplied/divided by k, Mean becomes x̄ × k or x̄ / k.',
      'Algebraic sum of deviations from mean is always zero: Σ(xᵢ − x̄) = 0.',
    ],
    explanation: 'The arithmetic mean is the balance point of the dataset. Use assumed mean or deviation method for larger grouped calculations.',
    solvedExamples: [
      SolvedExampleModel(
        problem: 'The mean of 10 observations is 25. If 3 is added to each observation, what is the new mean?',
        steps: [
          'Initial Mean = 25',
          'Since each term is increased by 3, the overall mean increases by exactly 3.',
          'New Mean = 25 + 3 = 28',
        ],
        answer: '28',
        shortcutTip: 'Uniform additions or multiplications apply directly to the mean without recalculating the sum.',
      ),
    ],
    practiceQuestions: [
      QuestionModel(
        id: 'stat_q_mean_1',
        topicId: 'type_ii',
        examBadge: 'SSC CGL Tier-I',
        prompt: 'The mean of 8 numbers is 35. If one number 49 is removed, what is the mean of the remaining 7 numbers?\n\n8 संख्याओं का औसत 35 है। यदि एक संख्या 49 को हटा दिया जाए, तो शेष 7 संख्याओं का औसत क्या होगा?',
        options: ['33', '34', '32', '31'],
        correctAnswer: '33',
        explanation: 'Total sum = 8 × 35 = 280. Remaining sum = 280 − 49 = 231. New mean = 231 / 7 = 33.',
        difficulty: 2,
      ),
    ],
  ),
  ConceptFormulaModel(
    id: 'stat_median',
    pillar: ConceptPillar.statistics,
    title: 'Median (माध्यिका)',
    subtitle: 'Middle value of an arranged dataset',
    formula: 'If N is odd: Median = ((N + 1)/2)ᵗʰ term\nIf N is even: Median = Mean of (N/2)ᵗʰ and (N/2 + 1)ᵗʰ terms\nGrouped data: Median = L + [((N/2) − CF) / f] × h',
    diagramType: null,
    keyConditions: [
      'Always arrange data in ascending or descending order before picking the middle value.',
      'Median is unaffected by extreme outliers.',
    ],
    explanation: 'Median divides the distribution into two equal halves. Half of the observations are below it and half above.',
    solvedExamples: [
      SolvedExampleModel(
        problem: 'Find the median of: 15, 7, 22, 19, 3, 28, 11, 35.',
        steps: [
          'Count N = 8 (Even)',
          'Sort in ascending order: 3, 7, 11, 15, 19, 22, 28, 35',
          '4th term = 15, 5th term = 19',
          'Median = (15 + 19) / 2 = 17',
        ],
        answer: '17',
        shortcutTip: 'When N is even, average the two middle numbers.',
      ),
    ],
    practiceQuestions: [
      QuestionModel(
        id: 'stat_q_median_1',
        topicId: 'type_iii',
        examBadge: 'RRB Group D',
        prompt: 'Find the median of the scores: 4, 12, 7, 9, 14, 18, 7, 21, 5.\n\nअंकों की माध्यिका ज्ञात कीजिए: 4, 12, 7, 9, 14, 18, 7, 21, 5.',
        options: ['9', '7', '12', '8'],
        correctAnswer: '9',
        explanation: 'Ascending order: 4, 5, 7, 7, 9, 12, 14, 18, 21 (N = 9). 5th term is 9.',
        difficulty: 2,
      ),
    ],
  ),
  ConceptFormulaModel(
    id: 'stat_mode',
    pillar: ConceptPillar.statistics,
    title: 'Mode (बहुलक)',
    subtitle: 'The value occurring with the maximum frequency',
    formula: 'Mode = Value with highest frequency\nGrouped data: Mode = L + [(f₁ − f₀) / (2f₁ − f₀ − f₂)] × h',
    diagramType: null,
    keyConditions: [
      'f₁ = frequency of modal class, f₀ = frequency of preceding class, f₂ = frequency of succeeding class.',
      'A dataset can have no mode, one mode (unimodal), or multiple modes (bimodal/multimodal).',
    ],
    explanation: 'Mode is the most common or popular item in a distribution, widely used in business for inventory and sales forecasting.',
    solvedExamples: [
      SolvedExampleModel(
        problem: 'Find the mode of: 3, 5, 2, 5, 7, 5, 8, 3, 5, 2.',
        steps: [
          'Count frequency of each number: 2 appears 2 times, 3 appears 2 times, 5 appears 4 times, 7 appears 1 time, 8 appears 1 time.',
          'Highest frequency is 4 for number 5.',
        ],
        answer: '5',
        shortcutTip: 'Count the most repeated term directly.',
      ),
    ],
    practiceQuestions: [
      QuestionModel(
        id: 'stat_q_mode_1',
        topicId: 'type_iv',
        examBadge: 'SSC MTS',
        prompt: 'Find the mode of the dataset: 11, 14, 11, 19, 14, 23, 14, 18, 14.\n\nदिए गए आंकड़ों का बहुलक ज्ञात कीजिए: 11, 14, 11, 19, 14, 23, 14, 18, 14.',
        options: ['14', '11', '19', '18'],
        correctAnswer: '14',
        explanation: '14 appears 4 times, which is the highest frequency.',
        difficulty: 1,
      ),
    ],
  ),
  ConceptFormulaModel(
    id: 'stat_empirical',
    pillar: ConceptPillar.statistics,
    title: 'Empirical Relationship (अनुभवजन्य संबंध)',
    subtitle: 'Karl Pearson relation connecting Mean, Median & Mode',
    formula: 'Mode = 3 Median − 2 Mean\nMean − Mode = 3(Mean − Median)',
    diagramType: null,
    keyConditions: [
      'Applies to moderately skewed (asymmetrical) unimodal distributions.',
      'Exam trap: Confusing coefficients (3 Median, not 2 Median; −2 Mean, not −3 Mean).',
    ],
    explanation: 'This empirical relationship allows computing any one of Mean, Median, or Mode when the other two are known.',
    solvedExamples: [
      SolvedExampleModel(
        problem: 'In a moderately skewed distribution, Mean = 30 and Median = 35. Find the Mode.',
        steps: [
          'Mode = 3(Median) − 2(Mean)',
          'Mode = 3(35) − 2(30)',
          'Mode = 105 − 60 = 45',
        ],
        answer: '45',
        shortcutTip: 'Memory Hook: "3 Maadhyika minus 2 Maadhya" (3M - 2X).',
      ),
    ],
    practiceQuestions: [
      QuestionModel(
        id: 'stat_q_emp_1',
        topicId: 'type_v',
        examBadge: 'SSC CGL Tier-I',
        prompt: 'If the difference between Mean and Mode is 24, find the difference between Mean and Median.\n\nयदि माध्य और बहुलक के बीच का अंतर 24 है, तो माध्य और माध्यिका के बीच का अंतर ज्ञात कीजिए।',
        options: ['8', '12', '6', '16'],
        correctAnswer: '8',
        explanation: 'Mean − Mode = 3(Mean − Median) ⇒ 24 = 3(Mean − Median) ⇒ Mean − Median = 24 / 3 = 8.',
        difficulty: 2,
      ),
    ],
  ),
  ConceptFormulaModel(
    id: 'stat_variance_sd',
    pillar: ConceptPillar.statistics,
    title: 'Variance & Standard Deviation (प्रसरण एवं मानक विचलन)',
    subtitle: 'Fundamental measures of dispersion',
    formula: 'Variance (σ²) = [Σ(xᵢ − x̄)²] / N\nStandard Deviation (σ) = √Variance\nCoefficient of Variation (CV) = (σ / Mean) × 100%',
    diagramType: null,
    keyConditions: [
      'Standard Deviation is always non-negative: σ ≥ 0.',
      'If each observation is increased/decreased by k, Variance and SD remain UNCHANGED.',
      'If each observation is multiplied by k, new SD = |k| × σ and new Variance = k² × σ².',
    ],
    explanation: 'Variance is the mean of squared deviations from the mean. Standard deviation brings dispersion back to the original units.',
    solvedExamples: [
      SolvedExampleModel(
        problem: 'If the variance of a dataset is 144, find its standard deviation.',
        steps: [
          'SD = √Variance',
          'SD = √144 = 12',
        ],
        answer: '12',
        shortcutTip: 'Standard deviation is always positive; discard negative square root choices.',
      ),
    ],
    practiceQuestions: [
      QuestionModel(
        id: 'stat_q_vsd_1',
        topicId: 'type_vi',
        examBadge: 'RRB NTPC CBT-II',
        prompt: 'The standard deviation of a dataset is 4.5. If each value is multiplied by 3, what is the new variance of the dataset?\n\nएक आंकड़े का मानक विचलन 4.5 है। यदि प्रत्येक मान को 3 से गुणा किया जाए, तो नया प्रसरण (Variance) क्या होगा?',
        options: ['182.25', '13.5', '60.75', '40.5'],
        correctAnswer: '182.25',
        explanation: 'New SD = 4.5 × 3 = 13.5. New Variance = (13.5)² = 182.25.',
        difficulty: 3,
      ),
    ],
  ),
];
