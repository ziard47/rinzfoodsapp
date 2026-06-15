import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import '../models/order.dart';
import '../services/receipt_service.dart';
import '../theme/food_theme.dart';

class ReceiptDialog extends StatefulWidget {
  final Order order;

  const ReceiptDialog({super.key, required this.order});

  @override
  State<ReceiptDialog> createState() => _ReceiptDialogState();
}

class _ReceiptDialogState extends State<ReceiptDialog> {
  final TextEditingController _customPhoneController = TextEditingController();
  final _phoneFormKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    // Pre-fill customer phone if available
    if (widget.order.customerPhone != null) {
      _customPhoneController.text = widget.order.customerPhone!;
    }
  }

  @override
  void dispose() {
    _customPhoneController.dispose();
    super.dispose();
  }

  Future<void> _sendSMS() async {
    final phone = _customPhoneController.text.trim();
    if (phone.length != 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid 10-digit phone number.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final textReceipt = ReceiptService.generateTextReceipt(widget.order);
    final Uri smsUri = Uri(
      scheme: 'sms',
      path: phone,
      queryParameters: <String, String>{
        'body': textReceipt,
      },
    );

    bool launched = false;
    try {
      launched = await launchUrl(smsUri);
    } catch (e) {
      debugPrint("SMS launch error: $e");
    }

    if (!launched) {
      // Fallback: copy to clipboard
      await Clipboard.setData(ClipboardData(text: textReceipt));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not launch SMS app. Text receipt copied to clipboard!'),
          backgroundColor: Colors.orangeAccent,
        ),
      );
    }
  }

  Future<void> _sendWhatsAppText() async {
    final phone = _customPhoneController.text.trim();
    if (phone.length != 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid 10-digit phone number.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final textReceipt = ReceiptService.generateTextReceipt(widget.order);
    // Format number to international format for WhatsApp (Sri Lanka +94)
    final formattedPhone = phone.startsWith('0') ? '94${phone.substring(1)}' : '94$phone';
    
    final Uri waUri = Uri.parse(
      'https://wa.me/$formattedPhone?text=${Uri.encodeComponent(textReceipt)}',
    );

    bool launched = false;
    try {
      launched = await launchUrl(waUri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint("WhatsApp launch error: $e");
    }

    if (!launched) {
      await Clipboard.setData(ClipboardData(text: textReceipt));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not launch WhatsApp. Text receipt copied to clipboard!'),
          backgroundColor: Colors.orangeAccent,
        ),
      );
    }
  }

  Future<void> _sharePDFWhatsApp() async {
    try {
      final pdfBytes = await ReceiptService.generatePdfReceipt(widget.order);
      final orderId = (widget.order.id != null && widget.order.id!.length > 8)
          ? widget.order.id!.substring(0, 8)
          : (widget.order.id ?? 'order');
      
      // Native Share Sheet: triggers choice to share directly to WhatsApp or save
      await Printing.sharePdf(
        bytes: pdfBytes,
        filename: 'receipt-$orderId.pdf',
        subject: 'Rinz Foods Order #$orderId Receipt',
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to share PDF: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Future<void> _printDownloadPDF() async {
    try {
      final pdfBytes = await ReceiptService.generatePdfReceipt(widget.order);
      final orderId = (widget.order.id != null && widget.order.id!.length > 8)
          ? widget.order.id!.substring(0, 8)
          : (widget.order.id ?? 'order');
      
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdfBytes,
        name: 'receipt-$orderId.pdf',
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Printing/Downloading failed: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
    final formattedDate = dateFormat.format(widget.order.createdAt);
    final cleanId = widget.order.id?.toUpperCase() ?? 'PENDING';

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 450),
          decoration: BoxDecoration(
            color: FoodTheme.surfaceColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: FoodTheme.cardColor),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.5),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header title bar
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 12, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Customer Receipt',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: FoodTheme.textPrimary,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: FoodTheme.textSecondary),
                      onPressed: () => Navigator.pop(context),
                      tooltip: 'Close',
                    ),
                  ],
                ),
              ),
              const Divider(color: FoodTheme.cardColor, height: 1),
              
              // Scrollable Paper Receipt Mockup
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: DefaultTextStyle(
                      style: const TextStyle(color: Colors.black, fontSize: 13),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Brand branding
                          const Center(
                            child: Text(
                              'RINZ FOODS',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ),
                          const Center(
                            child: Text(
                              'Sleek POS Dispatch System',
                              style: TextStyle(fontSize: 10, color: Colors.grey),
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            '----------------------------------------------',
                            style: TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(height: 4),
                          
                          // Metadata
                          Text(
                            'Order ID: #$cleanId',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          Text('Date: $formattedDate', style: const TextStyle(fontSize: 11, color: Colors.black)),
                          if (widget.order.customerName != null)
                            Text('Customer: ${widget.order.customerName}', style: const TextStyle(fontSize: 11, color: Colors.black)),
                          if (widget.order.customerPhone != null)
                            Text('Phone: ${widget.order.customerPhone}', style: const TextStyle(fontSize: 11, color: Colors.black)),
                          
                          const SizedBox(height: 4),
                          const Text(
                            '----------------------------------------------',
                            style: TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(height: 8),

                          // Items List header
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: const [
                              Expanded(
                                flex: 3,
                                child: Text(
                                  'Item Description',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.black),
                                ),
                              ),
                              Expanded(
                                flex: 1,
                                child: Text(
                                  'Qty',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.black),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  'Total (Rs.)',
                                  textAlign: TextAlign.right,
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.black),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          const Divider(color: Colors.grey, thickness: 0.5),
                          const SizedBox(height: 4),

                          // Items rows
                          ...widget.order.items.map((item) {
                            final total = item.price * item.quantity;
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.name,
                                          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black, fontSize: 11),
                                        ),
                                        Text(
                                          '(${item.portion}) @ Rs. ${item.price.toStringAsFixed(2)}',
                                          style: const TextStyle(fontSize: 9, color: Colors.grey),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    flex: 1,
                                    child: Text(
                                      '${item.quantity}',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(color: Colors.black, fontSize: 11),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      total.toStringAsFixed(2),
                                      textAlign: TextAlign.right,
                                      style: const TextStyle(color: Colors.black, fontSize: 11),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                          
                          const SizedBox(height: 8),
                          const Text(
                            '----------------------------------------------',
                            style: TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(height: 4),

                          // Subtotal & discount
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Subtotal:', style: TextStyle(fontSize: 11, color: Colors.black)),
                              Text(widget.order.subtotal.toStringAsFixed(2), style: const TextStyle(fontSize: 11, color: Colors.black)),
                            ],
                          ),
                          if (widget.order.discount > 0) ...[
                            const SizedBox(height: 2),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Discount:', style: TextStyle(fontSize: 11, color: Colors.black)),
                                Text('-${widget.order.discount.toStringAsFixed(2)}', style: const TextStyle(fontSize: 11, color: Colors.black)),
                              ],
                            ),
                          ],
                          if (widget.order.deliveryCharge > 0) ...[
                            const SizedBox(height: 2),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Delivery Charge:', style: TextStyle(fontSize: 11, color: Colors.black)),
                                Text('+${widget.order.deliveryCharge.toStringAsFixed(2)}', style: const TextStyle(fontSize: 11, color: Colors.black)),
                              ],
                            ),
                          ],
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'TOTAL BILL:',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.black),
                              ),
                              Text(
                                'Rs. ${widget.order.total.toStringAsFixed(2)}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.black),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            '----------------------------------------------',
                            style: TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(height: 6),

                          // Footer Info
                          const Center(
                            child: Text(
                              'Thank you for dining with us!',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.black),
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Center(
                            child: Text(
                              'Developed by Mohomed Ziard | Voltrex Digital',
                              style: TextStyle(fontSize: 8, color: Colors.grey),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              
              const Divider(color: FoodTheme.cardColor, height: 1),
              
              // Sharing and print options area
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _phoneFormKey,
                  child: Column(
                    children: [
                      // Customer phone input for sending text/PDF dynamically
                      TextFormField(
                        controller: _customPhoneController,
                        decoration: const InputDecoration(
                          labelText: 'Send to Phone Number',
                          hintText: 'e.g. 0771234567',
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        keyboardType: TextInputType.phone,
                        maxLength: 10,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Enter phone number to send';
                          }
                          if (val.trim().length != 10) {
                            return 'Phone number must be exactly 10 digits';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      
                      // Action buttons grid
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _printDownloadPDF,
                              icon: const Icon(Icons.print, size: 16),
                              label: const Text('Print / PDF'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: FoodTheme.primaryColor,
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _sharePDFWhatsApp,
                              icon: const Icon(Icons.share, size: 16),
                              label: const Text('WhatsApp PDF'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.teal,
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _sendSMS,
                              icon: const Icon(Icons.sms, size: 16),
                              label: const Text('Send SMS'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: FoodTheme.secondaryColor,
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _sendWhatsAppText,
                              icon: const Icon(Icons.chat_bubble, size: 16),
                              label: const Text('WhatsApp Text'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
