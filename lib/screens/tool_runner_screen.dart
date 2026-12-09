import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/tool_model.dart';

class ToolRunnerScreen extends StatefulWidget {
  final ToolDefinition tool;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  const ToolRunnerScreen({
    super.key,
    required this.tool,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  State<ToolRunnerScreen> createState() => _ToolRunnerScreenState();
}

class _ToolRunnerScreenState extends State<ToolRunnerScreen> {
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, String> _dropdowns = {};
  final Map<String, bool> _toggles = {};
  ToolResult? _result;
  late bool _fav;

  @override
  void initState() {
    super.initState();
    _fav = widget.isFavorite;
    for (final inp in widget.tool.inputs) {
      if (inp.type == ToolInputType.dropdown) {
        _dropdowns[inp.id] = inp.defaultValue ?? (inp.options?.first ?? '');
      } else if (inp.type == ToolInputType.toggle) {
        _toggles[inp.id] = inp.defaultValue == 'true';
      } else {
        _controllers[inp.id] = TextEditingController(text: inp.defaultValue ?? '');
      }
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _execute() {
    final values = <String, dynamic>{};
    for (final inp in widget.tool.inputs) {
      if (inp.type == ToolInputType.dropdown) {
        values[inp.id] = _dropdowns[inp.id] ?? '';
      } else if (inp.type == ToolInputType.toggle) {
        values[inp.id] = _toggles[inp.id] ?? false;
      } else if (inp.type == ToolInputType.number) {
        final raw = _controllers[inp.id]?.text.trim() ?? '';
        if (inp.required && raw.isEmpty) {
          setState(() => _result = ToolResult(error: 'Please enter "${inp.label}".'));
          return;
        }
        values[inp.id] = raw.isEmpty ? null : double.tryParse(raw);
        if (inp.required && values[inp.id] == null) {
          setState(() => _result = ToolResult(error: '"${inp.label}" must be a valid number.'));
          return;
        }
      } else {
        final raw = _controllers[inp.id]?.text ?? '';
        if (inp.required && raw.trim().isEmpty) {
          setState(() => _result = ToolResult(error: 'Please enter "${inp.label}".'));
          return;
        }
        values[inp.id] = raw;
      }
    }
    try {
      final res = widget.tool.run(values);
      setState(() => _result = res);
    } catch (e) {
      setState(() => _result = ToolResult(error: 'Error: $e'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.tool.name, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            icon: Icon(_fav ? Icons.bookmark : Icons.bookmark_outline, color: _fav ? cs.primary : null),
            onPressed: () {
              widget.onToggleFavorite();
              setState(() => _fav = !_fav);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(widget.tool.description, style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13.5)),
          const SizedBox(height: 16),
          Card(
            elevation: 0,
            color: cs.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.5)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ...widget.tool.inputs.map(_buildInput),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    onPressed: _execute,
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Run Tool', style: TextStyle(fontWeight: FontWeight.w700)),
                    style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                  ),
                ],
              ),
            ),
          ),
          if (_result != null) ...[
            const SizedBox(height: 16),
            Card(
              elevation: 0,
              color: _result!.error != null ? cs.errorContainer : cs.surfaceContainerHigh,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _result!.error != null ? 'Error' : 'Output',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: _result!.error != null ? cs.onErrorContainer : cs.primary,
                          ),
                        ),
                        if (_result!.error == null)
                          TextButton.icon(
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: _result!.output));
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Copied to clipboard!'), duration: Duration(seconds: 2)),
                              );
                            },
                            icon: const Icon(Icons.copy, size: 16),
                            label: const Text('Copy'),
                          ),
                      ],
                    ),
                    const Divider(),
                    SelectableText(
                      _result!.error ?? _result!.output,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13.5,
                        color: _result!.error != null ? cs.onErrorContainer : cs.onSurface,
                      ),
                    ),
                    if (_result!.colors != null && _result!.colors!.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: _result!.colors!.map((c) => Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: c,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.white24),
                          ),
                        )).toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInput(ToolInput inp) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: switch (inp.type) {
        ToolInputType.dropdown => DropdownButtonFormField<String>(
            initialValue: _dropdowns[inp.id],
            decoration: InputDecoration(labelText: inp.label, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
            items: (inp.options ?? []).map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
            onChanged: (v) => setState(() => _dropdowns[inp.id] = v ?? ''),
          ),
        ToolInputType.toggle => SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(inp.label),
            value: _toggles[inp.id] ?? false,
            onChanged: (v) => setState(() => _toggles[inp.id] = v),
          ),
        ToolInputType.multiline => TextField(
            controller: _controllers[inp.id],
            maxLines: 4,
            decoration: InputDecoration(
              labelText: inp.label,
              hintText: inp.hint,
              alignLabelWithHint: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ToolInputType.number => TextField(
            controller: _controllers[inp.id],
            keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
            decoration: InputDecoration(
              labelText: inp.label,
              hintText: inp.hint,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ToolInputType.date => TextField(
            controller: _controllers[inp.id],
            readOnly: true,
            decoration: InputDecoration(
              labelText: inp.label,
              hintText: 'YYYY-MM-DD',
              suffixIcon: const Icon(Icons.calendar_today),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: DateTime.now(),
                firstDate: DateTime(1900),
                lastDate: DateTime(2100),
              );
              if (picked != null) {
                _controllers[inp.id]?.text = picked.toIso8601String().split('T').first;
              }
            },
          ),
        ToolInputType.text => TextField(
            controller: _controllers[inp.id],
            decoration: InputDecoration(
              labelText: inp.label,
              hintText: inp.hint,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
      },
    );
  }
}
