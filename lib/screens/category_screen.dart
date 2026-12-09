import 'package:flutter/material.dart';
import '../models/tool_model.dart';
import '../tools/all_tools.dart';

class CategoryScreen extends StatefulWidget {
  final CategoryMeta category;
  final Set<String> favorites;
  final ValueChanged<ToolDefinition> onOpenTool;

  const CategoryScreen({
    super.key,
    required this.category,
    required this.favorites,
    required this.onOpenTool,
  });

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  String _filter = '';

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tools = allTools
        .where((t) => t.category == widget.category.id)
        .where((t) => _filter.isEmpty || t.name.toLowerCase().contains(_filter) || t.description.toLowerCase().contains(_filter))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.category.name} (${tools.length})'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _filter = v.trim().toLowerCase()),
              decoration: InputDecoration(
                hintText: 'Filter in ${widget.category.name}...',
                prefixIcon: const Icon(Icons.filter_list),
                isDense: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              itemCount: tools.length,
              itemBuilder: (_, idx) {
                final tool = tools[idx];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  elevation: 0,
                  color: cs.surfaceContainerLow,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.45)),
                  ),
                  child: ListTile(
                    title: Text(tool.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5)),
                    subtitle: Text(tool.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => widget.onOpenTool(tool),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
