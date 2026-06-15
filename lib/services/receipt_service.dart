import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/order.dart';

class ReceiptService {
  /// Generates a clean text-based receipt suitable for SMS or plaintext WhatsApp messages.
  static String generateTextReceipt(Order order) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
    final formattedDate = dateFormat.format(order.createdAt);
    final buffer = StringBuffer();

    final displayId = (order.id != null && order.id!.length > 8)
        ? order.id!.substring(0, 8)
        : (order.id ?? 'N/A');

    buffer.writeln('=== RINZ FOODS ===');
    buffer.writeln('Order ID: $displayId');
    buffer.writeln('Date: $formattedDate');
    if (order.customerName != null) {
      buffer.writeln('Customer: ${order.customerName}');
    }
    if (order.customerPhone != null) {
      buffer.writeln('Phone: ${order.customerPhone}');
    }
    buffer.writeln('--------------------------------');

    for (final item in order.items) {
      final itemTotal = item.price * item.quantity;
      buffer.writeln('${item.quantity}x ${item.name} (${item.portion})');
      buffer.writeln(
        '   @ Rs. ${item.price.toStringAsFixed(2)} = Rs. ${itemTotal.toStringAsFixed(2)}',
      );
    }

    buffer.writeln('--------------------------------');
    buffer.writeln('Subtotal: Rs. ${order.subtotal.toStringAsFixed(2)}');
    if (order.discount > 0) {
      buffer.writeln('Discount: -Rs. ${order.discount.toStringAsFixed(2)}');
    }
    if (order.deliveryCharge > 0) {
      buffer.writeln('Delivery Charge: +Rs. ${order.deliveryCharge.toStringAsFixed(2)}');
    }
    buffer.writeln('Total Bill: Rs. ${order.total.toStringAsFixed(2)}');
    buffer.writeln('--------------------------------');
    buffer.writeln('Thank you for dining with us!');
    buffer.writeln('Developed by Mohomed Ziard | Voltrex Digital');

    return buffer.toString();
  }

  /// Generates a beautiful PDF byte array formatted as a classic restaurant roll receipt.
  static Future<Uint8List> generatePdfReceipt(Order order) async {
    final pdf = pw.Document(title: 'Rinz Foods Receipt', author: 'Rinz Foods');

    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
    final formattedDate = dateFormat.format(order.createdAt);

    pdf.addPage(
      pw.Page(
        pageFormat: const PdfPageFormat(
          80 * PdfPageFormat.mm,
          double.infinity,
          marginAll: 4 * PdfPageFormat.mm,
        ),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              // Header / Restaurant Name
              pw.Center(
                child: pw.Text(
                  'RINZ FOODS',
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.Center(
                child: pw.Text(
                  'Order Management POS System',
                  style: pw.TextStyle(fontSize: 8, color: PdfColors.grey),
                ),
              ),
              pw.SizedBox(height: 6),
              pw.Divider(thickness: 1, borderStyle: pw.BorderStyle.dashed),
              pw.SizedBox(height: 4),

              // Metadata Info
              pw.Text(
                'Order ID: #${order.id?.toUpperCase() ?? 'PENDING'}',
                style: pw.TextStyle(
                  fontSize: 8,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Text(
                'Date: $formattedDate',
                style: const pw.TextStyle(fontSize: 8),
              ),
              if (order.customerName != null)
                pw.Text(
                  'Customer: ${order.customerName}',
                  style: const pw.TextStyle(fontSize: 8),
                ),
              if (order.customerPhone != null)
                pw.Text(
                  'Phone: ${order.customerPhone}',
                  style: const pw.TextStyle(fontSize: 8),
                ),

              pw.SizedBox(height: 6),
              pw.Divider(thickness: 1, borderStyle: pw.BorderStyle.dashed),
              pw.SizedBox(height: 4),

              // Table header
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Expanded(
                    flex: 3,
                    child: pw.Text(
                      'Item Description',
                      style: pw.TextStyle(
                        fontSize: 8,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
                  pw.Expanded(
                    flex: 1,
                    child: pw.Text(
                      'Qty',
                      textAlign: pw.TextAlign.center,
                      style: pw.TextStyle(
                        fontSize: 8,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
                  pw.Expanded(
                    flex: 2,
                    child: pw.Text(
                      'Total (Rs.)',
                      textAlign: pw.TextAlign.right,
                      style: pw.TextStyle(
                        fontSize: 8,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 4),
              pw.Divider(thickness: 0.5),
              pw.SizedBox(height: 4),

              // Items rows
              ...order.items.map((item) {
                final total = item.price * item.quantity;
                return pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(vertical: 2),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Expanded(
                        flex: 3,
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              item.name,
                              style: pw.TextStyle(
                                fontSize: 8,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                            pw.Text(
                              '(${item.portion}) @ Rs. ${item.price.toStringAsFixed(2)}',
                              style: pw.TextStyle(
                                fontSize: 7,
                                color: PdfColors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      pw.Expanded(
                        flex: 1,
                        child: pw.Text(
                          '${item.quantity}',
                          textAlign: pw.TextAlign.center,
                          style: const pw.TextStyle(fontSize: 8),
                        ),
                      ),
                      pw.Expanded(
                        flex: 2,
                        child: pw.Text(
                          total.toStringAsFixed(2),
                          textAlign: pw.TextAlign.right,
                          style: const pw.TextStyle(fontSize: 8),
                        ),
                      ),
                    ],
                  ),
                );
              }),

              pw.SizedBox(height: 6),
              pw.Divider(thickness: 1, borderStyle: pw.BorderStyle.dashed),
              pw.SizedBox(height: 4),

              // Subtotal, Discount & Total section
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Subtotal:', style: const pw.TextStyle(fontSize: 8)),
                  pw.Text(
                    order.subtotal.toStringAsFixed(2),
                    style: const pw.TextStyle(fontSize: 8),
                  ),
                ],
              ),
              if (order.discount > 0) ...[
                pw.SizedBox(height: 2),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'Discount:',
                      style: const pw.TextStyle(fontSize: 8),
                    ),
                    pw.Text(
                      '-${order.discount.toStringAsFixed(2)}',
                      style: const pw.TextStyle(fontSize: 8),
                    ),
                  ],
                ),
              ],
              if (order.deliveryCharge > 0) ...[
                pw.SizedBox(height: 2),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'Delivery Charge:',
                      style: const pw.TextStyle(fontSize: 8),
                    ),
                    pw.Text(
                      '+${order.deliveryCharge.toStringAsFixed(2)}',
                      style: const pw.TextStyle(fontSize: 8),
                    ),
                  ],
                ),
              ],
              pw.SizedBox(height: 4),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'TOTAL BILL:',
                    style: pw.TextStyle(
                      fontSize: 9,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    'Rs. ${order.total.toStringAsFixed(2)}',
                    style: pw.TextStyle(
                      fontSize: 9,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ],
              ),

              pw.SizedBox(height: 10),
              pw.Divider(thickness: 1, borderStyle: pw.BorderStyle.dashed),
              pw.SizedBox(height: 6),

              // Footer Credit
              pw.Center(
                child: pw.Text(
                  'Thank you for dining with us!',
                  style: pw.TextStyle(
                    fontSize: 8,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 2),
              pw.Center(
                child: pw.Text(
                  'Developed by Mohomed Ziard | Voltrex Digital',
                  style: pw.TextStyle(fontSize: 6, color: PdfColors.grey),
                ),
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }
}
