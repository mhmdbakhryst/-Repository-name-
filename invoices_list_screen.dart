import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/invoice.dart';
import '../models/project.dart';
import '../providers/invoice_provider.dart';
import '../theme/app_theme.dart';
import 'invoice_preview_screen.dart';

class InvoicesListScreen extends StatefulWidget {
  final Project project;
  final InvoiceType type;

  const InvoicesListScreen({
    super.key,
    required this.project,
    required this.type,
  });

  @override
  State<InvoicesListScreen> createState() => _InvoicesListScreenState();
}

class _InvoicesListScreenState extends State<InvoicesListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InvoiceProvider>().loadInvoices(widget.project.id!);
    });
  }

  String get _title {
    switch (widget.type) {
      case InvoiceType.sale:
        return 'فواتير البيع';
      case InvoiceType.receipt:
        return 'سندات القبض';
      case InvoiceType.payment:
        return 'سندات الصرف';
    }
  }

  Color get _typeColor {
    switch (widget.type) {
      case InvoiceType.sale:
        return AppTheme.primaryColor;
      case InvoiceType.receipt:
        return AppTheme.successColor;
      case InvoiceType.payment:
        return AppTheme.errorColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_title)),
      body: Consumer<InvoiceProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final invoices = provider.invoices
              .where((i) => i.type == widget.type)
              .toList();

          if (invoices.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.receipt_long_outlined,
                      size: 80, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  Text(
                    'لا توجد ${_title} بعد',
                    style: TextStyle(
                        fontSize: 18, color: Colors.grey[500]),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: invoices.length,
            itemBuilder: (context, index) {
              final invoice = invoices[index];
              return _InvoiceTile(
                invoice: invoice,
                project: widget.project,
                color: _typeColor,
                onDelete: () => _confirmDelete(invoice),
              );
            },
          );
        },
      ),
    );
  }

  void _confirmDelete(Invoice invoice) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف المستند'),
        content: Text('هل تريد حذف ${invoice.typeArabic} رقم ${invoice.number}؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(ctx);
              context.read<InvoiceProvider>().deleteInvoice(
                  invoice.id!, widget.project.id!);
            },
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }
}

class _InvoiceTile extends StatelessWidget {
  final Invoice invoice;
  final Project project;
  final Color color;
  final VoidCallback onDelete;

  const _InvoiceTile({
    required this.invoice,
    required this.project,
    required this.color,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => InvoicePreviewScreen(
              invoice: invoice,
              project: project,
            ),
          ),
        ),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              '#${invoice.number}',
              style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 12),
            ),
          ),
        ),
        title: Text(
          invoice.clientName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Row(
          children: [
            Text(
              '${invoice.date.day}/${invoice.date.month}/${invoice.date.year}',
              style: const TextStyle(fontSize: 12),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: invoice.isCash
                    ? AppTheme.successColor.withOpacity(0.1)
                    : AppTheme.warningColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                invoice.isCash ? 'نقداً' : 'آجل',
                style: TextStyle(
                  fontSize: 10,
                  color: invoice.isCash
                      ? AppTheme.successColor
                      : AppTheme.warningColor,
                ),
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${invoice.totalAmount.toStringAsFixed(0)} ﷼',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
              onPressed: onDelete,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
      ),
    );
  }
}
