import 'dart:math' as math;
import '../models/tool_model.dart';

// Curated, high-demand Student, Daily, Creator & Developer tools (no filler)
final List<ToolDefinition> expandedTools = [
  // ---- STUDENT & ACADEMIC TOOLS ----
  ToolDefinition(
    id: 'stu-cgpa', name: 'CGPA to Percentage & GPA Converter', category: 'math',
    description: 'Convert CGPA (10-point scale) to % or 4.0 US GPA.',
    inputs: const [
      ToolInput(id: 'cgpa', label: 'CGPA (0 - 10)', type: ToolInputType.number, defaultValue: '8.5', required: true),
    ],
    run: (i) {
      final c = (i['cgpa'] as num).toDouble().clamp(0, 10);
      return ToolResult(output: 'CGPA: $c / 10\nPercentage (CBSE/Standard ×9.5): ${(c * 9.5).toStringAsFixed(2)}%\nPercentage (Direct ×10): ${(c * 10).toStringAsFixed(1)}%\nApprox US GPA (4.0 scale): ${((c / 10) * 4).toStringAsFixed(2)}');
    },
  ),
  ToolDefinition(
    id: 'stu-marks', name: 'Exam Marks & Grade Calculator', category: 'math',
    description: 'Calculate total %, grade, and pass/distinction status from marks.',
    inputs: const [
      ToolInput(id: 'obt', label: 'Marks Obtained', type: ToolInputType.number, defaultValue: '425', required: true),
      ToolInput(id: 'tot', label: 'Total Max Marks', type: ToolInputType.number, defaultValue: '500', required: true),
    ],
    run: (i) {
      final o = (i['obt'] as num).toDouble(), t = (i['tot'] as num).toDouble();
      if (t <= 0) return const ToolResult(error: 'Total marks must be > 0.');
      final pct = (o / t) * 100;
      final grade = pct >= 90 ? 'A+ (Outstanding)' : pct >= 80 ? 'A (Distinction)' : pct >= 70 ? 'B+ (First Class)' : pct >= 60 ? 'B' : pct >= 50 ? 'C' : pct >= 33 ? 'D (Pass)' : 'F (Needs Improvement)';
      return ToolResult(output: 'Percentage: ${pct.toStringAsFixed(2)}%\nGrade: $grade');
    },
  ),
  ToolDefinition(
    id: 'stu-attend', name: 'Attendance 75% Calculator', category: 'productivity',
    description: 'Find how many classes you can bunk or must attend to hit 75%.',
    inputs: const [
      ToolInput(id: 'att', label: 'Classes Attended', type: ToolInputType.number, defaultValue: '30', required: true),
      ToolInput(id: 'tot', label: 'Total Classes Held', type: ToolInputType.number, defaultValue: '40', required: true),
    ],
    run: (i) {
      final a = (i['att'] as num).toInt(), t = (i['tot'] as num).toInt();
      if (t <= 0) return const ToolResult(error: 'Total classes must be > 0.');
      final pct = (a / t) * 100;
      if (pct >= 75) {
        final bunk = ((a / 0.75) - t).floor();
        return ToolResult(output: 'Current Attendance: ${pct.toStringAsFixed(1)}% ✅\nYou can safely miss $bunk more class(es) and stay >= 75%.');
      } else {
        final need = ((0.75 * t - a) / 0.25).ceil();
        return ToolResult(output: 'Current Attendance: ${pct.toStringAsFixed(1)}% ⚠️\nYou must attend $need consecutive class(es) to reach 75%.');
      }
    },
  ),
  ToolDefinition(
    id: 'stu-pomodoro', name: 'Study Pomodoro & Break Planner', category: 'productivity',
    description: 'Plan study blocks (25m focus / 5m break) for your study session.',
    inputs: const [
      ToolInput(id: 'hrs', label: 'Total Study Hours', type: ToolInputType.number, defaultValue: '3', required: true),
    ],
    run: (i) {
      final mins = ((i['hrs'] as num).toDouble() * 60).round();
      final sessions = (mins / 30).floor();
      return ToolResult(output: 'Pomodoro Sessions (25m study + 5m break): $sessions\nPure Focus Time: ${sessions * 25} mins\nBreak Time: ${sessions * 5} mins');
    },
  ),
  ToolDefinition(
    id: 'stu-flashcard', name: 'Exam Revision Countdown Planner', category: 'productivity',
    description: 'Calculate chapters/pages per day needed before your exam date.',
    inputs: const [
      ToolInput(id: 'exam', label: 'Exam Date', type: ToolInputType.date, required: true),
      ToolInput(id: 'units', label: 'Total Chapters / Topics Left', type: ToolInputType.number, defaultValue: '14', required: true),
    ],
    run: (i) {
      final d = DateTime.parse(i['exam'] as String), now = DateTime.now();
      final days = math.max(1, d.difference(DateTime(now.year, now.month, now.day)).inDays);
      final u = (i['units'] as num).toDouble();
      return ToolResult(output: 'Days Left: $days\nDaily Target: ${(u / days).toStringAsFixed(2)} chapters/day');
    },
  ),
  // ---- DAILY & FINANCE ESSENTIALS ----
  ToolDefinition(
    id: 'fin-split', name: 'Bill & Tip Splitter', category: 'finance',
    description: 'Split restaurant/trip bills evenly with optional tip %.',
    inputs: const [
      ToolInput(id: 'bill', label: 'Bill Amount', type: ToolInputType.number, defaultValue: '1200', required: true),
      ToolInput(id: 'tip', label: 'Tip / Service (%)', type: ToolInputType.number, defaultValue: '10'),
      ToolInput(id: 'ppl', label: 'Number of People', type: ToolInputType.number, defaultValue: '4', required: true),
    ],
    run: (i) {
      final b = (i['bill'] as num).toDouble(), tip = (i['tip'] as num?)?.toDouble() ?? 0, ppl = math.max(1, (i['ppl'] as num).toInt());
      final tot = b * (1 + tip / 100);
      return ToolResult(output: 'Total with Tip: ${tot.toStringAsFixed(2)}\nPer Person ($ppl): ${(tot / ppl).toStringAsFixed(2)}');
    },
  ),
  ToolDefinition(
    id: 'fin-disc', name: 'Shopping Discount Calculator', category: 'finance',
    description: 'Find final price and savings after % discount.',
    inputs: const [
      ToolInput(id: 'price', label: 'Original Price', type: ToolInputType.number, defaultValue: '2499', required: true),
      ToolInput(id: 'pct', label: 'Discount (%)', type: ToolInputType.number, defaultValue: '25', required: true),
    ],
    run: (i) {
      final p = (i['price'] as num).toDouble(), d = (i['pct'] as num).toDouble();
      final save = p * d / 100;
      return ToolResult(output: 'Final Price: ${(p - save).toStringAsFixed(2)}\nYou Save: ${save.toStringAsFixed(2)}');
    },
  ),
  ToolDefinition(
    id: 'fin-fd', name: 'Fixed Deposit (FD) Maturity Calculator', category: 'finance',
    description: 'Calculate FD maturity amount with quarterly compounding.',
    inputs: const [
      ToolInput(id: 'p', label: 'Deposit Amount', type: ToolInputType.number, defaultValue: '100000', required: true),
      ToolInput(id: 'r', label: 'Interest Rate (% p.a.)', type: ToolInputType.number, defaultValue: '7.0', required: true),
      ToolInput(id: 'y', label: 'Years', type: ToolInputType.number, defaultValue: '5', required: true),
    ],
    run: (i) {
      final p = (i['p'] as num).toDouble(), r = (i['r'] as num).toDouble(), y = (i['y'] as num).toDouble();
      final mat = p * math.pow(1 + (r / 100) / 4, 4 * y);
      return ToolResult(output: 'Maturity Value: ${mat.toStringAsFixed(2)}\nInterest Earned: ${(mat - p).toStringAsFixed(2)}');
    },
  ),
  ToolDefinition(
    id: 'fin-fuel', name: 'Road Trip Fuel Cost Calculator', category: 'geography',
    description: 'Estimate fuel liters and trip cost from distance and mileage.',
    inputs: const [
      ToolInput(id: 'km', label: 'Trip Distance (km)', type: ToolInputType.number, defaultValue: '250', required: true),
      ToolInput(id: 'mil', label: 'Vehicle Mileage (km/L)', type: ToolInputType.number, defaultValue: '18', required: true),
      ToolInput(id: 'rate', label: 'Fuel Price / Liter', type: ToolInputType.number, defaultValue: '100', required: true),
    ],
    run: (i) {
      final l = (i['km'] as num).toDouble() / (i['mil'] as num).toDouble();
      return ToolResult(output: 'Fuel Required: ${l.toStringAsFixed(2)} Liters\nTotal Fuel Cost: ${(l * (i['rate'] as num).toDouble()).toStringAsFixed(2)}');
    },
  ),
  ToolDefinition(
    id: 'hlth-sleep', name: 'Sleep Cycle Wake-Time Calculator', category: 'health',
    description: 'Suggest optimal 90-minute sleep cycle wake-up times from bedtime.',
    inputs: const [
      ToolInput(id: 'bed', label: 'Bedtime (HH:MM, 24h)', defaultValue: '23:00', required: true),
    ],
    run: (i) {
      final parts = (i['bed'] as String).trim().split(':').map(int.tryParse).whereType<int>().toList();
      if (parts.length != 2) return const ToolResult(error: 'Use HH:MM format (e.g. 23:00).');
      final start = parts[0] * 60 + parts[1] + 15;
      final out = [4, 5, 6].map((c) {
        final t = (start + c * 90) % 1440;
        return '$c cycles (${(c * 1.5).toStringAsFixed(1)}h): ${(t ~/ 60).toString().padLeft(2, '0')}:${(t % 60).toString().padLeft(2, '0')}';
      }).join('\n');
      return ToolResult(output: 'Optimal Wake Times (+15m to fall asleep):\n$out');
    },
  ),
  ToolDefinition(
    id: 'hlth-pace', name: 'Running Pace & Speed Calculator', category: 'health',
    description: 'Calculate min/km pace and km/h speed from distance and time.',
    inputs: const [
      ToolInput(id: 'km', label: 'Distance (km)', type: ToolInputType.number, defaultValue: '5', required: true),
      ToolInput(id: 'mins', label: 'Time (minutes)', type: ToolInputType.number, defaultValue: '28', required: true),
    ],
    run: (i) {
      final km = (i['km'] as num).toDouble(), mins = (i['mins'] as num).toDouble();
      final pace = mins / km, pm = pace.floor(), ps = ((pace - pm) * 60).round();
      return ToolResult(output: 'Pace: $pm:${ps.toString().padLeft(2, '0')} min/km\nSpeed: ${(km / (mins / 60)).toStringAsFixed(2)} km/h');
    },
  ),
];
