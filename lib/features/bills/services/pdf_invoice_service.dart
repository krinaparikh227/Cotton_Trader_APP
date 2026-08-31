import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/currency_formatter.dart';

class PdfInvoiceService {
  static Future<Uint8List> generateInvoicePdf({
    required Invoice invoice,
    required List<InvoiceItem> items,
    required Party party,
    required Business? business,
  }) async {
    final pdf = pw.Document();

    final primaryColor = PdfColor.fromHex('#FFB300'); // Amber 600

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            _buildHeader(business, primaryColor),
            pw.SizedBox(height: 20),
            _buildTitleAndInvoiceInfo(invoice, party, primaryColor),
            pw.SizedBox(height: 20),
            _buildItemsTable(items, primaryColor),
            pw.SizedBox(height: 20),
            _buildTotalsSection(invoice, primaryColor),
            pw.SizedBox(height: 40),
            _buildFooterAndSignatory(business),
          ];
        },
      ),
    );

    return pdf.save();
  }

  static pw.Widget _buildHeader(Business? business, PdfColor primaryColor) {
    if (business == null) {
      return pw.Text('COTTON TRADER', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: primaryColor));
    }

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(business.name, style: pw.TextStyle(fontSize: 28, fontWeight: pw.FontWeight.bold, color: primaryColor)),
        pw.SizedBox(height: 4),
        if (business.address != null) pw.Text(business.address!),
        pw.SizedBox(height: 4),
        pw.Row(
          children: [
            if (business.gstin != null) pw.Text('GSTIN: ${business.gstin}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            if (business.gstin != null && business.phone != null) pw.SizedBox(width: 20),
            if (business.phone != null) pw.Text('Phone: ${business.phone}'),
          ]
        ),
      ],
    );
  }

  static pw.Widget _buildTitleAndInvoiceInfo(Invoice invoice, Party party, PdfColor primaryColor) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Expanded(
          flex: 1,
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('Billed To:', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: primaryColor)),
              pw.SizedBox(height: 8),
              pw.Text(party.name, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
              if (party.address != null) ...[
                pw.SizedBox(height: 4),
                pw.Text(party.address!),
              ],
              pw.SizedBox(height: 4),
              if (party.gstin != null) pw.Text('GSTIN: ${party.gstin}'),
            ],
          ),
        ),
        pw.Expanded(
          flex: 1,
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text(
                invoice.invoiceType == 'sale' ? 'TAX INVOICE' : 'PURCHASE INVOICE',
                style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: primaryColor),
              ),
              pw.SizedBox(height: 8),
              _buildInvoiceInfoRow('Invoice No:', invoice.invoiceNo),
              _buildInvoiceInfoRow('Date:', DateFormat('dd MMM yyyy').format(invoice.invoiceDate)),
            ],
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildInvoiceInfoRow(String label, String value) {
    return pw.Row(
      mainAxisSize: pw.MainAxisSize.min,
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(label, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(width: 8),
        pw.Text(value),
      ],
    );
  }

  static pw.Widget _buildItemsTable(List<InvoiceItem> items, PdfColor primaryColor) {
    final headers = [
      'S.No',
      'Description',
      'HSN',
      'Bales',
      'Qty',
      'Unit',
      'Rate',
      'Amount'
    ];

    final data = List<List<String>>.generate(
      items.length,
      (index) {
        final item = items[index];
        return [
          '${index + 1}',
          item.commodity,
          item.hsnCode,
          item.bales > 0 ? item.bales.toString() : '-',
          item.quantity.toStringAsFixed(2),
          item.unit,
          item.rate.toStringAsFixed(2),
          item.amount.toStringAsFixed(2),
        ];
      },
    );

    return pw.TableHelper.fromTextArray(
      headers: headers,
      data: data,
      border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
      headerDecoration: pw.BoxDecoration(color: primaryColor),
      cellHeight: 30,
      cellAlignments: {
        0: pw.Alignment.center,
        1: pw.Alignment.centerLeft,
        2: pw.Alignment.center,
        3: pw.Alignment.center,
        4: pw.Alignment.centerRight,
        5: pw.Alignment.center,
        6: pw.Alignment.centerRight,
        7: pw.Alignment.centerRight,
      },
    );
  }

  static pw.Widget _buildTotalsSection(Invoice invoice, PdfColor primaryColor) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          flex: 2,
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('Amount in words:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 4),
              pw.Text(
                'Rupees ${CurrencyFormatter.numberToWords(invoice.totalAmount)} Only',
                style: pw.TextStyle(fontStyle: pw.FontStyle.italic),
              ),
              if (invoice.notes != null && invoice.notes!.isNotEmpty) ...[
                pw.SizedBox(height: 20),
                pw.Text('Notes:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 4),
                pw.Text(invoice.notes!),
              ],
            ],
          ),
        ),
        pw.SizedBox(width: 20),
        pw.Expanded(
          flex: 1,
          child: pw.Container(
            padding: const pw.EdgeInsets.all(8),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey400, width: 0.5),
            ),
            child: pw.Column(
              children: [
                _buildTotalRow('Taxable Amount', invoice.taxableAmount),
                if (invoice.cgstAmount > 0)
                  _buildTotalRow('CGST (${invoice.cgstRate}%)', invoice.cgstAmount),
                if (invoice.sgstAmount > 0)
                  _buildTotalRow('SGST (${invoice.sgstRate}%)', invoice.sgstAmount),
                if (invoice.igstAmount > 0)
                  _buildTotalRow('IGST (${invoice.igstRate}%)', invoice.igstAmount),
                pw.Divider(color: PdfColors.grey400, thickness: 0.5),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Total', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
                    pw.Text(invoice.totalAmount.toStringAsFixed(2), style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildTotalRow(String label, double amount) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label),
          pw.Text(amount.toStringAsFixed(2)),
        ],
      ),
    );
  }

  static pw.Widget _buildFooterAndSignatory(Business? business) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.end,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            pw.Text('For ${business?.name ?? "Business"}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 40),
            pw.Text('Authorized Signatory'),
          ],
        ),
      ],
    );
  }
}
