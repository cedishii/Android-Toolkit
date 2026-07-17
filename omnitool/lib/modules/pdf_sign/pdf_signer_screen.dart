import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdfx/pdfx.dart' as pdfx;
import 'package:share_plus/share_plus.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart' as sf;

import 'signature_overlay.dart';
import 'signature_picker_sheet.dart';

class PdfSignerScreen extends StatefulWidget {
  const PdfSignerScreen({super.key});

  @override
  State<PdfSignerScreen> createState() => _PdfSignerScreenState();
}

class _PdfSignerScreenState extends State<PdfSignerScreen> {
  File? _pdfFile;
  pdfx.PdfDocument? _pdfDoc;
  int _pageIndex = 0;
  Uint8List? _pageImageBytes;
  double _pageWidthPts = 1;
  double _pageHeightPts = 1;
  bool _isRendering = false;
  bool _isSaving = false;

  File? _signatureFile;
  double _signatureAspectRatio = 2;
  Offset? _placementFraction;
  double _placementWidthFraction = 0.35;

  @override
  void dispose() {
    _pdfDoc?.close();
    super.dispose();
  }

  Future<void> _pickPdf() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    final path = result?.files.single.path;
    if (path == null) return;

    await _pdfDoc?.close();
    final doc = await pdfx.PdfDocument.openFile(path);
    setState(() {
      _pdfFile = File(path);
      _pdfDoc = doc;
      _pageIndex = 0;
      _placementFraction = null;
    });
    await _renderPage(0);
  }

  Future<void> _renderPage(int index) async {
    final doc = _pdfDoc;
    if (doc == null) return;
    setState(() => _isRendering = true);
    final page = await doc.getPage(index + 1);
    final image = await page.render(
      width: page.width * 2,
      height: page.height * 2,
      format: pdfx.PdfPageImageFormat.png,
    );
    final widthPts = page.width;
    final heightPts = page.height;
    await page.close();
    if (!mounted) return;
    setState(() {
      _pageIndex = index;
      _pageImageBytes = image?.bytes;
      _pageWidthPts = widthPts;
      _pageHeightPts = heightPts;
      _placementFraction = null;
      _isRendering = false;
    });
  }

  Future<void> _pickSignature() async {
    final file = await pickSignature(context);
    if (file == null) return;
    final bytes = await file.readAsBytes();
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    final ratio = frame.image.width / frame.image.height;
    frame.image.dispose();
    setState(() {
      _signatureFile = file;
      _signatureAspectRatio = ratio;
      _placementFraction = null;
    });
  }

  void _onPageTap(TapUpDetails details, Size displaySize) {
    if (_signatureFile == null || _placementFraction != null) return;
    final width = _placementWidthFraction * displaySize.width;
    final height = width / _signatureAspectRatio;
    final dx = (details.localPosition.dx - width / 2) / displaySize.width;
    final dy = (details.localPosition.dy - height / 2) / displaySize.height;
    final maxDx = 1 - _placementWidthFraction;
    final maxDy = 1 - (height / displaySize.height);
    setState(() {
      _placementFraction = Offset(
        dx.clamp(0.0, maxDx <= 0 ? 0.0 : maxDx),
        dy.clamp(0.0, maxDy <= 0 ? 0.0 : maxDy),
      );
    });
  }

  Future<void> _saveSignedPdf() async {
    final pdfFile = _pdfFile;
    final sigFile = _signatureFile;
    final placement = _placementFraction;
    if (pdfFile == null || sigFile == null || placement == null) return;

    setState(() => _isSaving = true);
    try {
      final originalBytes = await pdfFile.readAsBytes();
      final sigBytes = await sigFile.readAsBytes();

      final document = sf.PdfDocument(inputBytes: originalBytes);
      // Avoid syncfusion_flutter_pdf's compressed content streams, which can
      // come out with a malformed zlib header that other PDF readers reject.
      document.compressionLevel = sf.PdfCompressionLevel.none;
      final page = document.pages[_pageIndex];
      final pageSize = page.size;

      final widthPts = _placementWidthFraction * pageSize.width;
      final heightPts = widthPts / _signatureAspectRatio;
      final xPts = placement.dx * pageSize.width;
      final yPts = placement.dy * pageSize.height;

      page.graphics.drawImage(
        sf.PdfBitmap(sigBytes),
        Rect.fromLTWH(xPts, yPts, widthPts, heightPts),
      );

      final outBytes = await document.save();
      document.dispose();

      final docsDir = await getApplicationDocumentsDirectory();
      final outFile = File('${docsDir.path}/signed_${DateTime.now().millisecondsSinceEpoch}.pdf');
      await outFile.writeAsBytes(outBytes);

      if (!mounted) return;
      setState(() => _isSaving = false);
      _showSuccessDialog(outFile);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save signed PDF: $e')),
      );
    }
  }

  void _showSuccessDialog(File outputFile) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('PDF signed'),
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
                ShareParams(files: [XFile(outputFile.path)], text: 'Signed PDF'),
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
    final pageCount = _pdfDoc?.pagesCount ?? 0;
    final canSave = _pdfFile != null && _signatureFile != null && _placementFraction != null && !_isSaving;

    return Scaffold(
      appBar: AppBar(title: const Text('Sign a PDF')),
      body: _pdfFile == null
          ? Center(
              child: FilledButton.icon(
                onPressed: _pickPdf,
                icon: const Icon(Icons.picture_as_pdf_outlined),
                label: const Text('Pick a PDF'),
              ),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left),
                        onPressed: _pageIndex > 0 ? () => _renderPage(_pageIndex - 1) : null,
                      ),
                      Text('Page ${_pageIndex + 1} of $pageCount'),
                      IconButton(
                        icon: const Icon(Icons.chevron_right),
                        onPressed: _pageIndex < pageCount - 1 ? () => _renderPage(_pageIndex + 1) : null,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Center(
                    child: _isRendering || _pageImageBytes == null
                        ? const CircularProgressIndicator()
                        : AspectRatio(
                            aspectRatio: _pageWidthPts / _pageHeightPts,
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                final displaySize = Size(constraints.maxWidth, constraints.maxHeight);
                                return GestureDetector(
                                  onTapUp: (details) => _onPageTap(details, displaySize),
                                  child: Stack(
                                    children: [
                                      Positioned.fill(
                                        child: Image.memory(_pageImageBytes!, fit: BoxFit.fill),
                                      ),
                                      if (_signatureFile != null && _placementFraction != null)
                                        SignatureOverlay(
                                          signatureFile: _signatureFile!,
                                          topLeftFraction: _placementFraction!,
                                          widthFraction: _placementWidthFraction,
                                          aspectRatio: _signatureAspectRatio,
                                          pageDisplaySize: displaySize,
                                          onPositionChanged: (frac) => setState(() => _placementFraction = frac),
                                        ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                  ),
                ),
                if (_placementFraction != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        const Icon(Icons.photo_size_select_small),
                        Expanded(
                          child: Slider(
                            value: _placementWidthFraction,
                            min: 0.1,
                            max: 0.7,
                            onChanged: (v) => setState(() => _placementWidthFraction = v),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => setState(() => _placementFraction = null),
                        ),
                      ],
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
                            onPressed: _pickSignature,
                            icon: const Icon(Icons.draw_outlined),
                            label: Text(_signatureFile == null ? 'Choose signature' : 'Change signature'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: canSave ? _saveSignedPdf : null,
                            icon: _isSaving
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Icon(Icons.check),
                            label: Text(_isSaving ? 'Saving...' : 'Save signed PDF'),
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
