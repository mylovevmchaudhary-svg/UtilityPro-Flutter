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
  String _selectedCat = 'all';
  String _searchQuery = '';
  final TextEditingController _searchCtrl = TextEditingController();

  CategoryMeta _metaFor(String catId) =>
      categoryMetas.where((c) => c.id == catId).firstOrNull ?? categoryMetas.first;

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
              child: const Icon(Icons.grid_view_rounded, color: Colors.white, size: 18),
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
              '${allTools.length} Tools',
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
          _buildCategoriesGrid(cs),
          _buildSearchBody(cs),
          _buildFavoritesBody(cs),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (idx) => setState(() => _tab = idx),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Tools'),
          NavigationDestination(icon: Icon(Icons.category_outlined), selectedIcon: Icon(Icons.category), label: 'Categories'),
          NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
          NavigationDestination(icon: Icon(Icons.bookmark_outline), selectedIcon: Icon(Icons.bookmark), label: 'Saved'),
        ],
      ),
    );
  }

  Widget _buildHomeBody(ColorScheme cs) {
    final filtered = _selectedCat == 'all'
        ? allTools
        : allTools.where((t) => t.category == _selectedCat).toList();

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              readOnly: true,
              onTap: () => setState(() => _tab = 2),
              decoration: InputDecoration(
                hintText: 'Search ${allTools.length} tools (CGPA, BMI, EMI, Unit...)',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: cs.surface,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: cs.outlineVariant)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.7))),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text('All (${allTools.length})'),
                    selected: _selectedCat == 'all',
                    onSelected: (_) => setState(() => _selectedCat = 'all'),
                  ),
                ),
                ...categoryMetas.where((c) => allTools.any((t) => t.category == c.id)).map((c) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      avatar: Icon(c.icon, size: 16, color: c.color),
                      label: Text(c.name),
                      selected: _selectedCat == c.id,
                      onSelected: (_) => setState(() => _selectedCat = c.id),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.92,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, idx) => _buildToolCard(filtered[idx], cs),
              childCount: filtered.length,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoriesGrid(ColorScheme cs) {
    final activeCats = categoryMetas.where((c) => allTools.any((t) => t.category == c.id)).toList();
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.35,
      ),
      itemCount: activeCats.length,
      itemBuilder: (_, idx) {
        final cat = activeCats[idx];
        final count = allTools.where((t) => t.category == cat.id).length;
        return Material(
          color: cs.surface,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => _openCategory(cat),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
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
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: cat.color.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(cat.icon, color: cat.color, size: 22),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text('$count', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(cat.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
                      Text(cat.subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSearchBody(ColorScheme cs) {
    final q = _searchQuery.trim().toLowerCase();
    final matches = q.isEmpty
        ? allTools
        : allTools.where((t) => t.name.toLowerCase().contains(q) || t.description.toLowerCase().contains(q) || t.category.toLowerCase().contains(q)).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _searchCtrl,
            onChanged: (v) => setState(() => _searchQuery = v),
            decoration: InputDecoration(
              hintText: 'Search ${allTools.length} tools...',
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
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.92,
            ),
            itemCount: matches.length,
            itemBuilder: (_, idx) => _buildToolCard(matches[idx], cs),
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
            Text('Tap the bookmark icon on any card to save it.', style: TextStyle(color: cs.onSurfaceVariant)),
          ],
        ),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.92,
      ),
      itemCount: favs.length,
      itemBuilder: (_, idx) => _buildToolCard(favs[idx], cs),
    );
  }

  Widget _buildToolCard(ToolDefinition tool, ColorScheme cs) {
    final meta = _metaFor(tool.category);
    final isFav = widget.favorites.contains(tool.id);
    return Material(
      color: cs.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _openTool(tool),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.65)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: meta.color.withValues(alpha: 0.13),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(meta.icon, color: meta.color, size: 20),
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => widget.onToggleFavorite(tool.id),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        isFav ? Icons.bookmark : Icons.bookmark_outline,
                        size: 20,
                        color: isFav ? cs.primary : cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                tool.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, height: 1.25),
              ),
              const SizedBox(height: 5),
              Expanded(
                child: Text(
                  tool.description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant, height: 1.3),
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: meta.color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  meta.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: meta.color),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
