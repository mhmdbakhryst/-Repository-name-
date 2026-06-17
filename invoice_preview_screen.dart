import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import '../models/invoice.dart';
import '../models/project.dart';
import '../services/pdf_service.dart';
import '../theme/app_theme.dart';
import 'dart:io';

class InvoicePreviewScreen extends StatefulWidget {
  final Invoice invoice;
  final Project project;

  const InvoicePreviewScreen({
    super.key,
    required this.invoice,
    required this.project,
  });

  @override
  State<InvoicePreviewScreen> createState() => _InvoicePreviewScreenState();
}

class _InvoicePreviewScreenState extends State<InvoicePreviewScreen> {
  bool _isGenerating = false;

  Color get _primaryColor {
    final colors = {
      'blue': const Color(0xFF1A237E),
      'green': const Color(0xFF1B5E20),
      'red': const Color(0xFFAD1457),
      'dark': const Color(0xFF263238),
      'gold': const Color(0xFF6D4C41),
    };
    return colors[widget.project.templateColor] ?? const Color(0xFF1A237E);
  }

  Future<void> _sharePdf() async {
    setState(() => _isGenerating = true);
    try {
      final file = await PdfService.generateInvoicePdf(
          widget.invoice, widget.project);
      await Share.shareXFiles(
        [XFile(file.path)],
        text: '${widget.invoice.typeArabic} رقم ${widget.invoice.number}',
      );
    } catch (e) {
      _showError('حدث خطأ أثناء التصدير');
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  Future<void> _print() async {
    setState(() => _isGenerating = true);
    try {
      await PdfService.printInvoice(widget.invoice, widget.project);
    } catch (e) {
      _showError('حدث خطأ أثناء الطباعة');
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('معاينة - ${widget.invoice.typeArabic}'),
        actions: [
          if (_isGenerating)
            const Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(color: Colors.white),
            )
          else ...[
            IconButton(
              icon: const Icon(Icons.print),
              onPressed: _print,
              tooltip: 'طباعة',
            ),
            IconButton(
              icon: const Icon(Icons.share),
              onPressed: _sharePdf,
              tooltip: 'مشاركة',
            ),
          ],
        ],
      ),
      body: PdfPreview(
        build: (_) async {
          final file = await PdfService.generateInvoicePdf(
              widget.invoice, widget.project);
          return file.readAsBytes();
        },
        canChangeOrientation: false,
        canChangePageFormat: false,
        canDebug: false,
        actions: [],
        allowPrinting: true,
        allowSharing: true,
        pdfFileName: 'invoice_${widget.invoice.number}.pdf',
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        color: Colors.white,
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _isGenerating ? null : _print,
                icon: const Icon(Icons.print_outlined),
                label: const Text('طباعة'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _isGenerating ? null : _sharePdf,
                icon: const Icon(Icons.share),
                label: const Text('مشاركة / واتساب'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: const Color(0xFF25D366),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
