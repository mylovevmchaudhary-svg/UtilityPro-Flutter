import 'dart:math' as math;
import '../models/tool_model.dart';

final List<ToolDefinition> financeHealthTools = [
  ToolDefinition(
    id: 'fin-emi', name: 'Loan EMI Calculator', category: 'finance',
    description: 'Calculate monthly EMI, total interest, and total payable.',
    inputs: const [
      ToolInput(id: 'p', label: 'Loan Principal', type: ToolInputType.number, defaultValue: '1000000', required: true),
      ToolInput(id: 'r', label: 'Annual Rate (%)', type: ToolInputType.number, defaultValue: '8.5', required: true),
      ToolInput(id: 'm', label: 'Tenure (Months)', type: ToolInputType.number, defaultValue: '120', required: true),
    ],
    run: (i) {
      final p = (i['p'] as num).toDouble(), r = (i['r'] as num).toDouble() / 1200, n = (i['m'] as num).toDouble();
      final emi = r == 0 ? p / n : p * r * math.pow(1 + r, n) / (math.pow(1 + r, n) - 1);
      return ToolResult(output: 'Monthly EMI: ${emi.toStringAsFixed(2)}\nTotal Payment: ${(emi * n).toStringAsFixed(2)}\nTotal Interest: ${(emi * n - p).toStringAsFixed(2)}');
    },
  ),
  ToolDefinition(
    id: 'fin-sip', name: 'SIP Mutual Fund Calculator', category: 'finance',
    description: 'Calculate wealth created from monthly SIP investments.',
    inputs: const [
      ToolInput(id: 'pmt', label: 'Monthly SIP', type: ToolInputType.number, defaultValue: '10000', required: true),
      ToolInput(id: 'r', label: 'Expected Return (% p.a.)', type: ToolInputType.number, defaultValue: '12', required: true),
      ToolInput(id: 'yrs', label: 'Years', type: ToolInputType.number, defaultValue: '15', required: true),
    ],
    run: (i) {
      final pmt = (i['pmt'] as num).toDouble(), r = (i['r'] as num).toDouble() / 1200, n = (i['yrs'] as num).toDouble() * 12;
      final fv = pmt * ((math.pow(1 + r, n) - 1) / r) * (1 + r);
      final inv = pmt * n;
      return ToolResult(output: 'Invested: ${inv.toStringAsFixed(0)}\nEst. Gains: ${(fv - inv).toStringAsFixed(0)}\nTotal Value: ${fv.toStringAsFixed(0)}');
    },
  ),
  ToolDefinition(
    id: 'fin-ci', name: 'Compound Interest Calculator', category: 'finance',
    description: 'Calculate compound interest A = P(1 + r/n)^(nt).',
    inputs: const [
      ToolInput(id: 'p', label: 'Principal', type: ToolInputType.number, defaultValue: '100000', required: true),
      ToolInput(id: 'r', label: 'Annual Rate (%)', type: ToolInputType.number, defaultValue: '8', required: true),
      ToolInput(id: 't', label: 'Years', type: ToolInputType.number, defaultValue: '5', required: true),
      ToolInput(id: 'n', label: 'Compounds/Year', type: ToolInputType.number, defaultValue: '4'),
    ],
    run: (i) {
      final p = (i['p'] as num).toDouble(), r = (i['r'] as num).toDouble() / 100, t = (i['t'] as num).toDouble(), n = (i['n'] as num?)?.toDouble() ?? 12;
      final a = p * math.pow(1 + r / n, n * t);
      return ToolResult(output: 'Final Amount: ${a.toStringAsFixed(2)}\nInterest Earned: ${(a - p).toStringAsFixed(2)}');
    },
  ),
  ToolDefinition(
    id: 'fin-gst', name: 'GST Calculator (India)', category: 'finance',
    description: 'Add or extract GST (5%, 12%, 18%, 28%) with CGST/SGST split.',
    inputs: const [
      ToolInput(id: 'amt', label: 'Amount', type: ToolInputType.number, defaultValue: '1000', required: true),
      ToolInput(id: 'rate', label: 'GST %', type: ToolInputType.dropdown, options: ['5','12','18','28'], defaultValue: '18'),
      ToolInput(id: 'mode', label: 'Mode', type: ToolInputType.dropdown, options: ['Exclusive (Add GST)','Inclusive (Extract GST)'], defaultValue: 'Exclusive (Add GST)'),
    ],
    run: (i) {
      final amt = (i['amt'] as num).toDouble(), r = double.parse(i['rate'] as String);
      if ((i['mode'] as String).startsWith('Exclusive')) {
        final gst = amt * r / 100;
        return ToolResult(output: 'Base: ${amt.toStringAsFixed(2)}\nGST ($r%): ${gst.toStringAsFixed(2)} (CGST ${(gst/2).toStringAsFixed(2)} + SGST ${(gst/2).toStringAsFixed(2)})\nTotal: ${(amt + gst).toStringAsFixed(2)}');
      }
      final base = amt / (1 + r / 100), gst = amt - base;
      return ToolResult(output: 'Base: ${base.toStringAsFixed(2)}\nGST Included: ${gst.toStringAsFixed(2)}\nTotal: ${amt.toStringAsFixed(2)}');
    },
  ),
  ToolDefinition(
    id: 'fin-cagr', name: 'CAGR & Rule of 72 Calculator', category: 'finance',
    description: 'Calculate Compound Annual Growth Rate and doubling time.',
    inputs: const [
      ToolInput(id: 's', label: 'Start Value', type: ToolInputType.number, required: true),
      ToolInput(id: 'e', label: 'End Value', type: ToolInputType.number, required: true),
      ToolInput(id: 'y', label: 'Years', type: ToolInputType.number, required: true),
    ],
    run: (i) {
      final s = (i['s'] as num).toDouble(), e = (i['e'] as num).toDouble(), y = (i['y'] as num).toDouble();
      final cagr = (math.pow(e / s, 1 / y) - 1) * 100;
      return ToolResult(output: 'CAGR: ${cagr.toStringAsFixed(2)}%\nDoubling Time (72/r): ${cagr > 0 ? (72 / cagr).toStringAsFixed(1) : "∞"} years');
    },
  ),
  ToolDefinition(
    id: 'fin-margin', name: 'Profit Margin & Markup Calculator', category: 'finance',
    description: 'Compute profit, margin %, and markup % from cost and revenue.',
    inputs: const [
      ToolInput(id: 'cost', label: 'Cost', type: ToolInputType.number, required: true),
      ToolInput(id: 'rev', label: 'Selling Price', type: ToolInputType.number, required: true),
    ],
    run: (i) {
      final c = (i['cost'] as num).toDouble(), r = (i['rev'] as num).toDouble(), p = r - c;
      return ToolResult(output: 'Profit: ${p.toStringAsFixed(2)}\nMargin: ${((p / r) * 100).toStringAsFixed(2)}%\nMarkup: ${((p / c) * 100).toStringAsFixed(2)}%');
    },
  ),
  ToolDefinition(
    id: 'hlth-bmi', name: 'BMI & Ideal Weight Calculator', category: 'health',
    description: 'Calculate Body Mass Index, WHO category, and Devine ideal weight.',
    inputs: const [
      ToolInput(id: 'w', label: 'Weight (kg)', type: ToolInputType.number, defaultValue: '70', required: true),
      ToolInput(id: 'h', label: 'Height (cm)', type: ToolInputType.number, defaultValue: '175', required: true),
      ToolInput(id: 'sex', label: 'Sex', type: ToolInputType.dropdown, options: ['Male','Female'], defaultValue: 'Male'),
    ],
    run: (i) {
      final w = (i['w'] as num).toDouble(), h = (i['h'] as num).toDouble();
      final bmi = w / math.pow(h / 100, 2);
      final cat = bmi < 18.5 ? 'Underweight' : bmi < 25 ? 'Normal' : bmi < 30 ? 'Overweight' : 'Obese';
      final ibw = (i['sex'] == 'Male' ? 50.0 : 45.5) + 2.3 * ((h / 2.54) - 60);
      return ToolResult(output: 'BMI: ${bmi.toStringAsFixed(2)} ($cat)\nIdeal Weight (Devine): ${ibw.toStringAsFixed(1)} kg');
    },
  ),
  ToolDefinition(
    id: 'hlth-tdee', name: 'BMR & TDEE Daily Calorie Calculator', category: 'health',
    description: 'Calculate Mifflin-St Jeor BMR and maintenance TDEE calories.',
    inputs: const [
      ToolInput(id: 'w', label: 'Weight (kg)', type: ToolInputType.number, defaultValue: '70', required: true),
      ToolInput(id: 'h', label: 'Height (cm)', type: ToolInputType.number, defaultValue: '175', required: true),
      ToolInput(id: 'age', label: 'Age', type: ToolInputType.number, defaultValue: '26', required: true),
      ToolInput(id: 'sex', label: 'Sex', type: ToolInputType.dropdown, options: ['Male','Female'], defaultValue: 'Male'),
      ToolInput(id: 'act', label: 'Activity', type: ToolInputType.dropdown, options: ['1.2 Sedentary','1.375 Light','1.55 Moderate','1.725 Active'], defaultValue: '1.55 Moderate'),
    ],
    run: (i) {
      final bmr = 10 * (i['w'] as num).toDouble() + 6.25 * (i['h'] as num).toDouble() - 5 * (i['age'] as num).toDouble() + (i['sex'] == 'Male' ? 5 : -161);
      final mult = double.parse((i['act'] as String).split(' ').first);
      final tdee = bmr * mult;
      return ToolResult(output: 'BMR: ${bmr.round()} kcal/day\nMaintenance TDEE: ${tdee.round()} kcal/day\nFat Loss (-500): ${(tdee - 500).round()} kcal/day\nMuscle Gain (+300): ${(tdee + 300).round()} kcal/day');
    },
  ),
  ToolDefinition(
    id: 'hlth-hr-zones', name: 'Heart Rate Training Zones', category: 'health',
    description: 'Calculate 5 cardio heart rate zones from age.',
    inputs: const [ToolInput(id: 'age', label: 'Age', type: ToolInputType.number, defaultValue: '26', required: true)],
    run: (i) {
      final maxHr = 220 - (i['age'] as num).toInt();
      return ToolResult(output: 'Max HR: $maxHr bpm\nZ1 (50-60%): ${(maxHr*0.5).round()}-${(maxHr*0.6).round()} bpm\nZ2 (60-70%): ${(maxHr*0.6).round()}-${(maxHr*0.7).round()} bpm\nZ3 (70-80%): ${(maxHr*0.7).round()}-${(maxHr*0.8).round()} bpm\nZ4 (80-90%): ${(maxHr*0.8).round()}-${(maxHr*0.9).round()} bpm\nZ5 (90-100%): ${(maxHr*0.9).round()}-$maxHr bpm');
    },
  ),
  ToolDefinition(
    id: 'hlth-1rm', name: '1 Rep Max (1RM) Strength Calculator', category: 'health',
    description: 'Estimate 1RM using Epley & Brzycki formulas.',
    inputs: const [
      ToolInput(id: 'w', label: 'Weight Lifted', type: ToolInputType.number, defaultValue: '80', required: true),
      ToolInput(id: 'r', label: 'Reps (1-15)', type: ToolInputType.number, defaultValue: '8', required: true),
    ],
    run: (i) {
      final w = (i['w'] as num).toDouble(), r = (i['r'] as num).toDouble();
      final epley = r == 1 ? w : w * (1 + r / 30);
      final brz = w * (36 / (37 - r));
      return ToolResult(output: 'Epley 1RM: ${epley.toStringAsFixed(1)}\nBrzycki 1RM: ${brz.toStringAsFixed(1)}');
    },
  ),
  ToolDefinition(
    id: 'hlth-water', name: 'Daily Water & Protein Calculator', category: 'health',
    description: 'Recommend daily water (Liters) and protein (grams) by weight.',
    inputs: const [ToolInput(id: 'w', label: 'Weight (kg)', type: ToolInputType.number, defaultValue: '70', required: true)],
    run: (i) {
      final w = (i['w'] as num).toDouble();
      return ToolResult(output: 'Daily Water: ${(w * 0.035).toStringAsFixed(2)} Liters\nProtein (Sedentary 0.8g/kg): ${(w * 0.8).round()} g\nProtein (Active/Gym 1.8g/kg): ${(w * 1.8).round()} g');
    },
  ),
];
