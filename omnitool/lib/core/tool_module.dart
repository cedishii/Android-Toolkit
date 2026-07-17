import 'package:flutter/material.dart';

/// Describes a single tool that appears as a card on the home screen.
///
/// To add a new tool: create its screen(s) under `lib/modules/<name>/`,
/// then add one [ToolModule] entry to the list in module_registry.dart.
class ToolModule {
  final String id;
  final String name;
  final IconData icon;
  final WidgetBuilder builder;

  const ToolModule({
    required this.id,
    required this.name,
    required this.icon,
    required this.builder,
  });
}
