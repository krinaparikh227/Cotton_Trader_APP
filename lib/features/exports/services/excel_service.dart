/// GST Excel export service using the `excel` package.
import 'dart:io';

import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';

import '../../../core/database/app_database.dart';

/// Service to export GST data to Excel (.xlsx).
class GstExcelService {
  /// Exports all invoices to a GST-formatted Excel file and opens share dialog.
  static Future<void> exportGstData(List<Invoice> invoices) async {
    final excel = Excel.createExcel();
    final sheet = excel['GST Report'];

    // Remove the default 'Sheet1'
    excel.delete('Sheet1');

    // Header row
    final headers = [
      'Invoice No',
      'Date',
      'Type',
      'Party ID',
      'Taxable Amount',
      'CGST Rate %',
      'CGST Amount',
      'SGST Rate %',
      'SGST Amount',
      'IGST Rate %',
      'IGST Amount',
      'Total Amount',
      'Payment Status',
    ];

    for (var i = 0; i < headers.length; i++) {
      final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0));
      cell.value = TextCellValue(headers[i]);
      cell.cellStyle = CellStyle(
        bold: true,
        backgroundColorHex: ExcelColor.fromHexString('#4472C4'),
        fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
      );
    }

    // Data rows
    final dateFormat = DateFormat('dd/MM/yyyy');
    for (var row = 0; row < invoices.length; row++) {
      final inv = invoices[row];
      final rowIdx = row + 1;

      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIdx))
          .value = TextCellValue(inv.invoiceNo);
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: rowIdx))
          .value = TextCellValue(dateFormat.format(inv.invoiceDate));
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: rowIdx))
          .value = TextCellValue(inv.invoiceType.toUpperCase());
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: rowIdx))
          .value = TextCellValue(inv.partyId);
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: rowIdx))
          .value = DoubleCellValue(inv.taxableAmount);
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 5, rowIndex: rowIdx))
          .value = DoubleCellValue(inv.cgstRate);
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 6, rowIndex: rowIdx))
          .value = DoubleCellValue(inv.cgstAmount);
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 7, rowIndex: rowIdx))
          .value = DoubleCellValue(inv.sgstRate);
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 8, rowIndex: rowIdx))
          .value = DoubleCellValue(inv.sgstAmount);
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 9, rowIndex: rowIdx))
          .value = DoubleCellValue(inv.igstRate);
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 10, rowIndex: rowIdx))
          .value = DoubleCellValue(inv.igstAmount);
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 11, rowIndex: rowIdx))
          .value = DoubleCellValue(inv.totalAmount);
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 12, rowIndex: rowIdx))
          .value = TextCellValue(inv.paymentStatus.toUpperCase());
    }

    // Totals row
    final totalRow = invoices.length + 1;
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: totalRow))
        .value = TextCellValue('TOTAL');

    double totalTaxable = 0, totalCgst = 0, totalSgst = 0, totalIgst = 0, totalAmount = 0;
    for (final inv in invoices) {
      totalTaxable += inv.taxableAmount;
      totalCgst += inv.cgstAmount;
      totalSgst += inv.sgstAmount;
      totalIgst += inv.igstAmount;
      totalAmount += inv.totalAmount;
    }

    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: totalRow))
        .value = DoubleCellValue(totalTaxable);
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 6, rowIndex: totalRow))
        .value = DoubleCellValue(totalCgst);
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 8, rowIndex: totalRow))
        .value = DoubleCellValue(totalSgst);
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 10, rowIndex: totalRow))
        .value = DoubleCellValue(totalIgst);
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 11, rowIndex: totalRow))
        .value = DoubleCellValue(totalAmount);

    // Set column widths
    sheet.setColumnWidth(0, 18); // Invoice No
    sheet.setColumnWidth(1, 14); // Date
    sheet.setColumnWidth(4, 16); // Taxable
    sheet.setColumnWidth(11, 16); // Total

    // Save file
    final dir = await getApplicationDocumentsDirectory();
    final fileName = 'GST_Report_${DateFormat('yyyyMMdd').format(DateTime.now())}.xlsx';
    final filePath = '${dir.path}/$fileName';
    final fileBytes = excel.save();

    if (fileBytes != null) {
      final file = File(filePath);
      await file.writeAsBytes(fileBytes);

      // Share the file
      await Share.shareXFiles([XFile(filePath)], subject: 'GST Report');
    }
  }
}
