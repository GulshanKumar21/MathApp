// 🎯 100% VERIFIED COMMERCIAL ARITHMETIC CONCEPT FORMULAS
// Covers: Percentage, Profit & Loss, and Discount with exam-level theory,
// golden shortcut formulas, step-by-step solved walkthroughs, and verbatim PYQs.

import '../models/concept_formula_model.dart';
import '../models/math_models.dart';

final List<ConceptFormulaModel> commercialArithmeticConceptFormulas = [
  // =========================================================================
  // CONCEPT 5: PRICE, CONSUMPTION & EXPENDITURE (THE AB-RULE)
  // =========================================================================
  ConceptFormulaModel(
    id: 'comm_concept_pce_ab_rule',
    pillar: ConceptPillar.fractionPercentage,
    title: 'Concept 5: Price, Consumption & Expenditure (AB Rule)',
    subtitle: 'मूल्य, खपत और व्यय — AB नियम (5-Second Exam Hack)',
    formula: 'Price × Consumption = Expenditure | If Price ↑ a/b, Consumption ↓ a/(a + b)',
    keyConditions: [
      'Golden Rule: If Expenditure remains constant, Price and Consumption are strictly inversely proportional: P ∝ 1/C.',
      'The AB Rule: If Price increases by +a/b (+X%), Consumption must decrease by -a/(a + b) to keep total expenditure unchanged.',
      'Examples: If Price ↑ 25% (+1/4) ⇒ Consumption ↓ 1/(4 + 1) = 1/5 = 20%.',
      'If Price ↑ 20% (+1/5) ⇒ Consumption ↓ 1/(5 + 1) = 1/6 = 16.66%.',
      'If Price ↓ 20% (-1/5) ⇒ Consumption ↑ 1/(5 - 1) = 1/4 = 25%.',
      'When Expenditure also changes: Final Exp Ratio = (P1 × C1) : (P2 × C2).',
    ],
    explanation:
        'In competitive exams like SSC CGL and Railway NTPC, price-consumption problems are extremely frequent. Instead of writing long algebraic equations with 100 or x, convert the percentage into fraction a/b and immediately read off the answer using the reciprocal AB Rule in 3 seconds.',
    solvedExamples: [
      SolvedExampleModel(
        problem:
            'If the price of sugar increases by 25%, by what percent must a household reduce its consumption so that the expenditure remains the same?',
        steps: [
          'Step 1: Convert the percentage increase into a fraction: 25% = +1/4.',
          'Step 2: Here a = 1 and b = 4.',
          'Step 3: Apply the AB Rule for reduction: -a / (a + b) = -1 / (4 + 1) = -1/5.',
          'Step 4: Convert 1/5 into percentage: 1/5 × 100% = 20%.',
        ],
        answer: '20%',
        shortcutTip:
            '⚡ 2-Second Trick: +1/4 increase always balances with 1/(4 + 1) = 1/5 = 20% decrease!',
      ),
      SolvedExampleModel(
        problem:
            'The price of petrol decreases by 20%. By how much percent can a motorist increase travel (consumption) keeping his fuel bill constant?',
        steps: [
          'Step 1: Convert reduction to fraction: 20% decrease = -1/5.',
          'Step 2: Here a = 1 and b = 5.',
          'Step 3: Apply inverse rule: +a / (b - a) = +1 / (5 - 1) = +1/4.',
          'Step 4: 1/4 = 25% increase.',
        ],
        answer: '25%',
        shortcutTip:
            '⚡ -1/5 reduction balances with +1/(5 - 1) = +1/4 = 25% increase!',
      ),
    ],
    practiceQuestions: [
      QuestionModel(
        id: 'comm_q1_pce',
        topicId: 'comm_pce',
        examBadge: 'SSC CGL 2024',
        prompt:
            'The price of petrol increased by 25%. By what percentage should a motorist reduce petrol consumption so that expenditure on petrol remains unchanged?\n\nपेट्रोल की कीमत में 25% की वृद्धि हुई। एक वाहन चालक को पेट्रोल की खपत में कितने प्रतिशत की कमी करनी चाहिए ताकि पेट्रोल पर व्यय अपरिवर्तित रहे?',
        options: ['20%', '25%', '15%', '16.66%'],
        correctAnswer: '20%',
        explanation:
            'Price ↑ 25% (+1/4) ⇒ Consumption must ↓ by 1/(4 + 1) = 1/5 = 20%. Option (A).',
      ),
      QuestionModel(
        id: 'comm_q2_pce',
        topicId: 'comm_pce',
        examBadge: 'RRB NTPC',
        prompt:
            'If the price of cooking oil decreases by 20%, by what percent should consumption increase so that expenditure remains unchanged?\n\nयदि खाना पकाने के तेल की कीमत में 20% की कमी होती है, तो खपत में कितने प्रतिशत की वृद्धि होनी चाहिए ताकि व्यय अपरिवर्तित रहे?',
        options: ['20%', '25%', '16.67%', '30%'],
        correctAnswer: '25%',
        explanation:
            'Price ↓ 20% (-1/5) ⇒ Consumption must ↑ by 1/(5 - 1) = 1/4 = 25%. Option (B).',
      ),
    ],
  ),

  // =========================================================================
  // CONCEPT 6: SUCCESSIVE PERCENTAGE CHANGE & POPULATION GROWTH
  // =========================================================================
  ConceptFormulaModel(
    id: 'comm_concept_successive_change',
    pillar: ConceptPillar.fractionPercentage,
    title: 'Concept 6: Successive Percentage & Population Growth',
    subtitle: 'क्रमागत प्रतिशत परिवर्तन एवं जनसंख्या वृद्धि/अवमूल्यन',
    formula: 'Net Change = x + y + (xy / 100)% | Population = P × (1 ± R/100)ⁿ',
    keyConditions: [
      'Successive formula: Net % change = x + y + (x·y)/100, where positive values denote increase and negative values denote decrease.',
      'Equal increase and decrease by x%: Always a NET LOSS/DECREASE of (x/10)² % = x²/100 %.',
      'Population growth: After n years, P_final = P_initial × (1 + R/100)ⁿ.',
      'Machine depreciation: Value after n years = P × (1 - R/100)ⁿ.',
      'Three successive changes: Combine first two using formula, then combine the result with the third.',
    ],
    explanation:
        'When a quantity changes and then changes again on the newly altered base, successive percentage formulas apply. In geometry (rectangle length & breadth changes) and commercial math (population, machine depreciation), this formula eliminates multi-step arithmetic.',
    solvedExamples: [
      SolvedExampleModel(
        problem:
            'The salary of a worker is first increased by 20% and then decreased by 20%. What is the net percentage change in his salary?',
        steps: [
          'Step 1: Here x = +20% and y = -20%.',
          'Step 2: Net change = 20 - 20 + (20 × -20) / 100.',
          'Step 3: = 0 - 400 / 100 = -4%.',
          'Step 4: Negative sign indicates net decrease.',
        ],
        answer: '4% decrease',
        shortcutTip:
            '⚡ Direct Exam Hack: For equal +x% and -x%, net change is ALWAYS a decrease of x²/100 % = 20²/100 = 4% decrease!',
      ),
    ],
    practiceQuestions: [
      QuestionModel(
        id: 'comm_q3_succ',
        topicId: 'comm_succ',
        examBadge: 'SSC CHSL',
        prompt:
            'The population of a city increases by 10% in the first year and decreases by 10% in the second year. If the initial population was 1,00,000, what is the population at the end of 2 years?\n\nएक शहर की जनसंख्या में पहले वर्ष 10% की वृद्धि होती है और दूसरे वर्ष 10% की कमी होती है। यदि प्रारंभिक जनसंख्या 1,00,000 थी, तो 2 वर्ष के अंत में जनसंख्या क्या होगी?',
        options: ['1,00,000', '99,000', '98,000', '1,01,000'],
        correctAnswer: '99,000',
        explanation:
            'Net % change = - (10²/100)% = -1%. Final Population = 1,00,000 × (100 - 1)/100 = 99,000. Option (B).',
      ),
      QuestionModel(
        id: 'comm_q4_succ',
        topicId: 'comm_succ',
        examBadge: 'SSC CGL',
        prompt:
            'The length of a rectangle is increased by 20% and its breadth is decreased by 10%. Find the net percentage change in its area.\n\nएक आयत की लंबाई में 20% की वृद्धि की जाती है और उसकी चौड़ाई में 10% की कमी की जाती है। इसके क्षेत्रफल में शुद्ध प्रतिशत परिवर्तन ज्ञात कीजिए।',
        options: ['8% increase', '10% increase', '8% decrease', '12% increase'],
        correctAnswer: '8% increase',
        explanation:
            'Net Area % = 20 - 10 + (20 × -10)/100 = 10 - 2 = +8% increase. Option (A).',
      ),
    ],
  ),

  // =========================================================================
  // CONCEPT 7: ELECTION & MAJORITY VOTES
  // =========================================================================
  ConceptFormulaModel(
    id: 'comm_concept_election_votes',
    pillar: ConceptPillar.fractionPercentage,
    title: 'Concept 7: Election Winner-Loser & Majority Formula',
    subtitle: 'चुनाव — विजेता, उपविजेता एवं जीत का अंतर (Majority Rule)',
    formula: 'Winner % - Loser % = Majority Margin % | Total Valid Votes = Margin ÷ (% Diff)',
    keyConditions: [
      'In a 2-candidate election: Winner % + Loser % = 100% of Valid Votes.',
      'Margin of Victory = (Winner % - Loser % ) × Total Valid Votes / 100.',
      'If Winner gets W% (where W > 50%), then Loser gets (100 - W)%. Margin % = W - (100 - W) = (2W - 100)%.',
      'When invalid votes exist: Valid Votes = Total Polled Votes - Invalid Votes.',
      'When votes not cast: Polled Votes = Total Registered Voters × (Turnout % / 100).',
    ],
    explanation:
        'Election problems in SSC CGL and Railway typically give the percentage votes won by the winner and the vote margin by which he defeated the opponent. Simply equate the difference percentage to the margin.',
    solvedExamples: [
      SolvedExampleModel(
        problem:
            'In an election between two candidates, the winning candidate got 65% of the valid votes and won by a majority of 2,400 votes. Find the total number of valid votes polled.',
        steps: [
          'Step 1: Winner received = 65% of valid votes.',
          'Step 2: Loser received = 100% - 65% = 35% of valid votes.',
          'Step 3: Majority difference in % = 65% - 35% = 30%.',
          'Step 4: Given 30% of Valid Votes = 2,400 ⇒ 1% = 80 ⇒ 100% = 8,000 votes.',
        ],
        answer: '8,000',
        shortcutTip:
            '⚡ 5-Second Trick: (2 × 65 - 100)% = 30% = 2,400 ⇒ Total = 2,400 / 0.30 = 8,000!',
      ),
    ],
    practiceQuestions: [
      QuestionModel(
        id: 'comm_q5_elec',
        topicId: 'comm_elec',
        examBadge: 'SSC CGL Mains 2024',
        prompt:
            'In an election between two candidates, one got 58% of the valid votes and won by a margin of 1,120 votes. What was the total number of valid votes polled?\n\nदो उम्मीदवारों के बीच एक चुनाव में, एक उम्मीदवार को 58% वैध मत मिले और वह 1,120 मतों के अंतर से जीत गया। कुल कितने वैध मत पड़े?',
        options: ['7,000', '6,500', '7,200', '8,000'],
        correctAnswer: '7,000',
        explanation:
            'Winner % = 58%, Loser % = 42%. Difference = 58% - 42% = 16%. Total Valid Votes = 1,120 ÷ 0.16 = 7,000. Option (A).',
      ),
    ],
  ),

  // =========================================================================
  // CONCEPT 8: CP, SP & PROFIT/LOSS FRACTIONAL MULTIPLIERS
  // =========================================================================
  ConceptFormulaModel(
    id: 'comm_concept_cp_sp_multipliers',
    pillar: ConceptPillar.fractionPercentage,
    title: 'Concept 8: Cost Price, Selling Price & Multiplier Shortcuts',
    subtitle: 'क्रय मूल्य, विक्रय मूल्य एवं आनुपातिक गुणक (Fraction Multipliers)',
    formula: 'SP = CP × (100 ± P/L%) / 100 | Profit on SP (1/n) = Profit on CP (1/(n - 1))',
    keyConditions: [
      'Profit % is always calculated on Cost Price (CP) unless explicitly stated otherwise: Profit % = (Profit / CP) × 100.',
      'Fraction Multiplier: 25% profit = 1/4 profit ⇒ CP = 4 units, SP = 4 + 1 = 5 units. Ratio CP : SP = 4 : 5.',
      'Loss Multiplier: 20% loss = 1/5 loss ⇒ CP = 5 units, SP = 5 - 1 = 4 units. Ratio CP : SP = 5 : 4.',
      'Profit calculated on SP Trap: If profit is 1/n of SP, then CP = n - 1 units. True Profit on CP = 1/(n - 1) × 100%.',
      'Example: 20% profit on SP (1/5) = 1/(5 - 1) = 1/4 = 25% true profit on CP!',
    ],
    explanation:
        'Examiners regularly test whether students realize that profit on SP is always smaller in percentage than true profit on CP. By converting percentages into CP:SP ratios, you bypass all decimal division.',
    solvedExamples: [
      SolvedExampleModel(
        problem:
            'A shopkeeper calculates his profit percentage on the Selling Price and claims it to be 20%. What is his actual profit percentage on Cost Price?',
        steps: [
          'Step 1: Profit on SP = 20% = 1/5.',
          'Step 2: This means if Selling Price (SP) = 5 units, Profit = 1 unit.',
          'Step 3: Cost Price (CP) = SP - Profit = 5 - 1 = 4 units.',
          'Step 4: Actual Profit % on CP = (Profit / CP) × 100% = (1 / 4) × 100% = 25%.',
        ],
        answer: '25%',
        shortcutTip:
            '⚡ Shortcut: Profit 1/n on SP is ALWAYS 1/(n - 1) on CP! 1/5 on SP = 1/4 = 25% on CP!',
      ),
    ],
    practiceQuestions: [
      QuestionModel(
        id: 'comm_q6_cpsp',
        topicId: 'comm_cpsp',
        examBadge: 'SSC GD 2024',
        prompt:
            'The difference between the cost price and selling price of an article is Rs. 100. If the profit is 40%, what is the selling price of the article?\n\nएक वस्तु के क्रय मूल्य और विक्रय मूल्य का अंतर ₹100 है। यदि लाभ 40% है, तो वस्तु का विक्रय मूल्य क्या है?',
        options: ['Rs. 250', 'Rs. 300', 'Rs. 350', 'Rs. 400'],
        correctAnswer: 'Rs. 350',
        explanation:
            'Difference between CP and SP = Profit = Rs. 100. Since Profit % = 40%, 40% of CP = 100 ⇒ CP = 250. Selling Price = CP + Profit = 250 + 100 = Rs. 350. Option (C).',
      ),
    ],
  ),

  // =========================================================================
  // CONCEPT 9: CP OF X ITEMS = SP OF Y ITEMS
  // =========================================================================
  ConceptFormulaModel(
    id: 'comm_concept_cp_x_eq_sp_y',
    pillar: ConceptPillar.fractionPercentage,
    title: 'Concept 9: CP of X Articles = SP of Y Articles',
    subtitle: 'X वस्तुओं का क्रय मूल्य = Y वस्तुओं का विक्रय मूल्य',
    formula: 'CP × X = SP × Y  ⇒  CP / SP = Y / X | Profit % = (X - Y) / Y × 100',
    keyConditions: [
      'When CP of X articles = SP of Y articles, invert the numbers to get price ratio: CP : SP = Y : X.',
      'If X > Y: Profit occurs. Profit % = (X - Y) / Y × 100%.',
      'If X < Y: Loss occurs. Loss % = (Y - X) / Y × 100%.',
      'The base in the denominator is ALWAYS the number of articles sold (Y), NOT X!',
    ],
    explanation:
        'A classic exam trap: students mistakenly put X in the denominator. Since profit is evaluated against cost, and selling Y articles recovers the entire investment of X articles, the gain is (X - Y) articles on an outlay of Y articles.',
    solvedExamples: [
      SolvedExampleModel(
        problem:
            'If the cost price of 15 pens is equal to the selling price of 12 pens, find the profit or loss percentage.',
        steps: [
          'Step 1: Write equation: 15 × CP = 12 × SP.',
          'Step 2: Rearrange to ratio: CP / SP = 12 / 15 = 4 / 5.',
          'Step 3: CP = 4 units, SP = 5 units. Profit = 5 - 4 = 1 unit.',
          'Step 4: Profit % = (1 / 4) × 100% = 25%.',
        ],
        answer: '25% Profit',
        shortcutTip:
            '⚡ 2-Second Hack: Profit % = (15 - 12) / 12 × 100% = 3/12 = 1/4 = 25%!',
      ),
    ],
    practiceQuestions: [
      QuestionModel(
        id: 'comm_q7_cpxspy',
        topicId: 'comm_cpxspy',
        examBadge: 'SSC CPO',
        prompt:
            'If the cost price of 20 apples is equal to the selling price of 25 apples, what is the loss percentage?\n\nयदि 20 सेबों का क्रय मूल्य 25 सेबों के विक्रय मूल्य के बराबर है, तो हानि प्रतिशत क्या है?',
        options: ['20%', '25%', '15%', '10%'],
        correctAnswer: '20%',
        explanation:
            'CP / SP = 25 / 20 = 5 / 4. Loss = 5 - 4 = 1 unit on CP of 5 units. Loss % = 1/5 × 100% = 20%. Option (A).',
      ),
    ],
  ),

  // =========================================================================
  // CONCEPT 10: SAME SP WITH EQUAL PROFIT AND LOSS (SP1 = SP2)
  // =========================================================================
  ConceptFormulaModel(
    id: 'comm_concept_same_sp_equal_pl',
    pillar: ConceptPillar.fractionPercentage,
    title: 'Concept 10: Equal SP with Same % Profit & Loss',
    subtitle: 'समान विक्रय मूल्य — एक पर x% लाभ, दूसरे पर x% हानि',
    formula: 'When SP₁ = SP₂ & Profit % = Loss % = x%  ⇒  Always a Net LOSS of (x / 10)² %',
    keyConditions: [
      'Condition 1: Selling prices of both articles MUST be equal (SP1 = SP2).',
      'Condition 2: The percentage gain on one must exactly equal the percentage loss on the other (x%).',
      'Golden Result: There is ALWAYS an overall net LOSS. Never no-profit-no-loss!',
      'Net Loss Formula: Loss % = (x² / 100)% = (x / 10)² %.',
      'Absolute Loss Amount: Loss in Rs. = 2 × SP × x² / (100² - x²).',
    ],
    explanation:
        '90% of unprepared students intuitively think +x% and -x% cancel each other out to yield 0% (No Profit, No Loss). Because the base CP of the loss-making article is much larger than the base CP of the profit-making article, the loss in absolute terms always outweighs the gain.',
    solvedExamples: [
      SolvedExampleModel(
        problem:
            'A man sells two houses for Rs. 12 lakhs each. On one he earns 20% profit and on the other he suffers a 20% loss. What is his net gain or loss in the whole transaction?',
        steps: [
          'Step 1: Check conditions: SP1 = SP2 = Rs. 12 lakhs, and % Profit = % Loss = 20%.',
          'Step 2: Formula for Net Loss % = (20 / 10)² % = 2² % = 4% Loss.',
          'Step 3: Total SP = 12 + 12 = 24 lakhs.',
          'Step 4: Since overall loss is 4%, Total SP represents 96% of total CP.',
          'Step 5: Total Loss in Rs. = 24 × (4 / 96) = 24 / 24 = 1 lakh.',
        ],
        answer: 'Loss of 4% (Rs. 1 Lakh)',
        shortcutTip:
            '⚡ Examiner Trap: Answer is NEVER "No Profit No Loss"! Loss % = 20²/100 = 4%!',
      ),
    ],
    practiceQuestions: [
      QuestionModel(
        id: 'comm_q8_samesp',
        topicId: 'comm_samesp',
        examBadge: 'SSC CGL Tier-II',
        prompt:
            'Two horses were sold for Rs. 1,920 each. First was sold at 20% profit and second at 20% loss. What was the total profit or loss in the transaction?\n\nदो घोड़े ₹1,920 प्रत्येक की दर से बेचे गए। पहला 20% लाभ पर और दूसरा 20% हानि पर बेचा गया। सौदे में कुल कितना लाभ या हानि हुई?',
        options: ['4% loss (Rs. 160)', 'No profit no loss', '4% profit', '2% loss'],
        correctAnswer: '4% loss (Rs. 160)',
        explanation:
            'Net % = -(20²/100)% = -4% loss. Total SP = 2 × 1920 = 3840. Loss = 3840 × (4 / 96) = Rs. 160. Option (A).',
      ),
    ],
  ),

  // =========================================================================
  // CONCEPT 11: DISHONEST DEALER & CHEATING WEIGHT
  // =========================================================================
  ConceptFormulaModel(
    id: 'comm_concept_dishonest_shopkeeper',
    pillar: ConceptPillar.fractionPercentage,
    title: 'Concept 11: Dishonest Shopkeeper & Weight Tricks',
    subtitle: 'बेईमान दुकानदार — कम तोलने पर शुद्ध लाभ प्रतिशत',
    formula: 'Gain % = [Error / (True Weight - Error)] × 100  |  SP/CP = Given Weight / True Weight',
    keyConditions: [
      'When selling at Cost Price but using false weight: Gain % = [Error / (True Weight - Error)] × 100%.',
      'The denominator is ALWAYS the ACTUAL WEIGHT GIVEN to the customer (False Weight), NEVER 1 kg / 1000g!',
      'Example: Using 900g instead of 1000g: Error = 100g, Given Weight = 900g ⇒ Gain = (100 / 900) × 100% = 11 1/9%.',
      'Compound Cheating (Cheats both buying and selling): Net Multiplier = (Weight Taken / Standard Weight) × (Standard Weight / Weight Given).',
    ],
    explanation:
        'A dishonest shopkeeper makes profit from the goods he withholds. Since he only parts with the false weight, his investment is strictly the false weight. Hence the profit must be divided by the false weight given.',
    solvedExamples: [
      SolvedExampleModel(
        problem:
            'A dishonest merchant sells his grocery at cost price, but uses a false weight of 950 grams for a kilogram weight. Find his percentage profit.',
        steps: [
          'Step 1: Standard True Weight = 1000 g.',
          'Step 2: Weight actually given to customer = 950 g.',
          'Step 3: Error (profit withheld) = 1000 - 950 = 50 g.',
          'Step 4: Profit % = (Error / False Weight Given) × 100% = (50 / 950) × 100%.',
          'Step 5: 50 / 950 = 1 / 19 = 5 5/19%.',
        ],
        answer: '5 5/19%',
        shortcutTip:
            '⚡ Beware! Never divide by 1000! Base is ALWAYS what left the shop (950g): 50/950 = 1/19 = 5.26%!',
      ),
    ],
    practiceQuestions: [
      QuestionModel(
        id: 'comm_q9_dishonest',
        topicId: 'comm_dishonest',
        examBadge: 'SSC CGL 2024',
        prompt:
            'A shopkeeper sells sugar at cost price but uses a weight of 800 grams instead of 1 kg. What is his profit percentage?\n\nएक दुकानदार क्रय मूल्य पर चीनी बेचता है लेकिन 1 किग्रा के स्थान पर 800 ग्राम के बाट का उपयोग करता है। उसका लाभ प्रतिशत क्या है?',
        options: ['25%', '20%', '16.66%', '30%'],
        correctAnswer: '25%',
        explanation:
            'Gain % = [Error / False Weight] × 100 = [200 / 800] × 100% = 1/4 × 100% = 25%. Option (A).',
      ),
    ],
  ),

  // =========================================================================
  // CONCEPT 12: SINGLE EQUIVALENT SUCCESSIVE DISCOUNT
  // =========================================================================
  ConceptFormulaModel(
    id: 'comm_concept_successive_discount',
    pillar: ConceptPillar.fractionPercentage,
    title: 'Concept 12: Successive Discounts (बट्टा / छूट)',
    subtitle: 'एकल समतुल्य बट्टा — 2 एवं 3 क्रमिक छूट का फॉर्मूला',
    formula: 'Equivalent Discount (2) = d₁ + d₂ - (d₁·d₂ / 100)% | Ratio Method: MP : SP',
    keyConditions: [
      'Two successive discounts d1 and d2: Equivalent single discount = d1 + d2 - (d1 × d2 / 100)%.',
      'The equivalent discount is ALWAYS LESS than the simple arithmetic sum (d1 + d2).',
      'Three successive discounts: Combine first two, then combine with third, or use the Ratio Multiplier: SP = MP × (1 - d1/100) × (1 - d2/100) × (1 - d3/100).',
      'Fractional discounts: 12.5% (= 1/8) and 14.28% (= 1/7) are solved 10x faster with MP : SP ratios: 8→7 and 7→6 ⇒ 8→6 = 25% discount!',
    ],
    explanation:
        'In retail and exams, successive discounts are offered one after another on the reducing price balance. For standard numbers, the formula d1 + d2 - d1·d2/100 is quickest; for fractional rates, chain multiplication of fractions is unbeatable.',
    solvedExamples: [
      SolvedExampleModel(
        problem:
            'Find the single discount equivalent to two successive discounts of 20% and 10%.',
        steps: [
          'Step 1: Here d1 = 20% and d2 = 10%.',
          'Step 2: Formula = d1 + d2 - (d1 × d2) / 100.',
          'Step 3: = 20 + 10 - (20 × 10) / 100 = 30 - 2 = 28%.',
        ],
        answer: '28%',
        shortcutTip:
            '⚡ 2-Second Hack: 20 + 10 - 2 = 28% in mental math!',
      ),
    ],
    practiceQuestions: [
      QuestionModel(
        id: 'comm_q10_discequiv',
        topicId: 'comm_discequiv',
        examBadge: 'SSC CHSL 2023',
        prompt:
            'Find the single discount equivalent to two successive discounts of 15% and 20%.\n\n15% और 20% की दो क्रमिक छूटों के बराबर एकल छूट ज्ञात कीजिए।',
        options: ['32%', '35%', '30%', '33%'],
        correctAnswer: '32%',
        explanation:
            'D = 15 + 20 - (15 × 20)/100 = 35 - 3 = 32%. Option (A).',
      ),
    ],
  ),

  // =========================================================================
  // CONCEPT 13: BUY X GET Y FREE & MARKUP RATIO
  // =========================================================================
  ConceptFormulaModel(
    id: 'comm_concept_buy_x_get_y_markup',
    pillar: ConceptPillar.fractionPercentage,
    title: 'Concept 13: Buy X Get Y Free & Markup Golden Ratio',
    subtitle: 'X खरीदें Y मुफ्त पाएं एवं MP/CP गोल्डन अनुपात सूत्र',
    formula: 'Discount % = [Y / (X + Y)] × 100 | MP / CP = (100 + P%) / (100 - D%)',
    keyConditions: [
      'Buy X Get Y Free: Total items handed over = X + Y. Free items = Y.',
      'Discount % = [Free Items / Total Items] × 100 = [Y / (X + Y)] × 100%.',
      'Example: "Buy 4 Get 1 Free" ⇒ Discount % = 1 / (4 + 1) = 1/5 = 20%!',
      'Example: "Buy 5 Get 3 Free" ⇒ Discount % = 3 / (5 + 3) = 3/8 = 37.5%!',
      'Golden Ratio linking MP, CP, Profit and Discount: MP / CP = (100 + P%) / (100 - D%).',
      'If no discount is given, Marked Price becomes the Selling Price (MP = SP).',
    ],
    explanation:
        'Retail scheme discounts like "Buy 4 Get 1 Free" confuse candidates because they divide by 4. But the shopkeeper gives 5 items from his shelf, so the customer receives 1 item free out of 5! The Golden Ratio MP/CP = (100+P)/(100-D) solves 80% of Tier-II markup problems in one line.',
    solvedExamples: [
      SolvedExampleModel(
        problem:
            'A shop offers a scheme: "Buy 5, Get 3 Free". What is the effective discount percentage?',
        steps: [
          'Step 1: Total items received by customer = 5 + 3 = 8 items.',
          'Step 2: Free items given = 3 items.',
          'Step 3: Effective Discount % = (Free Items / Total Items) × 100%.',
          'Step 4: = (3 / 8) × 100% = 37.5%.',
        ],
        answer: '37.5%',
        shortcutTip:
            '⚡ Formula: Free / Total = 3 / (5 + 3) = 3/8 = 37.5% immediately!',
      ),
      SolvedExampleModel(
        problem:
            'A trader marks his goods so as to make 20% profit after allowing a discount of 10%. Find the ratio of Marked Price to Cost Price.',
        steps: [
          'Step 1: Apply Golden Ratio: MP / CP = (100 + P%) / (100 - D%).',
          'Step 2: Here P = 20% and D = 10%.',
          'Step 3: MP / CP = (100 + 20) / (100 - 10) = 120 / 90 = 4 / 3.',
        ],
        answer: '4 : 3',
        shortcutTip:
            '⚡ Direct Golden Ratio: MP/CP = 120/90 = 4/3 in 1 line!',
      ),
    ],
    practiceQuestions: [
      QuestionModel(
        id: 'comm_q11_buyx',
        topicId: 'comm_buyx',
        examBadge: 'SSC CGL Mains',
        prompt:
            'A clothing brand offers a scheme: "Buy 3 Get 2 Free". What is the effective discount percentage offered to customers?\n\nएक कपड़ों का ब्रांड एक योजना पेश करता है: "3 खरीदें 2 मुफ्त पाएं"। ग्राहकों को दी जाने वाली प्रभावी छूट प्रतिशत क्या है?',
        options: ['40%', '50%', '33.33%', '66.66%'],
        correctAnswer: '40%',
        explanation:
            'Free items = 2, Total items = 3 + 2 = 5. Discount % = (2 / 5) × 100% = 40%. Option (A).',
      ),
      QuestionModel(
        id: 'comm_q12_markup',
        topicId: 'comm_markup',
        examBadge: 'SSC CHSL',
        prompt:
            'A dealer marks his goods 40% above the cost price and allows a discount of 20% on the marked price. What is his profit percentage?\n\nएक डीलर अपने माल पर क्रय मूल्य से 40% अधिक अंकित करता है और अंकित मूल्य पर 20% की छूट देता है। उसका लाभ प्रतिशत क्या है?',
        options: ['12%', '20%', '16%', '15%'],
        correctAnswer: '12%',
        explanation:
            'Let CP = 100. MP = 140. Discount 20% on 140 = 28. SP = 140 - 28 = 112. Profit = 112 - 100 = 12%. Option (A).',
      ),
    ],
  ),
];
