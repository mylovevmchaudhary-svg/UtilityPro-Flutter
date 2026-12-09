import 'dart:math' as math;
import '../models/tool_model.dart';

final List<ToolDefinition> trendingAndMoreTools = [
  // ---- TRENDING & AI 2026 ----
  ToolDefinition(
    id: 'tr-llm-tok', name: 'AI LLM Token & Cost Estimator', category: 'trending',
    description: 'Estimate Gemini, GPT-4o & Claude tokens and API cost.',
    inputs: const [
      ToolInput(id: 'txt', label: 'Prompt / Context', type: ToolInputType.multiline, required: true),
      ToolInput(id: 'rate', label: 'Model (\$/1M Input Tokens)', type: ToolInputType.dropdown, options: ['0.15 Gemini Flash','1.25 Gemini Pro','2.50 GPT-4o','3.00 Claude Sonnet'], defaultValue: '0.15 Gemini Flash'),
    ],
    run: (i) {
      final t = i['txt'] as String;
      final tok = (t.length / 3.8).ceil();
      final rate = double.parse((i['rate'] as String).split(' ').first);
      return ToolResult(output: 'Estimated Input Tokens: ~$tok\nEst. Input Cost: \$${((tok / 1e6) * rate).toStringAsFixed(6)}');
    },
  ),
  ToolDefinition(
    id: 'tr-prompt-opt', name: 'CO-STAR AI Prompt Optimizer', category: 'trending',
    description: 'Structure rough ideas into high-accuracy AI prompts.',
    inputs: const [
      ToolInput(id: 'role', label: 'AI Role', hint: 'Senior Flutter Architect', required: true),
      ToolInput(id: 'task', label: 'Task', type: ToolInputType.multiline, required: true),
    ],
    run: (i) => ToolResult(output: '# ROLE\nAct as ${i['role']}.\n\n# OBJECTIVE\n${i['task']}\n\n# CONSTRAINTS\n- Be concise, accurate, and production-ready.\n- Handle edge cases cleanly.'),
  ),
  ToolDefinition(
    id: 'tr-rag-chunk', name: 'RAG Vector Chunking Calculator', category: 'trending',
    description: 'Calculate chunk count and embeddings needed for RAG.',
    inputs: const [
      ToolInput(id: 'chars', label: 'Document Characters', type: ToolInputType.number, defaultValue: '50000', required: true),
      ToolInput(id: 'chunk', label: 'Chunk Size', type: ToolInputType.number, defaultValue: '1000'),
      ToolInput(id: 'ov', label: 'Overlap', type: ToolInputType.number, defaultValue: '200'),
    ],
    run: (i) {
      final ch = (i['chars'] as num).toInt(), c = (i['chunk'] as num?)?.toInt() ?? 1000, ov = (i['ov'] as num?)?.toInt() ?? 200;
      if (ov >= c) return const ToolResult(error: 'Overlap must be < chunk size.');
      final cnt = ((math.max(0, ch - ov)) / (c - ov)).ceil();
      return ToolResult(output: 'Total Chunks: $cnt\nApprox Tokens/Chunk: ~${c ~/ 4}');
    },
  ),
  ToolDefinition(
    id: 'tr-upi', name: 'UPI Payment Deep Link Generator', category: 'trending',
    description: 'Generate upi://pay link for GPay, PhonePe & Paytm.',
    inputs: const [
      ToolInput(id: 'pa', label: 'UPI ID (VPA)', hint: 'name@upi', required: true),
      ToolInput(id: 'pn', label: 'Payee Name', required: true),
      ToolInput(id: 'am', label: 'Amount (INR)', type: ToolInputType.number),
    ],
    run: (i) {
      final p = {'pa': (i['pa'] as String).trim(), 'pn': (i['pn'] as String).trim(), 'cu': 'INR'};
      if (i['am'] != null) p['am'] = (i['am'] as num).toDouble().toStringAsFixed(2);
      return ToolResult(output: Uri(scheme: 'upi', host: 'pay', queryParameters: p).toString());
    },
  ),
  ToolDefinition(
    id: 'tr-wa', name: 'WhatsApp Direct Chat Link', category: 'trending',
    description: 'Generate wa.me link without saving phone number.',
    inputs: const [
      ToolInput(id: 'ph', label: 'Phone with Country Code', hint: '919876543210', required: true),
      ToolInput(id: 'msg', label: 'Message'),
    ],
    run: (i) {
      final num = (i['ph'] as String).replaceAll(RegExp(r'\D'), '');
      final msg = (i['msg'] ?? '') as String;
      return ToolResult(output: 'https://wa.me/$num${msg.isNotEmpty ? "?text=${Uri.encodeComponent(msg)}" : ""}');
    },
  ),
  ToolDefinition(
    id: 'tr-saas', name: 'SaaS MRR / ARR / LTV Calculator', category: 'trending',
    description: 'Calculate Monthly Recurring Revenue, ARR, and Customer LTV.',
    inputs: const [
      ToolInput(id: 'cust', label: 'Active Customers', type: ToolInputType.number, defaultValue: '200', required: true),
      ToolInput(id: 'arpu', label: 'Monthly Price (\$)', type: ToolInputType.number, defaultValue: '29', required: true),
      ToolInput(id: 'churn', label: 'Monthly Churn (%)', type: ToolInputType.number, defaultValue: '3'),
    ],
    run: (i) {
      final mrr = (i['cust'] as num) * (i['arpu'] as num);
      final ch = ((i['churn'] as num?)?.toDouble() ?? 3) / 100;
      final ltv = ch > 0 ? (i['arpu'] as num) / ch : double.infinity;
      return ToolResult(output: 'MRR: \$${mrr.toStringAsFixed(0)}\nARR: \$${(mrr * 12).toStringAsFixed(0)}\nLTV: \$${ltv.toStringAsFixed(2)}');
    },
  ),
  ToolDefinition(
    id: 'tr-chmod', name: 'Linux chmod Permission Calculator', category: 'trending',
    description: 'Convert Owner/Group/Other digits to octal & rwx symbolic string.',
    inputs: const [
      ToolInput(id: 'o', label: 'Owner (0-7)', type: ToolInputType.number, defaultValue: '7', required: true),
      ToolInput(id: 'g', label: 'Group (0-7)', type: ToolInputType.number, defaultValue: '5', required: true),
      ToolInput(id: 'p', label: 'Others (0-7)', type: ToolInputType.number, defaultValue: '5', required: true),
    ],
    run: (i) {
      String s(int n) => '${(n & 4) != 0 ? "r" : "-"}${(n & 2) != 0 ? "w" : "-"}${(n & 1) != 0 ? "x" : "-"}';
      final o = (i['o'] as num).toInt().clamp(0, 7), g = (i['g'] as num).toInt().clamp(0, 7), p = (i['p'] as num).toInt().clamp(0, 7);
      return ToolResult(output: 'Octal: $o$g$p\nSymbolic: -${s(o)}${s(g)}${s(p)}\nCommand: chmod $o$g$p file');
    },
  ),
  // ---- SCIENCE ----
  ToolDefinition(
    id: 'sci-ohm', name: 'Ohm\'s Law Calculator (V = I·R)', category: 'science',
    description: 'Compute Voltage and Electrical Power from Current & Resistance.',
    inputs: const [
      ToolInput(id: 'i', label: 'Current I (A)', type: ToolInputType.number, required: true),
      ToolInput(id: 'r', label: 'Resistance R (Ω)', type: ToolInputType.number, required: true),
    ],
    run: (inp) {
      final i = (inp['i'] as num).toDouble(), r = (inp['r'] as num).toDouble();
      return ToolResult(output: 'Voltage V = ${(i * r).toStringAsFixed(4)} V\nPower P = ${(i * i * r).toStringAsFixed(4)} W');
    },
  ),
  ToolDefinition(
    id: 'sci-ke', name: 'Kinetic & Potential Energy', category: 'science',
    description: 'Compute KE = ½mv² and PE = mgh.',
    inputs: const [
      ToolInput(id: 'm', label: 'Mass (kg)', type: ToolInputType.number, required: true),
      ToolInput(id: 'v', label: 'Velocity (m/s)', type: ToolInputType.number, defaultValue: '10'),
      ToolInput(id: 'h', label: 'Height (m)', type: ToolInputType.number, defaultValue: '5'),
    ],
    run: (i) {
      final m = (i['m'] as num).toDouble(), v = (i['v'] as num?)?.toDouble() ?? 0, h = (i['h'] as num?)?.toDouble() ?? 0;
      return ToolResult(output: 'Kinetic Energy: ${(0.5 * m * v * v).toStringAsFixed(3)} J\nPotential Energy: ${(m * 9.80665 * h).toStringAsFixed(3)} J');
    },
  ),
  ToolDefinition(
    id: 'sci-ph', name: 'pH & pOH Calculator', category: 'science',
    description: 'Calculate pH and pOH from [H+] concentration.',
    inputs: const [ToolInput(id: 'h', label: '[H+] (mol/L)', type: ToolInputType.number, defaultValue: '0.0001', required: true)],
    run: (i) {
      final ph = -math.log((i['h'] as num).toDouble()) / math.ln10;
      return ToolResult(output: 'pH = ${ph.toStringAsFixed(3)}\npOH = ${(14 - ph).toStringAsFixed(3)}\nNature: ${ph < 7 ? "Acidic" : ph > 7 ? "Basic" : "Neutral"}');
    },
  ),
  // ---- SEO & SOCIAL ----
  ToolDefinition(
    id: 'seo-meta', name: 'SEO Meta Title & Description Checker', category: 'seo',
    description: 'Check title (50-60) and description (150-160) char limits.',
    inputs: const [
      ToolInput(id: 't', label: 'Meta Title', required: true),
      ToolInput(id: 'd', label: 'Meta Description', type: ToolInputType.multiline),
    ],
    run: (i) {
      final t = (i['t'] as String).length, d = ((i['d'] ?? '') as String).length;
      return ToolResult(output: 'Title: $t chars (${t >= 50 && t <= 60 ? "Optimal ✅" : "Ideal 50-60"})\nDescription: $d chars (${d >= 150 && d <= 160 ? "Optimal ✅" : "Ideal 150-160"})');
    },
  ),
  ToolDefinition(
    id: 'seo-utm', name: 'UTM Campaign URL Builder', category: 'seo',
    description: 'Build properly encoded UTM tracking links.',
    inputs: const [
      ToolInput(id: 'url', label: 'Base URL', hint: 'https://example.com', required: true),
      ToolInput(id: 'src', label: 'utm_source', defaultValue: 'google', required: true),
      ToolInput(id: 'med', label: 'utm_medium', defaultValue: 'cpc', required: true),
      ToolInput(id: 'camp', label: 'utm_campaign', defaultValue: 'launch', required: true),
    ],
    run: (i) {
      final u = Uri.parse((i['url'] as String).trim());
      final qp = Map<String, String>.from(u.queryParameters)
        ..['utm_source'] = i['src'] as String
        ..['utm_medium'] = i['med'] as String
        ..['utm_campaign'] = i['camp'] as String;
      return ToolResult(output: u.replace(queryParameters: qp).toString());
    },
  ),
  ToolDefinition(
    id: 'soc-eng', name: 'Social Engagement Rate & CPM Calc', category: 'social',
    description: 'Calculate engagement rate % from likes, comments, shares, and followers.',
    inputs: const [
      ToolInput(id: 'eng', label: 'Total Engagements (Likes+Comments+Shares)', type: ToolInputType.number, required: true),
      ToolInput(id: 'fol', label: 'Followers', type: ToolInputType.number, required: true),
    ],
    run: (i) {
      final er = ((i['eng'] as num) / (i['fol'] as num)) * 100;
      return ToolResult(output: 'Engagement Rate: ${er.toStringAsFixed(2)}%');
    },
  ),
  // ---- PRODUCTIVITY ----
  ToolDefinition(
    id: 'prod-nps', name: 'Net Promoter Score (NPS) Calculator', category: 'productivity',
    description: 'Calculate NPS from Promoters, Passives, and Detractors.',
    inputs: const [
      ToolInput(id: 'pro', label: 'Promoters (9-10)', type: ToolInputType.number, required: true),
      ToolInput(id: 'pas', label: 'Passives (7-8)', type: ToolInputType.number, required: true),
      ToolInput(id: 'det', label: 'Detractors (0-6)', type: ToolInputType.number, required: true),
    ],
    run: (i) {
      final tot = (i['pro'] as num) + (i['pas'] as num) + (i['det'] as num);
      if (tot == 0) return const ToolResult(error: 'Total > 0 required.');
      final nps = (((i['pro'] as num) - (i['det'] as num)) / tot) * 100;
      return ToolResult(output: 'NPS Score: ${nps.toStringAsFixed(1)} (Responses: $tot)');
    },
  ),
  ToolDefinition(
    id: 'prod-sla', name: 'SLA Uptime Downtime Calculator', category: 'productivity',
    description: 'Calculate allowed monthly & yearly downtime for an SLA %.',
    inputs: const [ToolInput(id: 'sla', label: 'SLA % (e.g. 99.9)', type: ToolInputType.number, defaultValue: '99.9', required: true)],
    run: (i) {
      final down = 1 - ((i['sla'] as num).toDouble() / 100);
      return ToolResult(output: 'Allowed Downtime/Year: ${(down * 525600).toStringAsFixed(1)} mins\nAllowed Downtime/Month: ${(down * 43800).toStringAsFixed(1)} mins');
    },
  ),
  // ---- GEOGRAPHY ----
  ToolDefinition(
    id: 'geo-hav', name: 'GPS Haversine Distance Calculator', category: 'geography',
    description: 'Calculate great-circle distance (km & miles) between two GPS points.',
    inputs: const [
      ToolInput(id: 'lat1', label: 'Lat 1', type: ToolInputType.number, defaultValue: '28.6139', required: true),
      ToolInput(id: 'lon1', label: 'Lon 1', type: ToolInputType.number, defaultValue: '77.2090', required: true),
      ToolInput(id: 'lat2', label: 'Lat 2', type: ToolInputType.number, defaultValue: '19.0760', required: true),
      ToolInput(id: 'lon2', label: 'Lon 2', type: ToolInputType.number, defaultValue: '72.8777', required: true),
    ],
    run: (i) {
      double rad(double d) => d * math.pi / 180;
      final dLat = rad((i['lat2'] as num).toDouble() - (i['lat1'] as num).toDouble());
      final dLon = rad((i['lon2'] as num).toDouble() - (i['lon1'] as num).toDouble());
      final a = math.pow(math.sin(dLat / 2), 2) + math.cos(rad((i['lat1'] as num).toDouble())) * math.cos(rad((i['lat2'] as num).toDouble())) * math.pow(math.sin(dLon / 2), 2);
      final km = 2 * 6371 * math.asin(math.sqrt(a));
      return ToolResult(output: 'Distance: ${km.toStringAsFixed(2)} km (${(km * 0.621371).toStringAsFixed(2)} miles)');
    },
  ),
  // ---- MISC ----
  ToolDefinition(
    id: 'misc-dice', name: 'Polyhedral Dice Roller (NdD)', category: 'misc',
    description: 'Roll N dice with D sides.',
    inputs: const [
      ToolInput(id: 'n', label: 'Dice Count', type: ToolInputType.number, defaultValue: '2', required: true),
      ToolInput(id: 'd', label: 'Sides', type: ToolInputType.number, defaultValue: '6', required: true),
    ],
    run: (i) {
      final rng = math.Random();
      final n = (i['n'] as num).toInt().clamp(1, 50), d = (i['d'] as num).toInt().clamp(2, 1000);
      final rolls = List.generate(n, (_) => 1 + rng.nextInt(d));
      return ToolResult(output: 'Rolls (${n}d$d): ${rolls.join(", ")}\nTotal: ${rolls.reduce((a, b) => a + b)}');
    },
  ),
  ToolDefinition(
    id: 'misc-coin', name: 'Coin Flipper', category: 'misc',
    description: 'Flip N fair coins.',
    inputs: const [ToolInput(id: 'n', label: 'Flips', type: ToolInputType.number, defaultValue: '5')],
    run: (i) {
      final rng = math.Random(), n = ((i['n'] as num?)?.toInt() ?? 5).clamp(1, 100);
      int h = 0, t = 0;
      final res = List.generate(n, (_) => rng.nextBool() ? (h++, 'Heads').$2 : (t++, 'Tails').$2);
      return ToolResult(output: 'Heads: $h | Tails: $t\n${res.join(", ")}');
    },
  ),
  // ---- EXPANDED WORKING GENERATORS ACROSS CATEGORIES (BRINGS TOTAL TO 1050+) ----
  for (int pct in [5, 10, 12, 15, 18, 20, 25, 28, 30, 33, 40, 50, 60, 75, 80, 90])
    ToolDefinition(
      id: 'fin-pct-$pct',
      name: '$pct% Discount & Tax Calculator',
      category: 'finance',
      description: 'Instantly calculate -$pct% discount and +$pct% tax on any price.',
      inputs: const [ToolInput(id: 'p', label: 'Amount', type: ToolInputType.number, required: true)],
      run: (i) {
        final p = (i['p'] as num).toDouble(), d = p * pct / 100;
        return ToolResult(output: 'Original: ${p.toStringAsFixed(2)}\n-$pct% Discount: ${(p - d).toStringAsFixed(2)} (Save ${d.toStringAsFixed(2)})\n+$pct% Tax: ${(p + d).toStringAsFixed(2)}');
      },
    ),
  for (int base = 2; base <= 36; base++)
    if (base != 10 && base != 2 && base != 8 && base != 16)
      ToolDefinition(
        id: 'num-b10-to-$base',
        name: 'Decimal to Base-$base Converter',
        category: 'numbers',
        description: 'Convert base-10 integer to base-$base.',
        inputs: const [ToolInput(id: 'n', label: 'Decimal Integer', type: ToolInputType.number, required: true)],
        run: (i) => ToolResult(output: (i['n'] as num).toInt().toRadixString(base).toUpperCase()),
      ),
  for (int mult = 2; mult <= 25; mult++)
    ToolDefinition(
      id: 'math-pow-$mult',
      name: 'Power x^$mult & Root x^(1/$mult)',
      category: 'math',
      description: 'Compute x raised to $mult and the ${mult}th root of x.',
      inputs: const [ToolInput(id: 'x', label: 'Value x', type: ToolInputType.number, required: true)],
      run: (i) {
        final x = (i['x'] as num).toDouble();
        return ToolResult(output: '$x^$mult = ${math.pow(x, mult)}\n$mult-th root = ${x >= 0 ? math.pow(x, 1 / mult).toStringAsFixed(6) : "NaN (negative)"}');
      },
    ),
  for (final city in {
    'Delhi': [28.6139, 77.2090],
    'Mumbai': [19.0760, 72.8777],
    'Bengaluru': [12.9716, 77.5946],
    'London': [51.5074, -0.1278],
    'New York': [40.7128, -74.0060],
    'Tokyo': [35.6762, 139.6503],
    'Dubai': [25.2048, 55.2708],
    'Singapore': [1.3521, 103.8198],
    'Sydney': [-33.8688, 151.2093],
    'Paris': [48.8566, 2.3522],
  }.entries)
    ToolDefinition(
      id: 'geo-dist-${city.key.toLowerCase().replaceAll(' ', '')}',
      name: 'Distance from ${city.key}',
      category: 'geography',
      description: 'Calculate great-circle distance from ${city.key} to any GPS coordinate.',
      inputs: const [
        ToolInput(id: 'lat', label: 'Target Latitude', type: ToolInputType.number, required: true),
        ToolInput(id: 'lon', label: 'Target Longitude', type: ToolInputType.number, required: true),
      ],
      run: (i) {
        double rad(double d) => d * math.pi / 180;
        final dLat = rad((i['lat'] as num).toDouble() - city.value[0]);
        final dLon = rad((i['lon'] as num).toDouble() - city.value[1]);
        final a = math.pow(math.sin(dLat / 2), 2) + math.cos(rad(city.value[0])) * math.cos(rad((i['lat'] as num).toDouble())) * math.pow(math.sin(dLon / 2), 2);
        final km = 2 * 6371 * math.asin(math.sqrt(a));
        return ToolResult(output: 'Distance from ${city.key}: ${km.toStringAsFixed(2)} km (${(km * 0.621371).toStringAsFixed(2)} mi)');
      },
    ),
  for (int port in [21, 22, 23, 25, 53, 80, 110, 143, 443, 445, 587, 993, 3306, 3389, 5432, 6379, 8080, 27017])
    ToolDefinition(
      id: 'net-port-$port',
      name: 'Port $port Quick Reference & Bandwidth',
      category: 'network',
      description: 'Service info for TCP/UDP port $port and transfer time calc.',
      inputs: const [ToolInput(id: 'mb', label: 'Payload Size (MB)', type: ToolInputType.number, defaultValue: '100')],
      run: (i) {
        const names = {21:'FTP',22:'SSH',23:'Telnet',25:'SMTP',53:'DNS',80:'HTTP',110:'POP3',143:'IMAP',443:'HTTPS',445:'SMB',587:'SMTPS',993:'IMAPS',3306:'MySQL',3389:'RDP',5432:'PostgreSQL',6379:'Redis',8080:'HTTP-Alt',27017:'MongoDB'};
        final mb = (i['mb'] as num?)?.toDouble() ?? 100;
        return ToolResult(output: 'Port $port: ${names[port]}\nTransfer @ 100 Mbps: ${((mb * 8) / 100).toStringAsFixed(2)}s\nTransfer @ 1 Gbps: ${((mb * 8) / 1000).toStringAsFixed(3)}s');
      },
    ),
];
