import 'package:flutter/material.dart';
import '../models/tool_model.dart';
import '../tools/all_tools.dart';
import 'category_screen.dart';
import 'tool_runner_screen.dart';

class HomeScreen extends StatefulWidget {
  final bool isDark;
  final VoidCallback onToggleTheme;
  final Set<String> favorites;
  final List<String> recentIds;
  final ValueChanged<String> onToggleFavorite;
  final ValueChanged<String> onRecordUsage;

  const HomeScreen({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
    required this.favorites,
    required this.recentIds,
    required this.onToggleFavorite,
    required this.onRecordUsage,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  String _searchQuery = '';
  final TextEditingController _searchCtrl = TextEditingController();

  void _openTool(ToolDefinition tool) {
    widget.onRecordUsage(tool.id);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ToolRunnerScreen(
          tool: tool,
          isFavorite: widget.favorites.contains(tool.id),
          onToggleFavorite: () => widget.onToggleFavorite(tool.id),
        ),
      ),
    );
  }

  void _openCategory(CategoryMeta cat) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CategoryScreen(
          category: cat,
          favorites: widget.favorites,
          onOpenTool: _openTool,
        ),
      ),
    );
  }

  void _quickSearch(String query) {
    _searchCtrl.text = query;
    setState(() {
      _searchQuery = query;
      _tab = 2;
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: cs.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.apps_rounded, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 10),
            const Text('UtilityPro', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 19)),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 4),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: cs.primaryContainer,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${allTools.length}+ Tools',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cs.onPrimaryContainer),
            ),
          ),
          IconButton(
            icon: Icon(widget.isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
            onPressed: widget.onToggleTheme,
            tooltip: 'Switch Theme',
          ),
        ],
      ),
      body: IndexedStack(
        index: _tab,
        children: [
          _buildHomeBody(cs),
          _buildCategoryInline(categoryMetas.first),
          _buildSearchBody(cs),
          _buildFavoritesBody(cs),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (idx) => setState(() => _tab = idx),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.auto_awesome_outlined), selectedIcon: Icon(Icons.auto_awesome), label: 'Trending'),
          NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
          NavigationDestination(icon: Icon(Icons.bookmark_outline), selectedIcon: Icon(Icons.bookmark), label: 'Saved'),
        ],
      ),
    );
  }

  Widget _buildHomeBody(ColorScheme cs) {
    final recents = widget.recentIds
        .map((id) => allTools.where((t) => t.id == id).firstOrNull)
        .whereType<ToolDefinition>()
        .take(4)
        .toList();

    const quickChips = ['Percentage', 'BMI', 'Age', 'EMI', 'Quadratic', 'Word', 'JSON', 'Unit'];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        TextField(
          readOnly: true,
          onTap: () => setState(() => _tab = 2),
          decoration: InputDecoration(
            hintText: 'Search ${allTools.length}+ tools (e.g. Percentage, BMI, Age)...',
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: cs.surface,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: cs.outlineVariant),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.7)),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Quick Access for Students & Daily Use',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: quickChips.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, idx) => ActionChip(
              label: Text(quickChips[idx], style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
              onPressed: () => _quickSearch(quickChips[idx]),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
          ),
        ),
        if (recents.isNotEmpty) ...[
          const SizedBox(height: 20),
          const Text('Recently Used', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          ...recents.map((t) => _toolTile(t, cs)),
        ],
        const SizedBox(height: 22),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('All Categories', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            Text('${categoryMetas.length} categories', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
          ],
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.5,
          ),
          itemCount: categoryMetas.length,
          itemBuilder: (_, idx) {
            final cat = categoryMetas[idx];
            final count = allTools.where((t) => t.category == cat.id).length;
            return Material(
              color: cs.surface,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => _openCategory(cat),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.6)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: cat.color.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(cat.icon, color: cat.color, size: 20),
                          ),
                          Text('$count', style: TextStyle(fontWeight: FontWeight.w700, color: cs.onSurfaceVariant, fontSize: 13)),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(cat.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                          Text(cat.subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildCategoryInline(CategoryMeta cat) {
    final tools = allTools.where((t) => t.category == cat.id).toList();
    final cs = Theme.of(context).colorScheme;
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: tools.length + 1,
      itemBuilder: (_, idx) {
        if (idx == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text('${cat.name} (${tools.length})', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          );
        }
        return _toolTile(tools[idx - 1], cs);
      },
    );
  }

  Widget _buildSearchBody(ColorScheme cs) {
    final q = _searchQuery.trim().toLowerCase();
    final matches = q.isEmpty
        ? allTools.take(30).toList()
        : allTools.where((t) => t.name.toLowerCase().contains(q) || t.description.toLowerCase().contains(q) || t.category.toLowerCase().contains(q)).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _searchCtrl,
            onChanged: (v) => setState(() => _searchQuery = v),
            decoration: InputDecoration(
              hintText: 'Search ${allTools.length}+ tools...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
              filled: true,
              fillColor: cs.surface,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              q.isEmpty ? 'Popular tools' : '${matches.length} tools found',
              style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant),
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: matches.length,
            itemBuilder: (_, idx) => _toolTile(matches[idx], cs),
          ),
        ),
      ],
    );
  }

  Widget _buildFavoritesBody(ColorScheme cs) {
    final favs = allTools.where((t) => widget.favorites.contains(t.id)).toList();
    if (favs.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bookmark_outline, size: 52, color: cs.onSurfaceVariant),
            const SizedBox(height: 12),
            const Text('No saved tools yet', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text('Tap the bookmark icon on any tool to save it.', style: TextStyle(color: cs.onSurfaceVariant)),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: favs.length,
      itemBuilder: (_, idx) => _toolTile(favs[idx], cs),
    );
  }

  Widget _toolTile(ToolDefinition tool, ColorScheme cs) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: ListTile(
        title: Text(tool.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5)),
        subtitle: Text(tool.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant)),
        trailing: Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
        onTap: () => _openTool(tool),
      ),
    );
  }
}
