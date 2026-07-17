import 'dart:io';

import 'package:flutter/material.dart';

import 'signature_manager_screen.dart';
import 'signature_store.dart';

/// Shows a bottom sheet listing saved signatures and returns the one picked,
/// or null if the user backed out. If none are saved yet, offers a shortcut
/// to the signature manager instead.
Future<File?> pickSignature(BuildContext context) async {
  final signatures = await SignatureStore.list();
  if (!context.mounted) return null;

  if (signatures.isEmpty) {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('No saved signatures'),
        content: const Text('Draw and save a signature first.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SignatureManagerScreen()),
              );
            },
            child: const Text('Manage signatures'),
          ),
        ],
      ),
    );
    return null;
  }

  return showModalBottomSheet<File>(
    context: context,
    builder: (context) => SafeArea(
      child: GridView.builder(
        padding: const EdgeInsets.all(16),
        shrinkWrap: true,
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 160,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.5,
        ),
        itemCount: signatures.length,
        itemBuilder: (context, index) {
          final file = signatures[index];
          return InkWell(
            onTap: () => Navigator.of(context).pop(file),
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: Theme.of(context).colorScheme.outline),
                borderRadius: BorderRadius.circular(8),
                color: Colors.white,
              ),
              padding: const EdgeInsets.all(8),
              child: Image.file(file, fit: BoxFit.contain),
            ),
          );
        },
      ),
    ),
  );
}
