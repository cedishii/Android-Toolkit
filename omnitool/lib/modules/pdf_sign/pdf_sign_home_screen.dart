import 'package:flutter/material.dart';

import 'pdf_signer_screen.dart';
import 'signature_manager_screen.dart';

class PdfSignHomeScreen extends StatelessWidget {
  const PdfSignHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PDF Signature')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.draw_outlined),
              title: const Text('Manage signatures'),
              subtitle: const Text('Draw and save signatures to use later'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SignatureManagerScreen()),
              ),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.picture_as_pdf_outlined),
              title: const Text('Sign a PDF'),
              subtitle: const Text('Place a saved signature onto a PDF'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const PdfSignerScreen()),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
