import 'dart:math' as math;
import '../models/tool_model.dart';

int _gcd(int a, int b) => b == 0 ? a.abs() : _gcd(b, a % b);
bool _isPrime(int n) {
  if (n < 2) return false;
  for (int i = 2; i * i <= n; i++) {
    if (n % i == 0) return false;
  }
  return true;
}

final List<ToolDefinition> mathNumberTools = [
  ToolDefinition(
    id: 'num-base-conv', name: 'Any Base Converter (2-36)', category: 'numbers',
    description: 'Convert an integer between Binary, Octal, Decimal, Hex, or Base 36.',
    inputs: const [
      ToolInput(id: 'v', label: 'Value', hint: '255', required: true),
      ToolInput(id: 'from', label: 'From Base (2-36)', type: ToolInputType.number, defaultValue: '10', required: true),
      ToolInput(id: 'to', label: 'To Base (2-36)', type: ToolInputType.number, defaultValue: '16', required: true),
    ],
    run: (i) {
      final f = ((i['from'] as num?)?.toInt() ?? 10).clamp(2, 36);
      final t = ((i['to'] as num?)?.toInt() ?? 16).clamp(2, 36);
      final val = int.parse((i['v'] as String).trim(), radix: f);
      return ToolResult(output: val.toRadixString(t).toUpperCase());
    },
  ),
  for (final pair in [
    ['dec-bin', 'Decimal to Binary', 10, 2],
    ['bin-dec', 'Binary to Decimal', 2, 10],
    ['dec-hex', 'Decimal to Hexadecimal', 10, 16],
    ['hex-dec', 'Hexadecimal to Decimal', 16, 10],
    ['dec-oct', 'Decimal to Octal', 10, 8],
    ['oct-dec', 'Octal to Decimal', 8, 10],
    ['bin-hex', 'Binary to Hexadecimal', 2, 16],
    ['hex-bin', 'Hexadecimal to Binary', 16, 2],
  ])
    ToolDefinition(
      id: 'num-${pair[0]}',
      name: pair[1] as String,
      category: 'numbers',
      description: 'Convert integer from base ${pair[2]} to base ${pair[3]}.',
      inputs: const [ToolInput(id: 'v', label: 'Input Value', required: true)],
      run: (i) {
        final v = int.parse((i['v'] as String).trim(), radix: pair[2] as int);
        return ToolResult(output: v.toRadixString(pair[3] as int).toUpperCase());
      },
    ),
  ToolDefinition(
    id: 'num-prime', name: 'Prime Number & Factors Checker', category: 'numbers',
    description: 'Check primality and compute all prime factors.',
    inputs: const [ToolInput(id: 'n', label: 'Integer (>= 2)', type: ToolInputType.number, required: true)],
    run: (i) {
      int n = (i['n'] as num).toInt();
      if (n < 2) return const ToolResult(error: 'Enter integer >= 2.');
      final prime = _isPrime(n);
      final factors = <int>[];
      int tmp = n;
      for (int d = 2; d * d <= tmp; d++) {
        while (tmp % d == 0) { factors.add(d); tmp ~/= d; }
      }
      if (tmp > 1) factors.add(tmp);
      return ToolResult(output: '$n is ${prime ? "PRIME ✅" : "COMPOSITE"}\nPrime Factors: ${factors.join(" × ")}');
    },
  ),
  ToolDefinition(
    id: 'num-gcd-lcm', name: 'GCD & LCM Calculator', category: 'numbers',
    description: 'Calculate Greatest Common Divisor and Least Common Multiple.',
    inputs: const [
      ToolInput(id: 'a', label: 'Integer A', type: ToolInputType.number, required: true),
      ToolInput(id: 'b', label: 'Integer B', type: ToolInputType.number, required: true),
    ],
    run: (i) {
      final a = (i['a'] as num).toInt(), b = (i['b'] as num).toInt();
      final g = _gcd(a, b);
      final l = g == 0 ? 0 : (a * b).abs() ~/ g;
      return ToolResult(output: 'GCD: $g\nLCM: $l');
    },
  ),
  ToolDefinition(
    id: 'num-fact', name: 'Factorial Calculator (n!)', category: 'numbers',
    description: 'Compute exact BigInt factorial up to 500!.',
    inputs: const [ToolInput(id: 'n', label: 'n (0-500)', type: ToolInputType.number, required: true)],
    run: (i) {
      final n = (i['n'] as num).toInt().clamp(0, 500);
      BigInt res = BigInt.one;
      for (int k = 2; k <= n; k++) { res *= BigInt.from(k); }
      return ToolResult(output: '$n! = $res');
    },
  ),
  ToolDefinition(
    id: 'num-fib', name: 'Fibonacci Sequence Generator', category: 'numbers',
    description: 'Generate first N Fibonacci numbers.',
    inputs: const [ToolInput(id: 'n', label: 'Count (1-100)', type: ToolInputType.number, defaultValue: '15', required: true)],
    run: (i) {
      final n = (i['n'] as num).toInt().clamp(1, 100);
      final seq = <BigInt>[BigInt.zero, BigInt.one];
      while (seq.length < n) { seq.add(seq[seq.length - 1] + seq[seq.length - 2]); }
      return ToolResult(output: seq.take(n).join(', '));
    },
  ),
  ToolDefinition(
    id: 'num-pct', name: 'Percentage & Change Calculator', category: 'numbers',
    description: 'Calculate X% of Y and percentage change from A to B.',
    inputs: const [
      ToolInput(id: 'a', label: 'Value A / %', type: ToolInputType.number, required: true),
      ToolInput(id: 'b', label: 'Value B / Total', type: ToolInputType.number, required: true),
    ],
    run: (i) {
      final a = (i['a'] as num).toDouble(), b = (i['b'] as num).toDouble();
      final chg = a == 0 ? 0 : ((b - a) / a) * 100;
      return ToolResult(output: '$a% of $b = ${(a * b / 100).toStringAsFixed(4)}\nChange ($a → $b): ${chg >= 0 ? "+" : ""}${chg.toStringAsFixed(2)}%');
    },
  ),
  ToolDefinition(
    id: 'num-stats', name: 'List Statistics (Mean/Median/StdDev)', category: 'numbers',
    description: 'Compute sum, average, median, min, max, and std deviation.',
    inputs: const [ToolInput(id: 'list', label: 'Numbers (comma-separated)', hint: '10, 20, 30, 40', required: true)],
    run: (i) {
      final nums = (i['list'] as String).split(RegExp(r'[,\s]+')).map(double.tryParse).whereType<double>().toList()..sort();
      if (nums.isEmpty) return const ToolResult(error: 'Enter valid numbers.');
      final sum = nums.reduce((a, b) => a + b), mean = sum / nums.length;
      final med = nums.length.isOdd ? nums[nums.length ~/ 2] : (nums[nums.length ~/ 2 - 1] + nums[nums.length ~/ 2]) / 2;
      final varr = nums.map((x) => math.pow(x - mean, 2)).reduce((a, b) => a + b) / nums.length;
      return ToolResult(output: 'Count: ${nums.length}\nSum: $sum\nMean: ${mean.toStringAsFixed(4)}\nMedian: $med\nMin: ${nums.first} | Max: ${nums.last}\nStd Dev: ${math.sqrt(varr).toStringAsFixed(4)}');
    },
  ),
  ToolDefinition(
    id: 'num-roman', name: 'Integer to Roman Numerals', category: 'numbers',
    description: 'Convert 1-3999 to Roman numerals.',
    inputs: const [ToolInput(id: 'n', label: 'Integer (1-3999)', type: ToolInputType.number, required: true)],
    run: (i) {
      int n = (i['n'] as num).toInt();
      if (n < 1 || n > 3999) return const ToolResult(error: 'Range: 1 to 3999.');
      const vals = [1000,900,500,400,100,90,50,40,10,9,5,4,1];
      const syms = ['M','CM','D','CD','C','XC','L','XL','X','IX','V','IV','I'];
      final sb = StringBuffer();
      for (int k = 0; k < vals.length; k++) {
        while (n >= vals[k]) { sb.write(syms[k]); n -= vals[k]; }
      }
      return ToolResult(output: sb.toString());
    },
  ),
  ToolDefinition(
    id: 'math-quad', name: 'Quadratic Equation Solver', category: 'math',
    description: 'Solve ax² + bx + c = 0 (real and complex roots).',
    inputs: const [
      ToolInput(id: 'a', label: 'a', type: ToolInputType.number, defaultValue: '1', required: true),
      ToolInput(id: 'b', label: 'b', type: ToolInputType.number, defaultValue: '-5', required: true),
      ToolInput(id: 'c', label: 'c', type: ToolInputType.number, defaultValue: '6', required: true),
    ],
    run: (i) {
      final a = (i['a'] as num).toDouble(), b = (i['b'] as num).toDouble(), c = (i['c'] as num).toDouble();
      if (a == 0) return const ToolResult(error: 'a cannot be 0.');
      final d = b * b - 4 * a * c;
      if (d >= 0) {
        final x1 = (-b + math.sqrt(d)) / (2 * a), x2 = (-b - math.sqrt(d)) / (2 * a);
        return ToolResult(output: 'Discriminant: $d\nx1 = $x1\nx2 = $x2');
      }
      final re = -b / (2 * a), im = math.sqrt(-d) / (2 * a);
      return ToolResult(output: 'Discriminant: $d\nx1 = ${re.toStringAsFixed(4)} + ${im.toStringAsFixed(4)}i\nx2 = ${re.toStringAsFixed(4)} - ${im.toStringAsFixed(4)}i');
    },
  ),
  ToolDefinition(
    id: 'math-circle', name: 'Circle Area & Circumference', category: 'math',
    description: 'Compute area, circumference, and diameter from radius.',
    inputs: const [ToolInput(id: 'r', label: 'Radius', type: ToolInputType.number, required: true)],
    run: (i) {
      final r = (i['r'] as num).toDouble();
      return ToolResult(output: 'Diameter: ${2 * r}\nCircumference: ${(2 * math.pi * r).toStringAsFixed(4)}\nArea: ${(math.pi * r * r).toStringAsFixed(4)}');
    },
  ),
  ToolDefinition(
    id: 'math-tri-heron', name: 'Triangle Area (Heron\'s Formula)', category: 'math',
    description: 'Calculate triangle area from 3 side lengths.',
    inputs: const [
      ToolInput(id: 'a', label: 'Side A', type: ToolInputType.number, required: true),
      ToolInput(id: 'b', label: 'Side B', type: ToolInputType.number, required: true),
      ToolInput(id: 'c', label: 'Side C', type: ToolInputType.number, required: true),
    ],
    run: (i) {
      final a = (i['a'] as num).toDouble(), b = (i['b'] as num).toDouble(), c = (i['c'] as num).toDouble();
      if (a + b <= c || a + c <= b || b + c <= a) return const ToolResult(error: 'Invalid triangle sides.');
      final s = (a + b + c) / 2;
      return ToolResult(output: 'Area = ${math.sqrt(s * (s - a) * (s - b) * (s - c)).toStringAsFixed(4)}');
    },
  ),
  ToolDefinition(
    id: 'math-pyth', name: 'Pythagorean Theorem Solver', category: 'math',
    description: 'Calculate hypotenuse c = sqrt(a² + b²).',
    inputs: const [
      ToolInput(id: 'a', label: 'Side a', type: ToolInputType.number, required: true),
      ToolInput(id: 'b', label: 'Side b', type: ToolInputType.number, required: true),
    ],
    run: (i) {
      final a = (i['a'] as num).toDouble(), b = (i['b'] as num).toDouble();
      return ToolResult(output: 'Hypotenuse c = ${math.sqrt(a * a + b * b).toStringAsFixed(6)}');
    },
  ),
  ToolDefinition(
    id: 'math-trig', name: 'Trigonometry Calculator (sin/cos/tan)', category: 'math',
    description: 'Calculate sin, cos, tan from angle in degrees.',
    inputs: const [ToolInput(id: 'deg', label: 'Angle (Degrees)', type: ToolInputType.number, required: true)],
    run: (i) {
      final rad = (i['deg'] as num).toDouble() * math.pi / 180;
      return ToolResult(output: 'sin: ${math.sin(rad).toStringAsFixed(6)}\ncos: ${math.cos(rad).toStringAsFixed(6)}\ntan: ${math.tan(rad).toStringAsFixed(6)}');
    },
  ),
  ToolDefinition(
    id: 'math-sphere', name: 'Sphere Volume & Surface Area', category: 'math',
    description: 'Compute volume and surface area from radius.',
    inputs: const [ToolInput(id: 'r', label: 'Radius', type: ToolInputType.number, required: true)],
    run: (i) {
      final r = (i['r'] as num).toDouble();
      return ToolResult(output: 'Volume: ${((4 / 3) * math.pi * r * r * r).toStringAsFixed(4)}\nSurface Area: ${(4 * math.pi * r * r).toStringAsFixed(4)}');
    },
  ),
  ToolDefinition(
    id: 'math-cyl', name: 'Cylinder Volume & Surface Area', category: 'math',
    description: 'Compute volume and surface area of a cylinder.',
    inputs: const [
      ToolInput(id: 'r', label: 'Radius', type: ToolInputType.number, required: true),
      ToolInput(id: 'h', label: 'Height', type: ToolInputType.number, required: true),
    ],
    run: (i) {
      final r = (i['r'] as num).toDouble(), h = (i['h'] as num).toDouble();
      return ToolResult(output: 'Volume: ${(math.pi * r * r * h).toStringAsFixed(4)}\nSurface Area: ${(2 * math.pi * r * (r + h)).toStringAsFixed(4)}');
    },
  ),
  ToolDefinition(
    id: 'math-npr-ncr', name: 'Permutations (nPr) & Combinations (nCr)', category: 'math',
    description: 'Compute nPr and nCr.',
    inputs: const [
      ToolInput(id: 'n', label: 'n', type: ToolInputType.number, required: true),
      ToolInput(id: 'r', label: 'r', type: ToolInputType.number, required: true),
    ],
    run: (i) {
      final n = (i['n'] as num).toInt(), r = (i['r'] as num).toInt();
      if (r < 0 || r > n) return const ToolResult(error: 'Require 0 <= r <= n.');
      BigInt perm = BigInt.one, comb = BigInt.one;
      for (int k = 0; k < r; k++) { perm *= BigInt.from(n - k); }
      for (int k = 1; k <= r; k++) { comb = (comb * BigInt.from(n - k + 1)) ~/ BigInt.from(k); }
      return ToolResult(output: '${n}P$r = $perm\n${n}C$r = $comb');
    },
  ),
];
