import 'dart:io';

import 'package:flutter/material.dart';

/// A draggable signature image positioned over a page preview.
///
/// Position and size are tracked as fractions (0.0-1.0) of the page's
/// displayed width/height so the same placement maps directly onto the
/// PDF's real page dimensions (in points) at flatten time.
class SignatureOverlay extends StatelessWidget {
  final File signatureFile;
  final Offset topLeftFraction;
  final double widthFraction;
  final double aspectRatio;
  final Size pageDisplaySize;
  final ValueChanged<Offset> onPositionChanged;

  const SignatureOverlay({
    super.key,
    required this.signatureFile,
    required this.topLeftFraction,
    required this.widthFraction,
    required this.aspectRatio,
    required this.pageDisplaySize,
    required this.onPositionChanged,
  });

  @override
  Widget build(BuildContext context) {
    final width = widthFraction * pageDisplaySize.width;
    final height = width / aspectRatio;

    return Positioned(
      left: topLeftFraction.dx * pageDisplaySize.width,
      top: topLeftFraction.dy * pageDisplaySize.height,
      width: width,
      height: height,
      child: GestureDetector(
        onPanUpdate: (details) {
          final newDx = topLeftFraction.dx + details.delta.dx / pageDisplaySize.width;
          final newDy = topLeftFraction.dy + details.delta.dy / pageDisplaySize.height;
          final maxDx = 1 - widthFraction;
          final maxDy = 1 - (height / pageDisplaySize.height);
          onPositionChanged(
            Offset(newDx.clamp(0.0, maxDx <= 0 ? 0.0 : maxDx), newDy.clamp(0.0, maxDy <= 0 ? 0.0 : maxDy)),
          );
        },
        child: Container(
          decoration: BoxDecoration(border: Border.all(color: Colors.blueAccent, width: 1.5)),
          child: Image.file(signatureFile, fit: BoxFit.contain),
        ),
      ),
    );
  }
}
