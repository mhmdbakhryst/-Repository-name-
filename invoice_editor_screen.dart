import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/invoice.dart';
import '../models/project.dart';
import '../providers/invoice_provider.dart';
import '../theme/app_theme.dart';
import '../utils/arabic_number_words.dart';
import '../services/pdf_service.dart';
import 'invoice_preview_screen.dart';

class InvoiceEditorScreen extends StatefulWidget {
  final Project project;
  final InvoiceType type;
  final Invoice? invoice;

  const InvoiceEditorScreen({
    super.key,
    required this.project,
    required this.type,
    this.invoice,
  });

  @override
  State<InvoiceEditorScreen> createState() => _InvoiceEditorScreenState();
}

class _InvoiceEditorScreenState extends State<InvoiceEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _clientCtrl;
  late TextEditingController _notesCtrl;
  // For vouchers
  late TextEditingController _receivedFromCtrl;
  late TextEditingController _amountCtrl;
  late TextEditingController _purposeCtrl;
  late TextEditingController _referenceCtrl;

  bool _isCash = true;
  bool _isLoading = false;
  String _invoiceNumber = '0001';
  DateTime _selectedDate = DateTime.now();
  List<InvoiceItem> _items = [];
  String _paymentMethod = 'نقداً';

  bool get _isSaleInvoice => widget.type == InvoiceType.sale;
  bool get _isVoucher => widget.type != InvoiceType.sale;

  double get _total {
    if (_isSaleInvoice) {
      return _items.fold(0, (sum, item) => sum + item.total);
    } else {
      return double.tryParse(_amountCtrl.text) ?? 0;
    }
  }

  String get _totalInWords => ArabicNumberToWords.convert(_total);

  @override
  void initState() {
    super.initState();
    _clientCtrl = TextEditingController(text: widget.invoice?.clientName ?? '');
    _notesCtrl = TextEditingController(text: widget.invoice?.notes ?? '');
    _receivedFromCtrl = TextEditingController(text: widget.invoice?.receivedFrom ?? '');
    _amountCtrl = TextEditingController(
      text: widget.invoice?.totalAmount != null
          ? widget.invoice!.totalAmount.toString()
          : '',
    );
    _purposeCtrl = TextEditingController(text: widget.invoice?.purpose ?? '');
    _referenceCtrl = TextEditingController(text: widget.invoice?.referenceNumber ?? '');
    _items = widget.invoice?.items.toList() ?? [];
    _isCash = widget.invoice?.isCash ?? true;
    _loadNumber();
    if (_isSaleInvoice && _items.isEmpty) _addItem();
  }

  Future<void> _loadNumber() async {
    final num = await context.read<InvoiceProvider>().getNextNumber(
        widget.project.id!, widget.type);
    if (mounted) setState(() => _invoiceNumber = num);
  }

  @override
  void dispose() {
    _clientCtrl.dispose();
    _notesCtrl.dispose();
    _receivedFromCtrl.dispose();
    _amountCtrl.dispose();
    _purposeCtrl.dispose();
    _referenceCtrl.dispose();
    super.dispose();
  }

  void _addItem() {
    setState(() {
      _items.add(InvoiceItem(
        description: '',
        quantity: 1,
        unitPrice: 0,
      ));
    });
  }

  void _removeItem(int index) {
    if (_items.length > 1) {
      setState(() => _items.removeAt(index));
    }
  }

  void _updateItem(int index, {String? description, double? quantity, double? unitPrice}) {
    setState(() {
      _items[index] = _items[index].copyWith(
        description: description,
        quantity: quantity,
        unitPrice: unitPrice,
      );
    });
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _preview() async {
    if (!_formKey.currentState!.validate()) return;
    if (_isSaleInvoice && _items.every((i) => i.description.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أضف على الأقل صنفاً واحداً')),
      );
      return;
    }

    final invoice = Invoice(
      projectId: widget.project.id!,
      type: widget.type,
      number: _invoiceNumber,
      date: _selectedDate,
      clientName: _clientCtrl.text,
      isCash: _isCash,
      items: _isSaleInvoice
          ? _items.where((i) => i.description.isNotEmpty).toList()
          : [],
      totalAmount: _total,
      notes: _notesCtrl.text,
      receivedFrom: _receivedFromCtrl.text,
      amountInWords: _totalInWords,
      paymentMethod: _paymentMethod,
      referenceNumber: _referenceCtrl.text,
      purpose: _purposeCtrl.text,
    );

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => InvoicePreviewScreen(
          invoice: invoice,
          project: widget.project,
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final invoice = Invoice(
      projectId: widget.project.id!,
      type: widget.type,
      number: _invoiceNumber,
      date: _selectedDate,
      clientName: _clientCtrl.text,
      isCash: _isCash,
      items: _isSaleInvoice
          ? _items.where((i) => i.description.isNotEmpty).toList()
          : [],
      totalAmount: _total,
      notes: _notesCtrl.text,
      receivedFrom: _receivedFromCtrl.text,
      amountInWords: _totalInWords,
      paymentMethod: _paymentMethod,
      referenceNumber: _referenceCtrl.text,
      purpose: _purposeCtrl.text,
    );

    await context.read<InvoiceProvider>().addInvoice(invoice);
    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تم حفظ ${widget.type.index == 0 ? "الفاتورة" : "السند"} بنجاح')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_getTitle()),
        actions: [
          TextButton.icon(
            onPressed: _preview,
            icon: const Icon(Icons.visibility, color: Colors.white),
            label: const Text('معاينة', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Header Info Card
            _buildHeaderCard(),
            const SizedBox(height: 16),

            if (_isSaleInvoice) ...[
              _buildItemsSection(),
            ] else ...[
              _buildVoucherSection(),
            ],

            const SizedBox(height: 16),
            // Notes
            TextFormField(
              controller: _notesCtrl,
              decoration: const InputDecoration(
                labelText: 'ملاحظات (اختياري)',
                prefixIcon: Icon(Icons.note_outlined),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 24),

            // Total
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('الإجمالي:',
                          style: TextStyle(color: Colors.white, fontSize: 18)),
                      Text(
                        '${_total.toStringAsFixed(2)} ﷼',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const Divider(color: Colors.white38, height: 16),
                  Text(
                    _totalInWords,
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.9), fontSize: 13),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _preview,
                    icon: const Icon(Icons.visibility_outlined),
                    label: const Text('معاينة وطباعة'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _save,
                    icon: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2),
                          )
                        : const Icon(Icons.save),
                    label: const Text('حفظ'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  String _getTitle() {
    switch (widget.type) {
      case InvoiceType.sale:
        return 'فاتورة بيع جديدة';
      case InvoiceType.receipt:
        return 'سند قبض جديد';
      case InvoiceType.payment:
        return 'سند صرف جديد';
    }
  }

  Widget _buildHeaderCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Number & Date
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('رقم المستند',
                          style: TextStyle(
                              fontSize: 12, color: AppTheme.textSecondary)),
                      Text(
                        _invoiceNumber,
                        style: const TextStyle(
                            fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: _selectDate,
                  icon: const Icon(Icons.calendar_today, size: 16),
                  label: Text(
                      '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Client Name
            TextFormField(
              controller: _clientCtrl,
              decoration: InputDecoration(
                labelText: _isVoucher ? 'المُستلم / المحترم' : 'اسم العميل / المحترم',
                prefixIcon: const Icon(Icons.person_outline),
              ),
              validator: (v) => v == null || v.isEmpty ? 'مطلوب' : null,
            ),
            const SizedBox(height: 16),
            // Cash / Credit
            Row(
              children: [
                const Text('طريقة الدفع: '),
                const SizedBox(width: 8),
                _PaymentToggle(
                  value: _isCash,
                  onChanged: (v) => setState(() => _isCash = v),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('الأصناف',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            TextButton.icon(
              onPressed: _addItem,
              icon: const Icon(Icons.add),
              label: const Text('إضافة صنف'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...List.generate(_items.length, (index) {
          return _ItemRow(
            item: _items[index],
            index: index,
            onUpdate: (desc, qty, price) =>
                _updateItem(index, description: desc, quantity: qty, unitPrice: price),
            onRemove: () => _removeItem(index),
          );
        }),
      ],
    );
  }

  Widget _buildVoucherSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextFormField(
              controller: _receivedFromCtrl,
              decoration: InputDecoration(
                labelText: widget.type == InvoiceType.receipt
                    ? 'استلمت من الأخ'
                    : 'يصرف للأخ',
                prefixIcon: const Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _amountCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'المبلغ (ريال)',
                prefixIcon: Icon(Icons.monetization_on_outlined),
                suffixText: '﷼',
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'أدخل المبلغ';
                if (double.tryParse(v) == null) return 'رقم غير صحيح';
                return null;
              },
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _purposeCtrl,
              decoration: const InputDecoration(
                labelText: 'وذلك مقابل',
                prefixIcon: Icon(Icons.description_outlined),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            // Payment method
            Row(
              children: [
                const Text('عبر: '),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _paymentMethod,
                    items: ['نقداً', 'حوالة', 'تحويل بنكي']
                        .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                        .toList(),
                    onChanged: (v) => setState(() => _paymentMethod = v!),
                    decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 12)),
                  ),
                ),
                if (_paymentMethod != 'نقداً') ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: _referenceCtrl,
                      decoration: const InputDecoration(labelText: 'رقم الحوالة'),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ItemRow extends StatefulWidget {
  final InvoiceItem item;
  final int index;
  final Function(String?, double?, double?) onUpdate;
  final VoidCallback onRemove;

  const _ItemRow({
    required this.item,
    required this.index,
    required this.onUpdate,
    required this.onRemove,
  });

  @override
  State<_ItemRow> createState() => _ItemRowState();
}

class _ItemRowState extends State<_ItemRow> {
  late TextEditingController _descCtrl;
  late TextEditingController _qtyCtrl;
  late TextEditingController _priceCtrl;

  @override
  void initState() {
    super.initState();
    _descCtrl = TextEditingController(
        text: widget.item.description.isEmpty ? '' : widget.item.description);
    _qtyCtrl = TextEditingController(
        text: widget.item.quantity == 1 ? '' : widget.item.quantity.toString());
    _priceCtrl = TextEditingController(
        text: widget.item.unitPrice == 0 ? '' : widget.item.unitPrice.toString());
  }

  @override
  void dispose() {
    _descCtrl.dispose();
    _qtyCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  void _notify() {
    widget.onUpdate(
      _descCtrl.text,
      double.tryParse(_qtyCtrl.text) ?? 1,
      double.tryParse(_priceCtrl.text) ?? 0,
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = (double.tryParse(_qtyCtrl.text) ?? 1) *
        (double.tryParse(_priceCtrl.text) ?? 0);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: AppTheme.primaryColor,
                  child: Text('${widget.index + 1}',
                      style: const TextStyle(color: Colors.white, fontSize: 12)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _descCtrl,
                    decoration: const InputDecoration(
                      hintText: 'اسم الصنف / الوصف',
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                    onChanged: (_) => _notify(),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                  onPressed: widget.onRemove,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const Divider(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _qtyCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'الكمية',
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                    onChanged: (_) {
                      _notify();
                      setState(() {});
                    },
                  ),
                ),
                Container(width: 1, height: 30, color: Colors.grey[300]),
                Expanded(
                  child: TextField(
                    controller: _priceCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'سعر الوحدة',
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 8),
                    ),
                    onChanged: (_) {
                      _notify();
                      setState(() {});
                    },
                  ),
                ),
                Container(width: 1, height: 30, color: Colors.grey[300]),
                Expanded(
                  child: Text(
                    '${total.toStringAsFixed(2)} ﷼',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentToggle extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const _PaymentToggle({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _Chip(label: 'نقداً', selected: value, onTap: () => onChanged(true)),
        const SizedBox(width: 8),
        _Chip(label: 'آجل', selected: !value, onTap: () => onChanged(false)),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _Chip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.primaryColor),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : AppTheme.primaryColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
