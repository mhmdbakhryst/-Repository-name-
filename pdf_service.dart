import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import '../models/invoice.dart';
import '../models/project.dart';

class PdfService {
  static Future<File> generateInvoicePdf(Invoice invoice, Project project) async {
    final pdf = pw.Document();
    final primaryColor = _getColor(project.templateColor);

    // Load Arabic font
    final arabicFont = await PdfGoogleFonts.cairoRegular();
    final arabicBoldFont = await PdfGoogleFonts.cairoBold();

    // Load logo if exists
    pw.MemoryImage? logoImage;
    if (project.logoPath != null) {
      final logoFile = File(project.logoPath!);
      if (await logoFile.exists()) {
        logoImage = pw.MemoryImage(await logoFile.readAsBytes());
      }
    }

    if (invoice.type == InvoiceType.sale) {
      pdf.addPage(_buildSaleInvoicePage(
        invoice, project, primaryColor, arabicFont, arabicBoldFont, logoImage,
      ));
    } else {
      pdf.addPage(_buildVoucherPage(
        invoice, project, primaryColor, arabicFont, arabicBoldFont, logoImage,
      ));
    }

    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/invoice_${invoice.number}.pdf');
    await file.writeAsBytes(await pdf.save());
    return file;
  }

  static pw.Page _buildSaleInvoicePage(
    Invoice invoice,
    Project project,
    PdfColor primaryColor,
    pw.Font font,
    pw.Font boldFont,
    pw.MemoryImage? logo,
  ) {
    return pw.Page(
      pageFormat: PdfPageFormat.a4,
      textDirection: pw.TextDirection.rtl,
      theme: pw.ThemeData.withFont(base: font, bold: boldFont),
      build: (ctx) {
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            // Header
            pw.Container(
              padding: const pw.EdgeInsets.all(16),
              decoration: pw.BoxDecoration(color: primaryColor),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        project.name,
                        style: pw.TextStyle(
                          color: PdfColors.white,
                          fontSize: 22,
                          font: boldFont,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        project.activity,
                        style: const pw.TextStyle(color: PdfColors.white70, fontSize: 12),
                      ),
                      pw.Text(
                        project.address,
                        style: const pw.TextStyle(color: PdfColors.white70, fontSize: 11),
                      ),
                      pw.Text(
                        project.phone,
                        style: const pw.TextStyle(color: PdfColors.white70, fontSize: 11),
                      ),
                    ],
                  ),
                  if (logo != null)
                    pw.Container(
                      width: 80,
                      height: 80,
                      decoration: const pw.BoxDecoration(color: PdfColors.white),
                      child: pw.Image(logo),
                    )
                  else
                    pw.Container(
                      width: 80,
                      height: 80,
                      decoration: const pw.BoxDecoration(
                        color: PdfColors.white,
                        shape: pw.BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ),

            pw.SizedBox(height: 12),

            // Invoice title & info
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('فاتورة بيع',
                    style: pw.TextStyle(
                        fontSize: 20, font: boldFont, color: primaryColor)),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text('رقم: ${invoice.number}',
                        style: const pw.TextStyle(fontSize: 12)),
                    pw.Text(
                        'التاريخ: ${invoice.date.day}/${invoice.date.month}/${invoice.date.year}',
                        style: const pw.TextStyle(fontSize: 12)),
                    pw.Text(invoice.isCash ? 'نقداً' : 'آجل',
                        style: pw.TextStyle(
                            fontSize: 12,
                            color: invoice.isCash ? PdfColors.green800 : PdfColors.orange800)),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 8),
            pw.Text('المحترم / ${invoice.clientName}',
                style: const pw.TextStyle(fontSize: 13)),
            pw.SizedBox(height: 12),

            // Table
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey300),
              columnWidths: {
                0: const pw.FlexColumnWidth(4),
                1: const pw.FlexColumnWidth(1.5),
                2: const pw.FlexColumnWidth(2),
                3: const pw.FlexColumnWidth(2),
              },
              children: [
                // Header row
                pw.TableRow(
                  decoration: pw.BoxDecoration(color: primaryColor),
                  children: ['التفاصيل', 'الكمية', 'سعر الوحدة', 'الإجمالي']
                      .map((h) => pw.Padding(
                            padding: const pw.EdgeInsets.all(8),
                            child: pw.Text(h,
                                style: pw.TextStyle(
                                    color: PdfColors.white,
                                    font: boldFont,
                                    fontSize: 11),
                                textAlign: pw.TextAlign.center),
                          ))
                      .toList(),
                ),
                // Items
                ...invoice.items.map((item) => pw.TableRow(
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text(item.description, style: const pw.TextStyle(fontSize: 11)),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text(item.quantity.toStringAsFixed(item.quantity % 1 == 0 ? 0 : 2),
                              textAlign: pw.TextAlign.center,
                              style: const pw.TextStyle(fontSize: 11)),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text(item.unitPrice.toStringAsFixed(2),
                              textAlign: pw.TextAlign.center,
                              style: const pw.TextStyle(fontSize: 11)),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text(item.total.toStringAsFixed(2),
                              textAlign: pw.TextAlign.center,
                              style: pw.TextStyle(font: boldFont, fontSize: 11)),
                        ),
                      ],
                    )),
              ],
            ),

            pw.SizedBox(height: 8),

            // Total
            pw.Align(
              alignment: pw.Alignment.centerLeft,
              child: pw.Container(
                width: 200,
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  color: primaryColor,
                  borderRadius: pw.BorderRadius.circular(8),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('الإجمالي:',
                        style: pw.TextStyle(color: PdfColors.white, font: boldFont)),
                    pw.Text('${invoice.totalAmount.toStringAsFixed(2)} ﷼',
                        style: pw.TextStyle(color: PdfColors.white, font: boldFont)),
                  ],
                ),
              ),
            ),
            pw.SizedBox(height: 8),
            pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                color: PdfColors.grey100,
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Text(
                'فقط: ${invoice.amountInWords}',
                style: const pw.TextStyle(fontSize: 12),
              ),
            ),

            if (invoice.notes != null && invoice.notes!.isNotEmpty) ...[
              pw.SizedBox(height: 8),
              pw.Text('ملاحظات: ${invoice.notes}',
                  style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey700)),
            ],

            pw.Spacer(),

            // Signatures
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(children: [
                  pw.Text('توقيع العميل', style: const pw.TextStyle(fontSize: 11)),
                  pw.SizedBox(height: 30),
                  pw.Container(width: 100, height: 1, color: PdfColors.black),
                ]),
                pw.Column(children: [
                  pw.Text('توقيع المسؤول', style: const pw.TextStyle(fontSize: 11)),
                  pw.SizedBox(height: 30),
                  pw.Container(width: 100, height: 1, color: PdfColors.black),
                ]),
              ],
            ),
            pw.SizedBox(height: 8),
            pw.Center(
              child: pw.Text('غايتنا إرضاء عملائنا',
                  style: pw.TextStyle(color: primaryColor, font: boldFont, fontSize: 12)),
            ),
          ],
        );
      },
    );
  }

  static pw.Page _buildVoucherPage(
    Invoice invoice,
    Project project,
    PdfColor primaryColor,
    pw.Font font,
    pw.Font boldFont,
    pw.MemoryImage? logo,
  ) {
    return pw.Page(
      pageFormat: PdfPageFormat.a5.landscape,
      textDirection: pw.TextDirection.rtl,
      theme: pw.ThemeData.withFont(base: font, bold: boldFont),
      build: (ctx) {
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            // Header
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: pw.BoxDecoration(color: primaryColor),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(project.name,
                      style: pw.TextStyle(
                          color: PdfColors.white, font: boldFont, fontSize: 16)),
                  pw.Text(invoice.typeArabic,
                      style: pw.TextStyle(
                          color: PdfColors.white, font: boldFont, fontSize: 20)),
                ],
              ),
            ),
            pw.SizedBox(height: 12),

            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('رقم: ${invoice.number}', style: const pw.TextStyle(fontSize: 12)),
                pw.Text(
                    'التاريخ: ${invoice.date.day}/${invoice.date.month}/${invoice.date.year}',
                    style: const pw.TextStyle(fontSize: 12)),
              ],
            ),
            pw.SizedBox(height: 12),

            pw.Text(
              '${invoice.type == InvoiceType.receipt ? "استلمت من الأخ" : "يصرف للأخ"}: ${invoice.receivedFrom ?? invoice.clientName}  المحترم',
              style: const pw.TextStyle(fontSize: 13),
            ),
            pw.SizedBox(height: 8),

            pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: primaryColor),
                  borderRadius: pw.BorderRadius.circular(8)),
              child: pw.Row(
                children: [
                  pw.Text('مبلغ وقدره: ', style: const pw.TextStyle(fontSize: 12)),
                  pw.Text(invoice.amountInWords ?? '',
                      style: pw.TextStyle(font: boldFont, fontSize: 12)),
                  pw.Text(' فقط لا غير', style: const pw.TextStyle(fontSize: 12)),
                ],
              ),
            ),
            pw.SizedBox(height: 8),

            pw.Text('وذلك مقابل: ${invoice.purpose ?? ''}',
                style: const pw.TextStyle(fontSize: 12)),
            pw.SizedBox(height: 4),
            pw.Row(
              children: [
                pw.Text('نقداً  ☐    حوالة  ☐    رقم: ${invoice.referenceNumber ?? ''}',
                    style: const pw.TextStyle(fontSize: 11)),
              ],
            ),
            pw.SizedBox(height: 4),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('العملة: ريال', style: const pw.TextStyle(fontSize: 11)),
                pw.Text('المبلغ: ${invoice.totalAmount.toStringAsFixed(2)} ﷼',
                    style: pw.TextStyle(font: boldFont, fontSize: 13)),
              ],
            ),

            pw.Spacer(),

            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(children: [
                  pw.Text('المستلم', style: const pw.TextStyle(fontSize: 11)),
                  pw.SizedBox(height: 24),
                  pw.Container(width: 80, height: 1, color: PdfColors.black),
                ]),
                pw.Column(children: [
                  pw.Text('التوقيع', style: const pw.TextStyle(fontSize: 11)),
                  pw.SizedBox(height: 24),
                  pw.Container(width: 80, height: 1, color: PdfColors.black),
                ]),
              ],
            ),
          ],
        );
      },
    );
  }

  static PdfColor _getColor(String key) {
    const colors = {
      'blue': PdfColor.fromInt(0xFF1A237E),
      'green': PdfColor.fromInt(0xFF1B5E20),
      'red': PdfColor.fromInt(0xFFAD1457),
      'dark': PdfColor.fromInt(0xFF263238),
      'gold': PdfColor.fromInt(0xFF6D4C41),
    };
    return colors[key] ?? const PdfColor.fromInt(0xFF1A237E);
  }

  static Future<void> printInvoice(Invoice invoice, Project project) async {
    final file = await generateInvoicePdf(invoice, project);
    await Printing.layoutPdf(onLayout: (_) async => file.readAsBytes());
  }
}
