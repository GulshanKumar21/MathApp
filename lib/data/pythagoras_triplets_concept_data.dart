import '../models/concept_formula_model.dart';
import '../models/math_models.dart';

class PythagorasTripletsConceptData {
  static final List<ConceptFormulaModel> formulas = [
    // =========================================================================
    // CONCEPT 19: PYTHAGORAS TRIPLETS & GENERATION FORMULAS | पाइथागोरस त्रिक
    // =========================================================================
    ConceptFormulaModel(
      id: 'tri_pythagoras_triplets_guide',
      pillar: ConceptPillar.triangles,
      title: 'Pythagoras Triplets & Generation Formulas',
      subtitle: 'पाइथागोरस त्रिक, निर्माण सूत्र, मास्टर तालिका एवं परीक्षा PYQs',
      formula: 'a² + b² = c²  |  Odd: (n, (n²−1)/2, (n²+1)/2)  |  Even: (2n, n²−1, n²+1)',
      diagramType: 'right_triangle',
      keyConditions: [
        'Fundamental Relation: a² + b² = c², where c is the hypotenuse (longest side, c > a, b).',
        'Scaling Property: Multiplying or dividing a primitive triplet (a, b, c) by any positive factor k produces another valid triplet (ka, kb, kc).',
        'Odd Smallest Side (n ≥ 3): Triplet is (n, (n² − 1)/2, (n² + 1)/2). Square n, halve it, then take 0.5 below and 0.5 above. Example: n = 7 ⇒ 49/2 = 24.5 ⇒ (7, 24, 25).',
        'Even Smallest Side (2n, n ≥ 2): Triplet is (2n, n² − 1, n² + 1). Halve the number to get n, then compute n² − 1 and n² + 1. Example: 2n = 8 (n = 4) ⇒ (8, 15, 17).',
        'Euclid\'s General Formula (m > n > 0): (m² − n², 2mn, m² + n²). Generates all primitive triplets when m, n are coprime of opposite parity.',
        'Trigonometry Link: If (m² − n²) sin θ + 2mn cos θ = m² + n², then tan θ = (m² − n²) / 2mn.',
      ],
      explanation:
          'Pythagorean triplets are the single most powerful speed tool in quantitative aptitude. Instead of calculating squares and square roots, identifying triplets instantly solves right triangles, circles, rhombuses, trapeziums, 3D cones, and even speed-time-distance problems in 5 seconds flat.',
      solvedExamples: [
        SolvedExampleModel(
          problem:
              'Generate a Pythagorean triplet whose smallest side is 11.',
          steps: [
            'Step 1: Since 11 is odd, use odd rule: (n, (n² − 1)/2, (n² + 1)/2).',
            'Step 2: Square 11: 11² = 121.',
            'Step 3: Halve the square: 121 / 2 = 60.5.',
            'Step 4: Take 0.5 below and 0.5 above: 60 and 61.',
            'Step 5: The triplet is (11, 60, 61).',
          ],
          answer: '(11, 60, 61)',
          shortcutTip:
              'Square and halve: 11² = 121 / 2 = 60.5 ⇒ (11, 60, 61) in 2 seconds!',
        ),
        SolvedExampleModel(
          problem:
              'Generate a Pythagorean triplet whose smallest side is 12.',
          steps: [
            'Step 1: Since 12 is even, 2n = 12 ⇒ n = 6.',
            'Step 2: Compute n² − 1 = 6² − 1 = 35.',
            'Step 3: Compute n² + 1 = 6² + 1 = 37.',
            'Step 4: The triplet is (12, 35, 37).',
          ],
          answer: '(12, 35, 37)',
          shortcutTip:
              'Halve and square: 12/2 = 6 ⇒ 6² ± 1 = 35 and 37 ⇒ (12, 35, 37)!',
        ),
      ],
      practiceQuestions: [
        QuestionModel(
          id: 'pyth_q1_cgl_chords',
          topicId: 'pythagoras_triplets',
          examBadge: 'SSC CGL Tier-II',
          difficulty: 2,
          prompt:
              'Two parallel chords of lengths 30 cm and 16 cm lie on the opposite sides of the centre of a circle of radius 17 cm. What is the distance between the two chords?\n\n17 सेमी त्रिज्या वाले एक वृत्त के केंद्र के विपरीत दिशाओं में स्थित दो समानांतर जीवाओं की लंबाई 30 सेमी और 16 सेमी है। दोनों जीवाओं के बीच की दूरी क्या है?',
          options: ['7 cm', '15 cm', '23 cm', '25 cm'],
          correctAnswer: '23 cm',
          explanation:
              'Half-chords: 30/2 = 15 cm and 16/2 = 8 cm. With radius r = 17 cm, using triplet (8, 15, 17), perpendicular distances from centre are d₁ = 8 cm and d₂ = 15 cm. Distance between opposite chords = 8 + 15 = 23 cm. Option (C).',
        ),
        QuestionModel(
          id: 'pyth_q2_cpo_dct',
          topicId: 'pythagoras_triplets',
          examBadge: 'SSC CPO',
          difficulty: 2,
          prompt:
              'Two circles of radii 15 cm and 8 cm have their centres 25 cm apart. Find the length of their direct common tangent (DCT).\n\n15 सेमी और 8 सेमी त्रिज्या वाले दो वृत्तों के केंद्रों के बीच की दूरी 25 सेमी है। उनकी उभयनिष्ठ अनुस्पर्श रेखा (DCT) की लंबाई ज्ञात कीजिए।',
          options: ['20 cm', '22 cm', '24 cm', '26 cm'],
          correctAnswer: '24 cm',
          explanation:
              'DCT = √[d² − (R − r)²] = √[25² − (15 − 8)²] = √(25² − 7²). By triplet (7, 24, 25), DCT = 24 cm. Option (C).',
        ),
        QuestionModel(
          id: 'pyth_q3_chsl_radii',
          topicId: 'pythagoras_triplets',
          examBadge: 'SSC CHSL',
          difficulty: 2,
          prompt:
              'The sides of a triangle are 33 cm, 56 cm, and 65 cm. Find the circumradius (R) and inradius (r) of the triangle.\n\nएक त्रिभुज की भुजाएँ 33 सेमी, 56 सेमी और 65 सेमी हैं। त्रिभुज की परित्रिज्या (R) और अंतःत्रिज्या (r) ज्ञात कीजिए।',
          options: ['32.5 cm, 12 cm', '32.5 cm, 14 cm', '30 cm, 12 cm', '35 cm, 14 cm'],
          correctAnswer: '32.5 cm, 12 cm',
          explanation:
              '(33, 56, 65) is a Pythagorean triplet (right-angled triangle). Circumradius R = Hypotenuse / 2 = 65 / 2 = 32.5 cm. Inradius r = (P + B − H) / 2 = (33 + 56 − 65) / 2 = 24 / 2 = 12 cm. Option (A).',
        ),
        QuestionModel(
          id: 'pyth_q4_ntpc_rhombus',
          topicId: 'pythagoras_triplets',
          examBadge: 'RRB NTPC',
          difficulty: 2,
          prompt:
              'The perimeter of a rhombus is 148 cm and one of its diagonals is 24 cm. Find the area of the rhombus.\n\nएक समचतुर्भुज का परिमाप 148 सेमी है और इसका एक विकर्ण 24 सेमी है। समचतुर्भुज का क्षेत्रफल ज्ञात कीजिए।',
          options: ['720 cm²', '840 cm²', '960 cm²', '1080 cm²'],
          correctAnswer: '840 cm²',
          explanation:
              'Side a = 148 / 4 = 37 cm. Half diagonal d₁/2 = 24 / 2 = 12 cm. Diagonals bisect at 90°. By triplet (12, 35, 37), other half diagonal d₂/2 = 35 cm ⇒ d₂ = 70 cm. Area = (1/2) × 24 × 70 = 840 cm². Option (B).',
        ),
        QuestionModel(
          id: 'pyth_q5_cgl_trapezium',
          topicId: 'pythagoras_triplets',
          examBadge: 'SSC CGL',
          difficulty: 2,
          prompt:
              'In an isosceles trapezium, the parallel sides are 26 cm and 44 cm, and each non-parallel side is 41 cm. Find the area of the trapezium.\n\nएक समद्विबाहु समलंब चतुर्भुज की समानांतर भुजाएँ 26 सेमी और 44 सेमी हैं, तथा प्रत्येक असमानांतर भुजा 41 सेमी है। समलंब चतुर्भुज का क्षेत्रफल ज्ञात कीजिए।',
          options: ['1200 cm²', '1360 cm²', '1400 cm²', '1440 cm²'],
          correctAnswer: '1400 cm²',
          explanation:
              'Base projection on each side = (44 − 26) / 2 = 9 cm; slant side = 41 cm. By triplet (9, 40, 41), height h = 40 cm. Area = (1/2) × (26 + 44) × 40 = 35 × 40 = 1400 cm². Option (C).',
        ),
        QuestionModel(
          id: 'pyth_q6_cpo_cone',
          topicId: 'pythagoras_triplets',
          examBadge: 'SSC CPO',
          difficulty: 2,
          prompt:
              'The curved surface area of a right circular cone is 2310 cm² and its radius is 21 cm. Find its volume (π = 22/7).\n\nएक लंब वृत्तीय शंकु का वक्र पृष्ठीय क्षेत्रफल 2310 सेमी² है और इसकी त्रिज्या 21 सेमी है। इसका आयतन ज्ञात कीजिए (π = 22/7)।',
          options: ['12936 cm³', '13860 cm³', '14520 cm³', '15246 cm³'],
          correctAnswer: '12936 cm³',
          explanation:
              'πrl = 2310 ⇒ (22/7) × 21 × l = 2310 ⇒ 66l = 2310 ⇒ l = 35 cm. Radius r = 21 cm, slant height l = 35 cm. By triplet (21, 28, 35) [7 × (3,4,5)], height h = 28 cm. Volume = (1/3) × (22/7) × 21 × 21 × 28 = 12936 cm³. Option (A).',
        ),
        QuestionModel(
          id: 'pyth_q7_ibps_rectangle',
          topicId: 'pythagoras_triplets',
          examBadge: 'IBPS PO / Banking',
          difficulty: 2,
          prompt:
              'A rectangular park has a diagonal of 53 m and a perimeter of 146 m. Find the cost of levelling the park at ₹15 per m².\n\nएक आयताकार पार्क का विकर्ण 53 मीटर और परिमाप 146 मीटर है। ₹15 प्रति वर्ग मीटर की दर से पार्क को समतल करने की लागत ज्ञात कीजिए।',
          options: ['₹16,800', '₹18,900', '₹20,400', '₹21,600'],
          correctAnswer: '₹18,900',
          explanation:
              '2(l + b) = 146 ⇒ l + b = 73 m, and diagonal d = 53 m. Recall triplet (28, 45, 53): 28 + 45 = 73! So l = 45 m, b = 28 m. Area = 45 × 28 = 1260 m²; Cost = 1260 × 15 = ₹18,900. Option (B).',
        ),
        QuestionModel(
          id: 'pyth_q8_cgl_trig',
          topicId: 'pythagoras_triplets',
          examBadge: 'SSC CGL',
          difficulty: 2,
          prompt:
              'If (x² − y²) sin θ + 2xy cos θ = x² + y², then what is the value of tan θ?\n\nयदि (x² − y²) sin θ + 2xy cos θ = x² + y² है, तो tan θ का मान क्या होगा?',
          options: ['(x² − y²)/2xy', '2xy/(x² − y²)', '(x² + y²)/2xy', '2xy/(x² + y²)'],
          correctAnswer: '(x² − y²)/2xy',
          explanation:
              'Compare with P sin θ + B cos θ = H, where (x² − y², 2xy, x² + y²) is Euclid\'s Pythagorean triplet. Here P = x² − y² and B = 2xy ⇒ tan θ = P/B = (x² − y²) / 2xy. Option (A).',
        ),
        QuestionModel(
          id: 'pyth_q9_cgl_algebra',
          topicId: 'pythagoras_triplets',
          examBadge: 'SSC CGL Tier-II',
          difficulty: 2,
          prompt:
              'If x, y, z are positive integers forming a primitive Pythagorean triplet with x < y < z and z − y = 1, find x when y + z = 169.\n\nयदि x, y, z एक मौलिक पाइथागोरस त्रिक बनाने वाले धनात्मक पूर्णांक हैं जहाँ x < y < z तथा z − y = 1 और y + z = 169 है, तो x का मान ज्ञात कीजिए।',
          options: ['11', '13', '15', '17'],
          correctAnswer: '13',
          explanation:
              'x² = z² − y² = (z − y)(z + y). Given z − y = 1 and z + y = 169: x² = 1 × 169 = 169 ⇒ x = 13 (Triplet: 13, 84, 85). Option (B).',
        ),
        QuestionModel(
          id: 'pyth_q10_groupd_speed',
          topicId: 'pythagoras_triplets',
          examBadge: 'RRB Group D',
          difficulty: 2,
          prompt:
              'Two cyclists start from the same junction; one rides North at 18 km/h and the other rides East at 24 km/h. What is the shortest distance between them after 2.5 hours?\n\nदो साइकिल चालक एक ही चौराहे से चलना शुरू करते हैं; एक उत्तर की ओर 18 किमी/घंटा और दूसरा पूर्व की ओर 24 किमी/घंटा से चलता है। 2.5 घंटे बाद उनके बीच की न्यूनतम दूरी क्या होगी?',
          options: ['60 km', '70 km', '75 km', '80 km'],
          correctAnswer: '75 km',
          explanation:
              'Speeds 18 and 24 form triplet (18, 24, 30) [6 × (3,4,5)], so relative separation speed = 30 km/h. Shortest distance after 2.5 hours = 30 × 2.5 = 75 km. Option (C).',
        ),
        QuestionModel(
          id: 'pyth_q11_selpost_count',
          topicId: 'pythagoras_triplets',
          examBadge: 'SSC Selection Post',
          difficulty: 2,
          prompt:
              'How many primitive Pythagorean triplets have 65 as their hypotenuse?\n\nऐसे कितने मौलिक पाइथागोरस त्रिक (primitive Pythagorean triplets) हैं जिनका कर्ण (hypotenuse) 65 है?',
          options: ['1', '2', '3', '4'],
          correctAnswer: '2',
          explanation:
              'Hypotenuse c = m² + n² = 65. Expressing 65 as sum of two squares: 8² + 1² = 65 ⇒ (63, 16, 65) and 7² + 4² = 65 ⇒ (33, 56, 65). Both are primitive (gcd = 1). Thus, there are exactly 2 such primitive triplets. Option (B).',
        ),
      ],
    ),
    // =========================================================================
    // CONCEPT 20: APPLICATIONS OF TRIPLETS | त्रिक के महत्वपूर्ण अनुप्रयोग
    // =========================================================================
    ConceptFormulaModel(
      id: 'tri_pythagoras_applications',
      pillar: ConceptPillar.triangles,
      title: 'Applications of Triplets | त्रिक के अनुप्रयोग',
      subtitle: 'Circle Chords, Tangents, Rhombus, Trapezium, Cone, Trig & Speed-Time',
      formula: 'Circle Chords (r² = d² + (c/2)²), DCT (D² − (R−r)²), Rhombus (s² = (d₁/2)² + (d₂/2)²), Cone (l² = r² + h²), Trig (a sin θ + b cos θ = c ⇒ tan θ = a/b)',
      diagramType: 'right_triangle',
      keyConditions: [
        '1. Circle Chords: Perpendicular from center bisects chord: r² = d² + (chord/2)² ⇒ (d, chord/2, r) is a triplet.',
        '2. Direct Common Tangents (DCT): DCT = √[D² − (R − r)²] ⇒ (R − r, DCT, D) forms a triplet.',
        '3. Concentric Circles: Chord of outer circle tangent to inner circle has length 2√(R² − r²); Annulus area = π(c/2)².',
        '4. Rhombus: Diagonals bisect at 90°: Side s = √[(d₁/2)² + (d₂/2)²] ⇒ (d₁/2, d₂/2, s) is a triplet. Area = 2 × (d₁/2) × (d₂/2).',
        '5. Isosceles Trapezium: Slant leg, vertical height, and (b₁ − b₂)/2 form a right triangle: ((b₁−b₂)/2, h, slant side).',
        '6. Right Circular Cone: Radius r, vertical height h, and slant height l form triplet (r, h, l) with l = √(r² + h²).',
        '7. Rectangle Diagonal: Diagonal D = √(L² + B²) ⇒ (L, B, D) forms a triplet.',
        '8. Trigonometry Shortcut: If a sin θ + b cos θ = c where a² + b² = c², then sin θ = a/c, cos θ = b/c, and tan θ = a/b.',
        '9. Speed-Time Displacement: If two objects move perpendicularly with speeds u and v, relative separation speed is √(u² + v²).',
      ],
      explanation:
          'Pythagorean triplets are not just about right triangles—they are the cornerstone of lightning-fast solutions across Geometry, Mensuration 2D & 3D, Trigonometry, and Arithmetic. Instead of calculating square roots, identifying the underlying triplet gives instant answers in SSC CGL, CHSL, and Railway exams.\n\nपाइथागोरस त्रिक का प्रयोग ज्यामिति, क्षेत्रमिति, त्रिकोणमिति और चाल-दूरी में सेकंडों में उत्तर पाने के लिए किया जाता है।',
      solvedExamples: [
        SolvedExampleModel(
          problem: 'Application in Circle Chords: A chord of length 24 cm is drawn in a circle of radius 13 cm. Find its distance from the center.\nवृत्त की जीवा में अनुप्रयोग: 13 सेमी त्रिज्या वाले वृत्त में 24 सेमी लम्बी जीवा खींची गई है। केंद्र से इसकी दूरी ज्ञात कीजिए।',
          steps: [
            'Half chord = 24 / 2 = 12 cm.',
            'Hypotenuse = radius = 13 cm.',
            'Recognize triplet (5, 12, 13): Missing side = 5 cm.',
            'Distance from center = 5 cm.',
          ],
          answer: '5 cm',
          shortcutTip: 'Triplet (5, 12, 13) gives distance = 5 cm in 2 seconds without using √[13² − 12²]!',
        ),
        SolvedExampleModel(
          problem: 'Application in Rhombus: The diagonals of a rhombus are 16 cm and 30 cm. Find its perimeter and area.\nसमचतुर्भुज में अनुप्रयोग: एक समचतुर्भुज के विकर्ण 16 सेमी और 30 सेमी हैं। इसका परिमाप और क्षेत्रफल ज्ञात कीजिए।',
          steps: [
            'Half-diagonals: d₁/2 = 8 cm, d₂/2 = 15 cm.',
            'Recognize triplet (8, 15, 17): Side s = 17 cm.',
            'Perimeter = 4 × 17 = 68 cm.',
            'Area = 1/2 × 16 × 30 = 240 cm².',
          ],
          answer: 'Perimeter = 68 cm, Area = 240 cm²',
          shortcutTip: 'Half-diagonals (8, 15) immediately trigger hypotenuse side = 17 cm! Perimeter = 4 × 17 = 68 cm.',
        ),
        SolvedExampleModel(
          problem: 'Application in Direct Common Tangent: Two circles of radii 12 cm and 5 cm have centers 25 cm apart. Find the length of their direct common tangent.\nउभयनिष्ठ स्पर्श रेखा: 12 सेमी और 5 सेमी त्रिज्या वाले दो वृत्तों के केंद्रों के बीच की दूरी 25 सेमी है। उनकी उभयनिष्ठ अनुस्पर्श रेखा की लम्बाई ज्ञात कीजिए।',
          steps: [
            'Difference of radii = R − r = 12 − 5 = 7 cm.',
            'Center distance D = 25 cm.',
            'Recognize triplet (7, 24, 25): Missing side = 24 cm.',
            'Length of DCT = 24 cm.',
          ],
          answer: '24 cm',
          shortcutTip: 'DCT = √[D² − (R−r)²]. Triplet (7, 24, 25) with 7 and 25 directly yields DCT = 24 cm!',
        ),
        SolvedExampleModel(
          problem: 'Application in Right Circular Cone: A cone has base radius 7 cm and vertical height 24 cm. Find its curved surface area (CSA).\nलम्ब वृत्तीय शंकु: एक शंकु की आधार त्रिज्या 7 सेमी और ऊंचाई 24 सेमी है। इसका वक्र पृष्ठीय क्षेत्रफल ज्ञात कीजिए।',
          steps: [
            'Radius r = 7 cm, height h = 24 cm.',
            'Recognize triplet (7, 24, 25): Slant height l = 25 cm.',
            'CSA = π r l = (22/7) × 7 × 25 = 550 cm².',
          ],
          answer: '550 cm²',
          shortcutTip: 'Triplet (7, 24, 25) gives slant height l = 25 cm instantly! CSA = 22 × 25 = 550 cm².',
        ),
        SolvedExampleModel(
          problem: 'Application in Trigonometry: If 20 sin θ + 21 cos θ = 29, find the value of tan θ.\nत्रिकोणमिति में अनुप्रयोग: यदि 20 sin θ + 21 cos θ = 29 है, तो tan θ का मान ज्ञात कीजिए।',
          steps: [
            'Check coefficients: 20² + 21² = 400 + 441 = 841 = 29².',
            'Since (20, 21, 29) forms a Pythagorean triplet, divide by 29: (20/29) sin θ + (21/29) cos θ = 1.',
            'sin θ = 20/29 and cos θ = 21/29.',
            'tan θ = sin θ / cos θ = 20/21.',
          ],
          answer: '20/21',
          shortcutTip: 'Standard rule: If a sin θ + b cos θ = c with a² + b² = c², then tan θ = a / b = 20/21 directly!',
        ),
      ],
      practiceQuestions: [
        QuestionModel(
          id: 'pyth_app_q1',
          topicId: 'tri_pythagoras_applications',
          examBadge: 'SSC CGL',
          difficulty: 1,
          prompt: 'A chord of length 30 cm is drawn in a circle of radius 17 cm. Find its perpendicular distance from the center.\nएक 17 सेमी त्रिज्या वाले वृत्त में 30 सेमी लम्बी जीवा खींची गई है। केंद्र से इसकी लम्बवत दूरी ज्ञात कीजिए।',
          options: ['6 cm', '8 cm', '10 cm', '12 cm'],
          correctAnswer: '8 cm',
          explanation: 'Half chord = 15 cm, radius = 17 cm. Triplet (8, 15, 17) gives distance = 8 cm. Option (B).',
        ),
        QuestionModel(
          id: 'pyth_app_q2',
          topicId: 'tri_pythagoras_applications',
          examBadge: 'SSC CHSL',
          difficulty: 1,
          prompt: 'The perimeter of a rhombus is 100 cm and one of its diagonals is 40 cm. Find the length of the other diagonal.\nएक समचतुर्भुज का परिमाप 100 सेमी है और इसका एक विकर्ण 40 सेमी है। दूसरे विकर्ण की लम्बाई ज्ञात कीजिए।',
          options: ['20 cm', '25 cm', '30 cm', '35 cm'],
          correctAnswer: '30 cm',
          explanation: 'Side = 100/4 = 25 cm. Half diagonal = 20 cm. Triplet (15, 20, 25) [5 × (3,4,5)] gives half other diagonal = 15 cm. Full diagonal = 30 cm. Option (C).',
        ),
        QuestionModel(
          id: 'pyth_app_q3',
          topicId: 'tri_pythagoras_applications',
          examBadge: 'RRB NTPC',
          difficulty: 2,
          prompt: 'A right circular cone has volume 1232 cm³ and base radius 7 cm. Find its slant height.\nएक लम्ब वृत्तीय शंकु का आयतन 1232 सेमी³ और आधार त्रिज्या 7 सेमी है। इसकी तिर्यक ऊंचाई ज्ञात कीजिए।',
          options: ['24 cm', '25 cm', '26 cm', '28 cm'],
          correctAnswer: '25 cm',
          explanation: 'Vol = 1/3 π r² h ⇒ 1232 = (1/3) × (22/7) × 49 × h ⇒ h = 24 cm. Triplet (7, 24, 25) gives slant height = 25 cm. Option (B).',
        ),
      ],
    ),
  ];
}
