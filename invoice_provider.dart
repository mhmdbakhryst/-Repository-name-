import 'package:flutter/material.dart';
import '../models/invoice.dart';
import '../services/database_service.dart';

class InvoiceProvider extends ChangeNotifier {
  List<Invoice> _invoices = [];
  bool _isLoading = false;

  List<Invoice> get invoices => _invoices;
  bool get isLoading => _isLoading;

  List<Invoice> get saleInvoices =>
      _invoices.where((i) => i.type == InvoiceType.sale).toList();
  List<Invoice> get receiptVouchers =>
      _invoices.where((i) => i.type == InvoiceType.receipt).toList();
  List<Invoice> get paymentVouchers =>
      _invoices.where((i) => i.type == InvoiceType.payment).toList();

  Future<void> loadInvoices(int projectId) async {
    _isLoading = true;
    notifyListeners();
    _invoices = await DatabaseService.instance.getInvoicesByProject(projectId);
    _isLoading = false;
    notifyListeners();
  }

  Future<int> addInvoice(Invoice invoice) async {
    final id = await DatabaseService.instance.insertInvoice(invoice);
    await loadInvoices(invoice.projectId);
    return id;
  }

  Future<void> deleteInvoice(int id, int projectId) async {
    await DatabaseService.instance.deleteInvoice(id);
    await loadInvoices(projectId);
  }

  Future<String> getNextNumber(int projectId, InvoiceType type) async {
    return DatabaseService.instance.getNextInvoiceNumber(projectId, type);
  }

  Future<Map<String, dynamic>> getStats(int projectId) async {
    return DatabaseService.instance.getProjectStats(projectId);
  }
}
