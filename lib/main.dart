import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'tools/all_tools.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const UtilityProApp());
}

class UtilityProApp extends StatefulWidget {
  const UtilityProApp({super.key});

  @override
  State<UtilityProApp> createState() => _UtilityProAppState();
}

class _UtilityProAppState extends State<UtilityProApp> {
  ThemeMode _themeMode = ThemeMode.dark;
  final Set<String> _favorites = <String>{};
  final List<String> _recentIds = <String>[];

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  void _toggleFavorite(String id) {
    setState(() {
      if (_favorites.contains(id)) {
        _favorites.remove(id);
      } else {
        _favorites.add(id);
      }
    });
  }

  void _recordUsage(String id) {
    setState(() {
      _recentIds.remove(id);
      _recentIds.insert(0, id);
      if (_recentIds.length > 20) _recentIds.removeLast();
    });
  }

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF6366F1);
    return MaterialApp(
      title: 'UtilityPro (${allTools.length}+ Tools)',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.light),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark),
        scaffoldBackgroundColor: const Color(0xFF0F0F1A),
      ),
      home: HomeScreen(
        isDark: _themeMode == ThemeMode.dark,
        onToggleTheme: _toggleTheme,
        favorites: _favorites,
        recentIds: _recentIds,
        onToggleFavorite: _toggleFavorite,
        onRecordUsage: _recordUsage,
      ),
    );
  }
}
