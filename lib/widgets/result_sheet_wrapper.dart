import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

class ResultSheetWrapper extends StatefulWidget {
  final Widget sheetContent;
  final double contentWidth;
  const ResultSheetWrapper({Key? key, required this.sheetContent, this.contentWidth = 1000}) : super(key: key);

  @override
  State<ResultSheetWrapper> createState() => _ResultSheetWrapperState();
}

class _ResultSheetWrapperState extends State<ResultSheetWrapper> {
  final GlobalKey _sheetKey = GlobalKey();
  bool _panZoomEnabled = false;
  double _scaleToFit = 1.0;

  void _updateScaleToFit(double screenWidth) {
    final desired = widget.contentWidth;
    if (screenWidth <= 0) return;
    final newScale = screenWidth / desired;
    _scaleToFit = newScale < 1.0 ? newScale : 1.0;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    _updateScaleToFit(screenWidth);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            children: [
              Expanded(child: Container()),
              Flexible(
                fit: FlexFit.loose,
                child: TextButton.icon(
                  onPressed: () => setState(() => _panZoomEnabled = !_panZoomEnabled),
                  icon: Icon(_panZoomEnabled ? Icons.open_in_full : Icons.pan_tool),
                  label: Text(
                    _panZoomEnabled ? 'Disable Pan/Zoom' : 'Pan / Zoom',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                fit: FlexFit.loose,
                child: ElevatedButton.icon(
                  onPressed: _exportPdf,
                  icon: const Icon(Icons.download),
                  label: const Text('Download PDF', overflow: TextOverflow.ellipsis),
                ),
              ),
            ],
          ),
        ),

        Flexible(
          fit: FlexFit.loose,
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: Center(
              child: RepaintBoundary(
                key: _sheetKey,
                child: LayoutBuilder(builder: (context, constraints) {
                  if (_panZoomEnabled) {
                    return InteractiveViewer(
                      panEnabled: true,
                      scaleEnabled: true,
                      boundaryMargin: const EdgeInsets.all(1000),
                      minScale: 0.5,
                      maxScale: 3.0,
                      child: SizedBox(width: widget.contentWidth, child: widget.sheetContent),
                    );
                  } else {
                    return Transform.scale(
                      scale: _scaleToFit,
                      alignment: Alignment.topCenter,
                      child: SizedBox(width: widget.contentWidth, child: widget.sheetContent),
                    );
                  }
                }),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _exportPdf() async {
    try {
      final boundary = _sheetKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Unable to find sheet to export.')));
        return;
      }

      final ui.Image image = await boundary.toImage(pixelRatio: 2.0);
      final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) throw Exception('Failed to convert image to bytes.');
      final Uint8List pngBytes = byteData.buffer.asUint8List();

      final pdf = pw.Document();
      final pw.ImageProvider img = pw.MemoryImage(pngBytes);
      pdf.addPage(pw.Page(pageFormat: PdfPageFormat.a4, build: (pw.Context ctx) => pw.Center(child: pw.Image(img, fit: pw.BoxFit.contain))));

      final pdfBytes = await pdf.save();
      await Printing.sharePdf(bytes: pdfBytes, filename: 'result_sheet.pdf');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Export failed: $e')));
    }
  }
}
