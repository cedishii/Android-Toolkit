import 'package:flutter/material.dart';

import '../modules/calculator/calculator_screen.dart';
import '../modules/pdf_merger/pdf_merger_screen.dart';
import '../modules/pdf_sign/pdf_sign_home_screen.dart';
import 'tool_module.dart';

/// The single source of truth for which tools appear on the home screen.
///
/// Adding a new tool requires exactly one new entry here (plus its own
/// self-contained folder under lib/modules/).
final List<ToolModule> toolModules = <ToolModule>[
  ToolModule(
    id: 'calculator',
    name: 'Calculator',
    icon: Icons.calculate_outlined,
    builder: (context) => const CalculatorScreen(),
  ),
  ToolModule(
    id: 'pdf_merger',
    name: 'PDF Merger',
    icon: Icons.picture_as_pdf_outlined,
    builder: (context) => const PdfMergerScreen(),
  ),
  ToolModule(
    id: 'pdf_sign',
    name: 'PDF Signature',
    icon: Icons.draw_outlined,
    builder: (context) => const PdfSignHomeScreen(),
  ),
];
