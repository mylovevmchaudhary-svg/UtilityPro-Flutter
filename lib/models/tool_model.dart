import 'package:flutter/material.dart';

enum ToolInputType { text, multiline, number, dropdown, toggle, date }

class ToolInput {
  final String id;
  final String label;
  final ToolInputType type;
  final String? hint;
  final List<String>? options;
  final String? defaultValue;
  final bool required;

  const ToolInput({
    required this.id,
    required this.label,
    this.type = ToolInputType.text,
    this.hint,
    this.options,
    this.defaultValue,
    this.required = false,
  });
}

class ToolResult {
  final String output;
  final String? error;
  final List<Color>? colors;

  const ToolResult({
    this.output = '',
    this.error,
    this.colors,
  });
}

class ToolDefinition {
  final String id;
  final String name;
  final String category;
  final String description;
  final List<ToolInput> inputs;
  final ToolResult Function(Map<String, dynamic> inputs) run;

  const ToolDefinition({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.inputs,
    required this.run,
  });
}

class CategoryMeta {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final String subtitle;

  const CategoryMeta({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.subtitle,
  });
}
