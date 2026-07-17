import 'dart:io';

import 'package:flutter/material.dart';
import 'package:signature/signature.dart';

import 'signature_store.dart';

class SignatureManagerScreen extends StatefulWidget {
  const SignatureManagerScreen({super.key});

  @override
  State<SignatureManagerScreen> createState() => _SignatureManagerScreenState();
}

class _SignatureManagerScreenState extends State<SignatureManagerScreen> {
  late final SignatureController _controller;
  List<File> _signatures = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _controller = SignatureController(
      penStrokeWidth: 3,
      penColor: Colors.black,
      exportBackgroundColor: Colors.transparent,
    );
    _loadSignatures();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadSignatures() async {
    final sigs = await SignatureStore.list();
    if (!mounted) return;
    setState(() {
      _signatures = sigs;
      _loading = false;
    });
  }

  Future<void> _save() async {
    if (_controller.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Draw a signature first.')),
      );
      return;
    }
    final bytes = await _controller.toPngBytes();
    if (bytes == null) return;
    await SignatureStore.save(bytes);
    _controller.clear();
    await _loadSignatures();
  }

  Future<void> _delete(File file) async {
    await SignatureStore.delete(file);
    await _loadSignatures();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Signatures')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('Draw a new signature', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Container(
                  height: 200,
                  decoration: BoxDecoration(
                    border: Border.all(color: Theme.of(context).colorScheme.outline),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Signature(controller: _controller, backgroundColor: Colors.white),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _controller.clear,
                        child: const Text('Clear'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: _save,
                        child: const Text('Save signature'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text('Saved signatures', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                if (_signatures.isEmpty) const Text('No signatures saved yet.'),
                for (final file in _signatures)
                  Card(
                    child: ListTile(
                      leading: Container(
                        width: 60,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Image.file(file, fit: BoxFit.contain),
                      ),
                      title: Text(file.uri.pathSegments.last),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _delete(file),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
