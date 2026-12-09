import 'dart:convert';
import 'dart:math' as math;
import 'package:crypto/crypto.dart';
import '../models/tool_model.dart';

final List<ToolDefinition> cryptoDevNetTools = [
  for (final h in [
    ['md5', 'MD5 Hash Generator', (List<int> b) => md5.convert(b).toString()],
    ['sha1', 'SHA-1 Hash Generator', (List<int> b) => sha1.convert(b).toString()],
    ['sha256', 'SHA-256 Hash Generator', (List<int> b) => sha256.convert(b).toString()],
    ['sha384', 'SHA-384 Hash Generator', (List<int> b) => sha384.convert(b).toString()],
    ['sha512', 'SHA-512 Hash Generator', (List<int> b) => sha512.convert(b).toString()],
  ])
    ToolDefinition(
      id: 'cr-${h[0]}',
      name: h[1] as String,
      category: 'crypto',
      description: 'Compute cryptographic ${(h[0] as String).toUpperCase()} digest offline.',
      inputs: const [ToolInput(id: 't', label: 'Input Text', type: ToolInputType.multiline, required: true)],
      run: (i) => ToolResult(output: (h[2] as String Function(List<int>))(utf8.encode(i['t'] as String))),
    ),
  ToolDefinition(
    id: 'cr-hmac', name: 'HMAC-SHA256 Signer', category: 'crypto',
    description: 'Generate HMAC-SHA256 signature from secret key and message.',
    inputs: const [
      ToolInput(id: 'k', label: 'Secret Key', required: true),
      ToolInput(id: 'm', label: 'Message', type: ToolInputType.multiline, required: true),
    ],
    run: (i) {
      final hmac = Hmac(sha256, utf8.encode(i['k'] as String));
      return ToolResult(output: hmac.convert(utf8.encode(i['m'] as String)).toString());
    },
  ),
  ToolDefinition(
    id: 'cr-pw-gen', name: 'Cryptographic Password Generator', category: 'crypto',
    description: 'Generate strong random passwords using Random.secure().',
    inputs: const [
      ToolInput(id: 'len', label: 'Length', type: ToolInputType.number, defaultValue: '16', required: true),
      ToolInput(id: 'sym', label: 'Include Symbols', type: ToolInputType.toggle, defaultValue: 'true'),
    ],
    run: (i) {
      final len = ((i['len'] as num?)?.toInt() ?? 16).clamp(6, 128);
      final chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789${(i['sym'] == true) ? "!@#\$%^&*()-_=+" : ""}';
      final rng = math.Random.secure();
      return ToolResult(output: List.generate(len, (_) => chars[rng.nextInt(chars.length)]).join());
    },
  ),
  ToolDefinition(
    id: 'cr-luhn', name: 'Luhn Card / IMEI Validator', category: 'crypto',
    description: 'Verify credit card or IMEI checksum using Luhn mod-10.',
    inputs: const [ToolInput(id: 'n', label: 'Number', required: true)],
    run: (i) {
      final d = (i['n'] as String).replaceAll(RegExp(r'\D'), '');
      if (d.length < 2) return const ToolResult(error: 'Enter digits.');
      int sum = 0; bool alt = false;
      for (int k = d.length - 1; k >= 0; k--) {
        int v = int.parse(d[k]);
        if (alt) { v *= 2; if (v > 9) v -= 9; }
        sum += v; alt = !alt;
      }
      return ToolResult(output: sum % 10 == 0 ? '✅ VALID Luhn Checksum' : '❌ INVALID Luhn Checksum');
    },
  ),
  ToolDefinition(
    id: 'cr-caesar', name: 'Caesar Shift Cipher', category: 'crypto',
    description: 'Encrypt or decrypt text with a letter shift.',
    inputs: const [
      ToolInput(id: 't', label: 'Text', type: ToolInputType.multiline, required: true),
      ToolInput(id: 's', label: 'Shift (+/-)', type: ToolInputType.number, defaultValue: '3', required: true),
    ],
    run: (i) {
      final s = (((i['s'] as num).toInt() % 26) + 26) % 26;
      return ToolResult(output: (i['t'] as String).replaceAllMapped(RegExp(r'[a-zA-Z]'), (m) {
        final c = m.group(0)!.codeUnitAt(0), b = c <= 90 ? 65 : 97;
        return String.fromCharCode(((c - b + s) % 26) + b);
      }));
    },
  ),
  ToolDefinition(
    id: 'dev-json-fmt', name: 'JSON Formatter & Validator', category: 'web',
    description: 'Validate and pretty-print JSON.',
    inputs: const [ToolInput(id: 'j', label: 'JSON', type: ToolInputType.multiline, required: true)],
    run: (i) {
      final parsed = jsonDecode(i['j'] as String);
      return ToolResult(output: const JsonEncoder.withIndent('  ').convert(parsed));
    },
  ),
  ToolDefinition(
    id: 'dev-json-min', name: 'JSON Minifier', category: 'web',
    description: 'Remove all whitespace from JSON.',
    inputs: const [ToolInput(id: 'j', label: 'JSON', type: ToolInputType.multiline, required: true)],
    run: (i) => ToolResult(output: jsonEncode(jsonDecode(i['j'] as String))),
  ),
  ToolDefinition(
    id: 'dev-jwt', name: 'JWT Token Decoder', category: 'web',
    description: 'Decode JWT header and payload locally.',
    inputs: const [ToolInput(id: 'jwt', label: 'JWT Token', type: ToolInputType.multiline, required: true)],
    run: (i) {
      final parts = (i['jwt'] as String).trim().split('.');
      if (parts.length < 2) return const ToolResult(error: 'Invalid JWT.');
      String dec(String s) => const JsonEncoder.withIndent('  ').convert(jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(s)))));
      return ToolResult(output: 'HEADER:\n${dec(parts[0])}\n\nPAYLOAD:\n${dec(parts[1])}');
    },
  ),
  ToolDefinition(
    id: 'dev-uuid', name: 'UUID v4 Generator', category: 'web',
    description: 'Generate cryptographically random UUID v4 strings.',
    inputs: const [ToolInput(id: 'n', label: 'Count', type: ToolInputType.number, defaultValue: '5')],
    run: (i) {
      final rng = math.Random.secure();
      String one() {
        final b = List<int>.generate(16, (_) => rng.nextInt(256));
        b[6] = (b[6] & 0x0f) | 0x40;
        b[8] = (b[8] & 0x3f) | 0x80;
        final h = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
        return '${h.substring(0,8)}-${h.substring(8,12)}-${h.substring(12,16)}-${h.substring(16,20)}-${h.substring(20)}';
      }
      final cnt = ((i['n'] as num?)?.toInt() ?? 5).clamp(1, 50);
      return ToolResult(output: List.generate(cnt, (_) => one()).join('\n'));
    },
  ),
  ToolDefinition(
    id: 'dev-url-parse', name: 'URL Parser', category: 'web',
    description: 'Inspect scheme, host, port, path, and query parameters.',
    inputs: const [ToolInput(id: 'u', label: 'URL', hint: 'https://example.com/path?a=1', required: true)],
    run: (i) {
      final u = Uri.parse((i['u'] as String).trim());
      return ToolResult(output: 'Scheme: ${u.scheme}\nHost: ${u.host}\nPort: ${u.port}\nPath: ${u.path}\nQuery Params: ${u.queryParameters}');
    },
  ),
  ToolDefinition(
    id: 'net-cidr', name: 'IPv4 CIDR Subnet Calculator', category: 'network',
    description: 'Calculate network, broadcast, mask, and usable host range.',
    inputs: const [ToolInput(id: 'cidr', label: 'IPv4/CIDR', hint: '192.168.1.10/24', defaultValue: '192.168.1.10/24', required: true)],
    run: (i) {
      final parts = (i['cidr'] as String).trim().split('/');
      if (parts.length != 2) return const ToolResult(error: 'Use IP/Prefix format.');
      final octs = parts[0].split('.').map(int.tryParse).whereType<int>().toList();
      final pre = int.tryParse(parts[1]);
      if (octs.length != 4 || octs.any((o) => o < 0 || o > 255) || pre == null || pre < 0 || pre > 32) {
        return const ToolResult(error: 'Invalid CIDR.');
      }
      final ip = (octs[0] << 24) | (octs[1] << 16) | (octs[2] << 8) | octs[3];
      final mask = pre == 0 ? 0 : (0xFFFFFFFF << (32 - pre)) & 0xFFFFFFFF;
      final net = ip & mask, bcast = net | (~mask & 0xFFFFFFFF);
      String fmt(int n) => '${(n >> 24) & 255}.${(n >> 16) & 255}.${(n >> 8) & 255}.${n & 255}';
      final total = math.pow(2, 32 - pre).toInt();
      return ToolResult(output: 'Network: ${fmt(net)}\nBroadcast: ${fmt(bcast)}\nMask: ${fmt(mask)}\nUsable Hosts: ${pre >= 31 ? total : math.max(0, total - 2)}');
    },
  ),
];
