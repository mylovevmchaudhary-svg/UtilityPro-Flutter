import 'dart:convert';
import '../models/tool_model.dart';

ToolDefinition _tx(String id, String name, String desc, String Function(String s) fn) =>
    ToolDefinition(
      id: id,
      name: name,
      category: 'text',
      description: desc,
      inputs: const [ToolInput(id: 't', label: 'Input Text', type: ToolInputType.multiline, required: true)],
      run: (i) => ToolResult(output: fn((i['t'] ?? '') as String)),
    );

final List<ToolDefinition> textTools = [
  _tx('tx-word-cnt', 'Word & Character Counter', 'Count words, characters, sentences, and lines.', (s) {
    final words = s.trim().isEmpty ? 0 : s.trim().split(RegExp(r'\s+')).length;
    final charsNoSpace = s.replaceAll(RegExp(r'\s'), '').length;
    final lines = s.isEmpty ? 0 : s.split('\n').length;
    final sents = RegExp(r'[.!?]+').allMatches(s).length;
    return 'Words: $words\nCharacters: ${s.length}\nChars (no spaces): $charsNoSpace\nLines: $lines\nSentences: $sents';
  }),
  _tx('tx-upper', 'UPPERCASE Converter', 'Convert all text to uppercase.', (s) => s.toUpperCase()),
  _tx('tx-lower', 'lowercase Converter', 'Convert all text to lowercase.', (s) => s.toLowerCase()),
  _tx('tx-title', 'Title Case Converter', 'Capitalize the first letter of every word.', (s) =>
      s.toLowerCase().split(RegExp(r'(\s+)')).map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1)).join('')),
  _tx('tx-sentence', 'Sentence Case Converter', 'Capitalize the first letter of each sentence.', (s) =>
      s.toLowerCase().replaceAllMapped(RegExp(r'(^\s*[a-z]|[.!?]\s+[a-z])'), (m) => m.group(0)!.toUpperCase())),
  _tx('tx-camel', 'camelCase Converter', 'Convert phrase to camelCase.', (s) {
    final w = s.trim().split(RegExp(r'[\s_\-]+')).where((x) => x.isNotEmpty).toList();
    if (w.isEmpty) return '';
    return w.first.toLowerCase() + w.skip(1).map((x) => x[0].toUpperCase() + x.substring(1).toLowerCase()).join();
  }),
  _tx('tx-pascal', 'PascalCase Converter', 'Convert phrase to PascalCase.', (s) =>
      s.trim().split(RegExp(r'[\s_\-]+')).where((x) => x.isNotEmpty).map((x) => x[0].toUpperCase() + x.substring(1).toLowerCase()).join()),
  _tx('tx-snake', 'snake_case Converter', 'Convert phrase to snake_case.', (s) =>
      s.trim().replaceAll(RegExp(r'[^a-zA-Z0-9]+'), '_').replaceAll(RegExp(r'^_+|_+$'), '').toLowerCase()),
  _tx('tx-kebab', 'kebab-case Converter', 'Convert phrase to kebab-case.', (s) =>
      s.trim().replaceAll(RegExp(r'[^a-zA-Z0-9]+'), '-').replaceAll(RegExp(r'^-+|-+$'), '').toLowerCase()),
  _tx('tx-const', 'CONSTANT_CASE Converter', 'Convert phrase to SCREAMING_SNAKE_CASE.', (s) =>
      s.trim().replaceAll(RegExp(r'[^a-zA-Z0-9]+'), '_').replaceAll(RegExp(r'^_+|_+$'), '').toUpperCase()),
  _tx('tx-rev', 'Reverse Text', 'Reverse all characters in text.', (s) => s.split('').reversed.join()),
  _tx('tx-rev-words', 'Reverse Word Order', 'Reverse the order of words.', (s) => s.trim().split(RegExp(r'\s+')).reversed.join(' ')),
  _tx('tx-rev-lines', 'Reverse Lines Order', 'Reverse line order from bottom to top.', (s) => s.split('\n').reversed.join('\n')),
  _tx('tx-sort-az', 'Sort Lines (A → Z)', 'Sort lines alphabetically ascending.', (s) => (s.split('\n')..sort()).join('\n')),
  _tx('tx-sort-za', 'Sort Lines (Z → A)', 'Sort lines alphabetically descending.', (s) => (s.split('\n')..sort((a, b) => b.compareTo(a))).join('\n')),
  _tx('tx-sort-len', 'Sort Lines by Length', 'Sort lines from shortest to longest.', (s) => (s.split('\n')..sort((a, b) => a.length.compareTo(b.length))).join('\n')),
  _tx('tx-dedup-lines', 'Remove Duplicate Lines', 'Keep only unique lines.', (s) => s.split('\n').toSet().join('\n')),
  _tx('tx-rm-empty', 'Remove Empty Lines', 'Strip blank lines from text.', (s) => s.split('\n').where((l) => l.trim().isNotEmpty).join('\n')),
  _tx('tx-trim-lines', 'Trim Line Whitespace', 'Trim leading/trailing spaces on every line.', (s) => s.split('\n').map((l) => l.trim()).join('\n')),
  _tx('tx-collapse-sp', 'Collapse Extra Spaces', 'Replace multiple spaces with a single space.', (s) => s.replaceAll(RegExp(r' {2,}'), ' ').trim()),
  _tx('tx-add-nums', 'Add Line Numbers', 'Prefix each line with 1., 2., 3....', (s) {
    final l = s.split('\n');
    return List.generate(l.length, (i) => '${i + 1}. ${l[i]}').join('\n');
  }),
  _tx('tx-rm-nums', 'Remove Line Numbers', 'Strip leading numbers from lines.', (s) =>
      s.split('\n').map((l) => l.replaceFirst(RegExp(r'^\s*\d+[\.\):\-]\s*'), '')).join('\n')),
  _tx('tx-slug', 'URL Slug Generator', 'Convert title into SEO-friendly URL slug.', (s) =>
      s.toLowerCase().trim().replaceAll(RegExp(r'[^a-z0-9\s-]'), '').replaceAll(RegExp(r'\s+'), '-')),
  _tx('tx-unslug', 'Slug to Readable Text', 'Convert kebab/snake slug back to Title Case.', (s) =>
      s.replaceAll(RegExp(r'[-_]+'), ' ').split(' ').map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1)).join(' ')),
  _tx('tx-extract-email', 'Extract Email Addresses', 'Find all email addresses in text.', (s) =>
      RegExp(r'[\w.+-]+@[\w-]+\.[\w.-]+').allMatches(s).map((m) => m.group(0)!).toSet().join('\n')),
  _tx('tx-extract-url', 'Extract URLs', 'Find all http/https URLs in text.', (s) =>
      RegExp(r'https?://[^\s<>"]+').allMatches(s).map((m) => m.group(0)!).toSet().join('\n')),
  _tx('tx-extract-num', 'Extract All Numbers', 'Extract all numeric values from text.', (s) =>
      RegExp(r'-?\d+(?:\.\d+)?').allMatches(s).map((m) => m.group(0)!).join('\n')),
  _tx('tx-strip-html', 'Strip HTML Tags', 'Remove all HTML tags from markup.', (s) => s.replaceAll(RegExp(r'<[^>]*>'), '')),
  _tx('tx-html-enc', 'HTML Entity Encode', 'Escape &, <, >, ", \' into HTML entities.', (s) =>
      s.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;').replaceAll("'", '&#39;')),
  _tx('tx-html-dec', 'HTML Entity Decode', 'Decode common HTML entities back to text.', (s) =>
      s.replaceAll('&amp;', '&').replaceAll('&lt;', '<').replaceAll('&gt;', '>').replaceAll('&quot;', '"').replaceAll('&#39;', "'")),
  _tx('tx-url-enc', 'URL Encode', 'Percent-encode text for URLs.', (s) => Uri.encodeComponent(s)),
  _tx('tx-url-dec', 'URL Decode', 'Decode percent-encoded URL text.', (s) => Uri.decodeComponent(s)),
  _tx('tx-b64-enc', 'Base64 Encode Text', 'Encode UTF-8 text to Base64.', (s) => base64Encode(utf8.encode(s))),
  _tx('tx-b64-dec', 'Base64 Decode Text', 'Decode Base64 to UTF-8 text.', (s) => utf8.decode(base64Decode(s.trim()))),
  _tx('tx-rot13', 'ROT13 Cipher', 'Apply ROT13 letter substitution.', (s) => s.replaceAllMapped(RegExp(r'[a-zA-Z]'), (m) {
    final c = m.group(0)!.codeUnitAt(0);
    final b = c <= 90 ? 65 : 97;
    return String.fromCharCode(((c - b + 13) % 26) + b);
  })),
  _tx('tx-pal-chk', 'Palindrome Checker', 'Check if text reads the same forwards & backwards.', (s) {
    final c = s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
    return c == c.split('').reversed.join() ? '✅ YES — Palindrome!' : '❌ NO — Not a palindrome.';
  }),
  _tx('tx-bin-enc', 'Text to Binary (8-bit ASCII)', 'Convert text to binary representation.', (s) =>
      utf8.encode(s).map((b) => b.toRadixString(2).padStart(8, '0')).join(' ')),
  _tx('tx-bin-dec', 'Binary to Text', 'Decode 8-bit binary back to text.', (s) {
    final clean = s.replaceAll(RegExp(r'[^01]'), '');
    final bytes = <int>[];
    for (int i = 0; i + 8 <= clean.length; i += 8) {
      bytes.add(int.parse(clean.substring(i, i + 8), radix: 2));
    }
    return utf8.decode(bytes);
  }),
  _tx('tx-morse-enc', 'Morse Code Encoder', 'Convert alphanumeric text to Morse code.', (s) {
    const m = {'A':'.-','B':'-...','C':'-.-.','D':'-..','E':'.','F':'..-.','G':'--.','H':'....','I':'..','J':'.---','K':'-.-','L':'.-..','M':'--','N':'-.','O':'---','P':'.--.','Q':'--.-','R':'.-.','S':'...','T':'-','U':'..-','V':'...-','W':'.--','X':'-..-','Y':'-.--','Z':'--..','0':'-----','1':'.----','2':'..---','3':'...--','4':'....-','5':'.....','6':'-....','7':'--...','8':'---..','9':'----.'};
    return s.toUpperCase().split('').map((c) => c == ' ' ? '/' : (m[c] ?? '')).where((x) => x.isNotEmpty).join(' ');
  }),
  _tx('tx-dedup-words', 'Remove Duplicate Words', 'Keep first occurrence of each word.', (s) =>
      s.trim().split(RegExp(r'\s+')).toSet().join(' ')),
  ToolDefinition(
    id: 'tx-find-rep',
    name: 'Find & Replace Text',
    category: 'text',
    description: 'Replace all occurrences of a word or phrase.',
    inputs: const [
      ToolInput(id: 't', label: 'Text', type: ToolInputType.multiline, required: true),
      ToolInput(id: 'f', label: 'Find', required: true),
      ToolInput(id: 'r', label: 'Replace With'),
    ],
    run: (i) => ToolResult(output: (i['t'] as String).replaceAll(i['f'] as String, (i['r'] ?? '') as String)),
  ),
  ToolDefinition(
    id: 'tx-repeat',
    name: 'Text Repeater',
    category: 'text',
    description: 'Repeat text N times.',
    inputs: const [
      ToolInput(id: 't', label: 'Text', required: true),
      ToolInput(id: 'n', label: 'Repeat Count', type: ToolInputType.number, defaultValue: '5', required: true),
    ],
    run: (i) {
      final n = ((i['n'] as num?)?.toInt() ?? 1).clamp(1, 500);
      return ToolResult(output: List.filled(n, i['t'] as String).join('\n'));
    },
  ),
  ToolDefinition(
    id: 'tx-prefix',
    name: 'Add Prefix to Lines',
    category: 'text',
    description: 'Prepend a string to every line.',
    inputs: const [
      ToolInput(id: 't', label: 'Lines', type: ToolInputType.multiline, required: true),
      ToolInput(id: 'p', label: 'Prefix', defaultValue: '- '),
    ],
    run: (i) => ToolResult(output: (i['t'] as String).split('\n').map((l) => '${i['p'] ?? ''}$l').join('\n')),
  ),
  ToolDefinition(
    id: 'tx-suffix',
    name: 'Add Suffix to Lines',
    category: 'text',
    description: 'Append a string to every line.',
    inputs: const [
      ToolInput(id: 't', label: 'Lines', type: ToolInputType.multiline, required: true),
      ToolInput(id: 's', label: 'Suffix', defaultValue: ';'),
    ],
    run: (i) => ToolResult(output: (i['t'] as String).split('\n').map((l) => '$l${i['s'] ?? ''}').join('\n')),
  ),
  ToolDefinition(
    id: 'tx-anagram',
    name: 'Anagram Checker',
    category: 'text',
    description: 'Check if two words/phrases are anagrams.',
    inputs: const [
      ToolInput(id: 'a', label: 'Word 1', required: true),
      ToolInput(id: 'b', label: 'Word 2', required: true),
    ],
    run: (i) {
      String norm(String s) => (s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '').split('')..sort()).join();
      final ok = norm(i['a'] as String) == norm(i['b'] as String);
      return ToolResult(output: ok ? '✅ YES — They are anagrams!' : '❌ NO — Not anagrams.');
    },
  ),
  ToolDefinition(
    id: 'tx-diff',
    name: 'Line-by-Line Text Diff',
    category: 'text',
    description: 'Compare two texts and highlight differing lines.',
    inputs: const [
      ToolInput(id: 'a', label: 'Text A', type: ToolInputType.multiline, required: true),
      ToolInput(id: 'b', label: 'Text B', type: ToolInputType.multiline, required: true),
    ],
    run: (i) {
      final la = (i['a'] as String).split('\n'), lb = (i['b'] as String).split('\n');
      final maxL = la.length > lb.length ? la.length : lb.length;
      final out = <String>[];
      for (int k = 0; k < maxL; k++) {
        final sa = k < la.length ? la[k] : '<EOF>';
        final sb = k < lb.length ? lb[k] : '<EOF>';
        out.add(sa == sb ? '  L${k + 1}: $sa' : '- L${k + 1}: $sa\n+ L${k + 1}: $sb');
      }
      return ToolResult(output: out.join('\n'));
    },
  ),
  _tx('tx-shuffle-lines', 'Shuffle Lines Randomly', 'Randomly reorder all lines.', (s) => (s.split('\n')..shuffle()).join('\n')),
  _tx('tx-first-char', 'Extract First Letter of Each Word', 'Create acronym/initials from text.', (s) =>
      s.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).map((w) => w[0].toUpperCase()).join()),
  _tx('tx-wrap-quotes', 'Wrap Lines in Double Quotes', 'Wrap each line in "..." for JSON/CSV.', (s) =>
      s.split('\n').map((l) => '"${l.trim()}"').join('\n')),
  _tx('tx-join-comma', 'Join Lines with Comma', 'Convert multi-line list into comma-separated string.', (s) =>
      s.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).join(', ')),
];
