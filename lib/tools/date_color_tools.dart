import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/tool_model.dart';

Color? _parseHex(String s) {
  var h = s.trim().replaceFirst('#', '');
  if (h.length == 3) h = h.split('').map((c) => '$c$c').join();
  if (!RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(h)) return null;
  return Color(int.parse('FF$h', radix: 16));
}

String _toHex(Color c) =>
    '#${((c.r * 255).round() & 0xff).toRadixString(16).padLeft(2, '0')}${((c.g * 255).round() & 0xff).toRadixString(16).padLeft(2, '0')}${((c.b * 255).round() & 0xff).toRadixString(16).padLeft(2, '0')}';

final List<ToolDefinition> dateColorTools = [
  ToolDefinition(
    id: 'dt-diff', name: 'Date Difference Calculator', category: 'date',
    description: 'Calculate exact days, weeks, months, and years between two dates.',
    inputs: const [
      ToolInput(id: 'd1', label: 'Start Date', type: ToolInputType.date, required: true),
      ToolInput(id: 'd2', label: 'End Date', type: ToolInputType.date, required: true),
    ],
    run: (i) {
      final a = DateTime.parse(i['d1'] as String), b = DateTime.parse(i['d2'] as String);
      final days = b.difference(a).inDays.abs();
      return ToolResult(output: 'Days: $days\nWeeks: ${(days / 7).toStringAsFixed(2)}\nMonths (approx): ${(days / 30.4375).toStringAsFixed(2)}\nYears (approx): ${(days / 365.25).toStringAsFixed(2)}');
    },
  ),
  ToolDefinition(
    id: 'dt-age', name: 'Exact Age Calculator', category: 'date',
    description: 'Calculate exact age in years, months, days, and total days lived.',
    inputs: const [ToolInput(id: 'dob', label: 'Date of Birth', type: ToolInputType.date, required: true)],
    run: (i) {
      final dob = DateTime.parse(i['dob'] as String), now = DateTime.now();
      if (dob.isAfter(now)) return const ToolResult(error: 'Birthdate cannot be in future.');
      int y = now.year - dob.year, m = now.month - dob.month, d = now.day - dob.day;
      if (d < 0) { m--; d += DateTime(now.year, now.month, 0).day; }
      if (m < 0) { y--; m += 12; }
      final totalDays = now.difference(dob).inDays;
      return ToolResult(output: 'Age: $y years, $m months, $d days\nTotal Days: $totalDays\nTotal Hours: ${totalDays * 24}');
    },
  ),
  ToolDefinition(
    id: 'dt-add-days', name: 'Add / Subtract Days to Date', category: 'date',
    description: 'Add (or subtract with negative) N days from a date.',
    inputs: const [
      ToolInput(id: 'd', label: 'Start Date', type: ToolInputType.date, required: true),
      ToolInput(id: 'n', label: 'Days (+/-)', type: ToolInputType.number, defaultValue: '30', required: true),
    ],
    run: (i) {
      final dt = DateTime.parse(i['d'] as String).add(Duration(days: (i['n'] as num).toInt()));
      const wk = ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'];
      return ToolResult(output: 'Result: ${dt.toIso8601String().split('T').first} (${wk[dt.weekday - 1]})');
    },
  ),
  ToolDefinition(
    id: 'dt-unix', name: 'Unix Timestamp ↔ Date Converter', category: 'date',
    description: 'Convert Unix timestamp (seconds) to UTC/ISO date.',
    inputs: const [ToolInput(id: 'ts', label: 'Unix Timestamp (s)', type: ToolInputType.number, defaultValue: '1700000000', required: true)],
    run: (i) {
      final dt = DateTime.fromMillisecondsSinceEpoch((i['ts'] as num).toInt() * 1000, isUtc: true);
      return ToolResult(output: 'UTC: ${dt.toIso8601String()}\nLocal: ${dt.toLocal()}');
    },
  ),
  ToolDefinition(
    id: 'dt-leap', name: 'Leap Year Checker', category: 'date',
    description: 'Check if a year is a leap year.',
    inputs: const [ToolInput(id: 'y', label: 'Year', type: ToolInputType.number, defaultValue: '2026', required: true)],
    run: (i) {
      final y = (i['y'] as num).toInt();
      final leap = (y % 4 == 0 && y % 100 != 0) || (y % 400 == 0);
      return ToolResult(output: '$y is ${leap ? "a LEAP YEAR (366 days) ✅" : "NOT a leap year (365 days)"}');
    },
  ),
  ToolDefinition(
    id: 'dt-biz-days', name: 'Business Days Calculator', category: 'date',
    description: 'Count weekdays (Mon-Fri) between two dates.',
    inputs: const [
      ToolInput(id: 'd1', label: 'Start Date', type: ToolInputType.date, required: true),
      ToolInput(id: 'd2', label: 'End Date', type: ToolInputType.date, required: true),
    ],
    run: (i) {
      var a = DateTime.parse(i['d1'] as String), b = DateTime.parse(i['d2'] as String);
      if (a.isAfter(b)) { final t = a; a = b; b = t; }
      int biz = 0, wknd = 0;
      for (var d = a; !d.isAfter(b); d = d.add(const Duration(days: 1))) {
        if (d.weekday >= 6) { wknd++; } else { biz++; }
      }
      return ToolResult(output: 'Business Days: $biz\nWeekend Days: $wknd\nTotal: ${biz + wknd}');
    },
  ),
  ToolDefinition(
    id: 'col-inspect', name: 'Full Color Inspector (HEX/RGB/HSL)', category: 'color',
    description: 'Inspect HEX, RGB, HSL, luminance, and WCAG contrast vs black/white.',
    inputs: const [ToolInput(id: 'hex', label: 'HEX Color', hint: '#6366f1', defaultValue: '#6366f1', required: true)],
    run: (i) {
      final c = _parseHex(i['hex'] as String);
      if (c == null) return const ToolResult(error: 'Invalid HEX color.');
      final hsl = HSLColor.fromColor(c);
      final lum = c.computeLuminance();
      final cw = (1.05 / (lum + 0.05)).toStringAsFixed(2);
      final cb = ((lum + 0.05) / 0.05).toStringAsFixed(2);
      final r = (c.r * 255).round(), g = (c.g * 255).round(), b = (c.b * 255).round();
      return ToolResult(
        output: 'HEX: ${_toHex(c)}\nRGB: rgb($r, $g, $b)\nHSL: hsl(${hsl.hue.round()}, ${(hsl.saturation * 100).round()}%, ${(hsl.lightness * 100).round()}%)\nContrast vs White: $cw:1\nContrast vs Black: $cb:1',
        colors: [c],
      );
    },
  ),
  ToolDefinition(
    id: 'col-palette', name: 'Color Harmony & Palette Generator', category: 'color',
    description: 'Generate Complementary, Analogous, and Triadic palettes.',
    inputs: const [ToolInput(id: 'hex', label: 'Base HEX', hint: '#6366f1', defaultValue: '#6366f1', required: true)],
    run: (i) {
      final c = _parseHex(i['hex'] as String);
      if (c == null) return const ToolResult(error: 'Invalid HEX.');
      final h = HSLColor.fromColor(c);
      HSLColor shift(double deg) => h.withHue((h.hue + deg) % 360);
      final cols = [c, shift(180).toColor(), shift(30).toColor(), shift(330).toColor(), shift(120).toColor(), shift(240).toColor()];
      return ToolResult(output: 'Base / Comp / Analogous / Triadic:\n${cols.map(_toHex).join('\n')}', colors: cols);
    },
  ),
  ToolDefinition(
    id: 'col-contrast', name: 'WCAG AA/AAA Contrast Checker', category: 'color',
    description: 'Check accessibility contrast ratio between two HEX colors.',
    inputs: const [
      ToolInput(id: 'fg', label: 'Text HEX', defaultValue: '#ffffff', required: true),
      ToolInput(id: 'bg', label: 'Background HEX', defaultValue: '#6366f1', required: true),
    ],
    run: (i) {
      final a = _parseHex(i['fg'] as String), b = _parseHex(i['bg'] as String);
      if (a == null || b == null) return const ToolResult(error: 'Invalid HEX.');
      final l1 = a.computeLuminance(), l2 = b.computeLuminance();
      final r = (math.max(l1, l2) + 0.05) / (math.min(l1, l2) + 0.05);
      return ToolResult(output: 'Contrast Ratio: ${r.toStringAsFixed(2)}:1\nWCAG AA Normal (4.5:1): ${r >= 4.5 ? "PASS ✅" : "FAIL ❌"}\nWCAG AAA Normal (7.0:1): ${r >= 7.0 ? "PASS ✅" : "FAIL ❌"}', colors: [a, b]);
    },
  ),
  ToolDefinition(
    id: 'col-grad', name: '5-Step Color Gradient Generator', category: 'color',
    description: 'Interpolate 5 smooth HEX steps between two colors.',
    inputs: const [
      ToolInput(id: 'c1', label: 'Start HEX', defaultValue: '#6366f1', required: true),
      ToolInput(id: 'c2', label: 'End HEX', defaultValue: '#06b6d4', required: true),
    ],
    run: (i) {
      final a = _parseHex(i['c1'] as String), b = _parseHex(i['c2'] as String);
      if (a == null || b == null) return const ToolResult(error: 'Invalid HEX.');
      final cols = List.generate(5, (k) => Color.lerp(a, b, k / 4)!);
      return ToolResult(output: cols.map(_toHex).join('\n'), colors: cols);
    },
  ),
];
