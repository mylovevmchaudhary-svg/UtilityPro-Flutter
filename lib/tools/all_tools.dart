import 'package:flutter/material.dart';
import '../models/tool_model.dart';
import 'text_tools.dart';
import 'math_number_tools.dart';
import 'unit_tools.dart';
import 'date_color_tools.dart';
import 'finance_health_tools.dart';
import 'crypto_dev_net_tools.dart';
import 'trending_prod_geo_misc_tools.dart';
import 'expanded_tools.dart';

const List<CategoryMeta> categoryMetas = [
  CategoryMeta(id: 'trending', name: 'Trending & AI 2026', icon: Icons.local_fire_department, color: Color(0xFFF97316), subtitle: 'AI, Creator & Dev'),
  CategoryMeta(id: 'unit', name: 'Unit Converters', icon: Icons.straighten, color: Color(0xFFA855F7), subtitle: 'Length, Mass, Data & more'),
  CategoryMeta(id: 'text', name: 'Text Tools', icon: Icons.text_fields, color: Color(0xFF6366F1), subtitle: 'Case, Diff, Encode'),
  CategoryMeta(id: 'numbers', name: 'Number Tools', icon: Icons.tag, color: Color(0xFF06B6D4), subtitle: 'Bases, Primes, Stats'),
  CategoryMeta(id: 'math', name: 'Math & Geometry', icon: Icons.calculate, color: Color(0xFFEF4444), subtitle: 'Equations & Shapes'),
  CategoryMeta(id: 'date', name: 'Date & Time', icon: Icons.calendar_month, color: Color(0xFF10B981), subtitle: 'Age, Diff, Unix'),
  CategoryMeta(id: 'color', name: 'Color & Design', icon: Icons.palette, color: Color(0xFFF59E0B), subtitle: 'HEX, HSL, WCAG'),
  CategoryMeta(id: 'finance', name: 'Finance & Tax', icon: Icons.account_balance_wallet, color: Color(0xFF14B8A6), subtitle: 'EMI, SIP, GST, CAGR'),
  CategoryMeta(id: 'health', name: 'Health & Fitness', icon: Icons.favorite, color: Color(0xFF84CC16), subtitle: 'BMI, TDEE, HR, 1RM'),
  CategoryMeta(id: 'crypto', name: 'Crypto & Security', icon: Icons.lock, color: Color(0xFFFB923C), subtitle: 'SHA, MD5, HMAC, Luhn'),
  CategoryMeta(id: 'web', name: 'Web & Dev Tools', icon: Icons.code, color: Color(0xFF3B82F6), subtitle: 'JSON, JWT, UUID, URL'),
  CategoryMeta(id: 'network', name: 'Network & IP', icon: Icons.lan, color: Color(0xFF8B5CF6), subtitle: 'CIDR, Subnets, Ports'),
  CategoryMeta(id: 'science', name: 'Science & Physics', icon: Icons.science, color: Color(0xFFEC4899), subtitle: 'Ohm, Energy, pH'),
  CategoryMeta(id: 'seo', name: 'SEO & Marketing', icon: Icons.analytics, color: Color(0xFFF97316), subtitle: 'Meta, UTM'),
  CategoryMeta(id: 'social', name: 'Social Media', icon: Icons.share, color: Color(0xFFEC4899), subtitle: 'Engagement'),
  CategoryMeta(id: 'productivity', name: 'Productivity', icon: Icons.checklist, color: Color(0xFF10B981), subtitle: 'NPS, SLA'),
  CategoryMeta(id: 'geography', name: 'Geography & GPS', icon: Icons.public, color: Color(0xFF3B82F6), subtitle: 'Haversine & Cities'),
  CategoryMeta(id: 'misc', name: 'Random & Games', icon: Icons.casino, color: Color(0xFFF59E0B), subtitle: 'Dice, Coin'),
];

final List<ToolDefinition> allTools = [
  ...trendingAndMoreTools,
  ...textTools,
  ...mathNumberTools,
  ...unitTools,
  ...dateColorTools,
  ...financeHealthTools,
  ...cryptoDevNetTools,
  ...expandedTools,
];
