import 'package:flutter/material.dart';

import '../core/module_registry.dart';
import '../core/tool_module.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('OmniTool')),
      body: toolModules.isEmpty
          ? const Center(child: Text('No tools yet.'))
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 180,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 1,
              ),
              itemCount: toolModules.length,
              itemBuilder: (context, index) {
                final module = toolModules[index];
                return _ToolCard(module: module);
              },
            ),
    );
  }
}

class _ToolCard extends StatelessWidget {
  final ToolModule module;

  const _ToolCard({required this.module});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: module.builder),
          );
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(module.icon, size: 40),
            const SizedBox(height: 12),
            Text(module.name, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
