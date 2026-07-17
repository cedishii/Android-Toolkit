import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

class PdfMergerScreen extends StatefulWidget {
  const PdfMergerScreen({super.key});

  @override
  State<PdfMergerScreen> createState() => _PdfMergerScreenState();
}

class _PdfMergerScreenState extends State<PdfMergerScreen> {
  final List<PlatformFile> _files = [];
  bool _isMerging = false;

  Future<void> _pickFiles() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      allowMultiple: true,
    );
    if (result == null) return;
    setState(() {
      final existingPaths = _files.map((f) => f.path).toSet();
      for (final file in result.files) {
        if (file.path != null && !existingPaths.contains(file.path)) {
          _files.add(file);
        }
      }
    });
  }

  void _removeFile(int index) {
    setState(() => _files.removeAt(index));
  }

  void _onReorder(int oldIndex, int newIndex) {
    setState(() {
      final item = _files.removeAt(oldIndex);
      _files.insert(newIndex, item);
    });
  }

  /// Merges [files] page-by-page into a single PDF using template rendering,
  /// starting a new section whenever the page size changes.
  Future<Uint8List> _mergePdfs(List<File> files) async {
    final newDocument = PdfDocument();
    // syncfusion_flutter_pdf's default (compressed) content streams can come
    // out with a malformed zlib header that other PDF readers reject; saving
    // uncompressed avoids that entirely.
    newDocument.compressionLevel = PdfCompressionLevel.none;
    PdfSection? section;

    for (final file in files) {
      final bytes = await file.readAsBytes();
      final loadedDocument = PdfDocument(inputBytes: bytes);
      for (var i = 0; i < loadedDocument.pages.count; i++) {
        final template = loadedDocument.pages[i].createTemplate();
        if (section == null || section.pageSettings.size != template.size) {
          section = newDocument.sections!.add();
          section.pageSettings.size = template.size;
          section.pageSettings.margins.all = 0;
        }
        section.pages.add().graphics.drawPdfTemplate(template, Offset.zero);
      }
      loadedDocument.dispose();
    }

    final bytes = await newDocument.save();
    newDocument.dispose();
    return Uint8List.fromList(bytes);
  }

  Future<void> _merge() async {
    setState(() => _isMerging = true);
    try {
      final files = _files.map((f) => File(f.path!)).toList();
      final mergedBytes = await _mergePdfs(files);

      final docsDir = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final outputFile = File('${docsDir.path}/merged_$timestamp.pdf');
      await outputFile.writeAsBytes(mergedBytes);

      if (!mounted) return;
      setState(() => _isMerging = false);
      _showSuccessDialog(outputFile);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isMerging = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to merge PDFs: $e')),
      );
    }
  }

  void _showSuccessDialog(File outputFile) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Merge complete'),
        content: Text('Saved to:\n${outputFile.path}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              SharePlus.instance.share(
                ShareParams(files: [XFile(outputFile.path)], text: 'Merged PDF'),
              );
            },
            child: const Text('Share'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canMerge = _files.length >= 2 && !_isMerging;
    return Scaffold(
      appBar: AppBar(title: const Text('PDF Merger')),
      body: Column(
        children: [
          Expanded(
            child: _files.isEmpty
                ? const Center(child: Text('Add 2 or more PDFs to merge them.'))
                : ReorderableListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: _files.length,
                    onReorderItem: _onReorder,
                    itemBuilder: (context, index) {
                      final file = _files[index];
                      return ListTile(
                        key: ValueKey(file.path),
                        leading: const Icon(Icons.picture_as_pdf),
                        title: Text(file.name, overflow: TextOverflow.ellipsis),
                        trailing: IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => _removeFile(index),
                        ),
                      );
                    },
                  ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isMerging ? null : _pickFiles,
                      icon: const Icon(Icons.add),
                      label: const Text('Add PDFs'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: canMerge ? _merge : null,
                      icon: _isMerging
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.merge_type),
                      label: Text(_isMerging ? 'Merging...' : 'Merge'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
