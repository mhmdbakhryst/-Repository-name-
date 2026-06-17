enum InvoiceType { sale, receipt, payment }

class InvoiceItem {
  final int? id;
  final int? invoiceId;
  final String description;
  final double quantity;
  final double unitPrice;
  final double total;

  InvoiceItem({
    this.id,
    this.invoiceId,
    required this.description,
    required this.quantity,
    required this.unitPrice,
  }) : total = quantity * unitPrice;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'invoice_id': invoiceId,
      'description': description,
      'quantity': quantity,
      'unit_price': unitPrice,
      'total': total,
    };
  }

  factory InvoiceItem.fromMap(Map<String, dynamic> map) {
    return InvoiceItem(
      id: map['id'],
      invoiceId: map['invoice_id'],
      description: map['description'],
      quantity: map['quantity'].toDouble(),
      unitPrice: map['unit_price'].toDouble(),
    );
  }

  InvoiceItem copyWith({
    int? id,
    int? invoiceId,
    String? description,
    double? quantity,
    double? unitPrice,
  }) {
    return InvoiceItem(
      id: id ?? this.id,
      invoiceId: invoiceId ?? this.invoiceId,
      description: description ?? this.description,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
    );
  }
}

class Invoice {
  final int? id;
  final int projectId;
  final InvoiceType type;
  final String number;
  final DateTime date;
  final String clientName;
  final bool isCash; // نقداً أم آجل
  final List<InvoiceItem> items;
  final double totalAmount;
  final String? notes;
  // For receipt/payment vouchers
  final String? receivedFrom;
  final String? amountInWords;
  final String? paymentMethod;
  final String? referenceNumber;
  final String? purpose;

  Invoice({
    this.id,
    required this.projectId,
    required this.type,
    required this.number,
    required this.date,
    required this.clientName,
    required this.isCash,
    required this.items,
    required this.totalAmount,
    this.notes,
    this.receivedFrom,
    this.amountInWords,
    this.paymentMethod,
    this.referenceNumber,
    this.purpose,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'project_id': projectId,
      'type': type.index,
      'number': number,
      'date': date.toIso8601String(),
      'client_name': clientName,
      'is_cash': isCash ? 1 : 0,
      'total_amount': totalAmount,
      'notes': notes,
      'received_from': receivedFrom,
      'amount_in_words': amountInWords,
      'payment_method': paymentMethod,
      'reference_number': referenceNumber,
      'purpose': purpose,
    };
  }

  factory Invoice.fromMap(Map<String, dynamic> map, List<InvoiceItem> items) {
    return Invoice(
      id: map['id'],
      projectId: map['project_id'],
      type: InvoiceType.values[map['type']],
      number: map['number'],
      date: DateTime.parse(map['date']),
      clientName: map['client_name'],
      isCash: map['is_cash'] == 1,
      items: items,
      totalAmount: map['total_amount'].toDouble(),
      notes: map['notes'],
      receivedFrom: map['received_from'],
      amountInWords: map['amount_in_words'],
      paymentMethod: map['payment_method'],
      referenceNumber: map['reference_number'],
      purpose: map['purpose'],
    );
  }

  String get typeArabic {
    switch (type) {
      case InvoiceType.sale:
        return 'فاتورة بيع';
      case InvoiceType.receipt:
        return 'سند قبض';
      case InvoiceType.payment:
        return 'سند صرف';
    }
  }
}
