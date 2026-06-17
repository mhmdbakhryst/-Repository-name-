import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/project.dart';
import '../models/invoice.dart';
import '../providers/invoice_provider.dart';
import '../theme/app_theme.dart';
import 'invoice_editor_screen.dart';
import 'invoices_list_screen.dart';
import 'dart:io';

class ProjectDashboardScreen extends StatefulWidget {
  final Project project;
  const ProjectDashboardScreen({super.key, required this.project});

  @override
  State<ProjectDashboardScreen> createState() => _ProjectDashboardScreenState();
}

class _ProjectDashboardScreenState extends State<ProjectDashboardScreen> {
  Map<String, dynamic>? _stats;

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

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final provider = context.read<InvoiceProvider>();
    await provider.loadInvoices(widget.project.id!);
    final stats = await provider.getStats(widget.project.id!);
    if (mounted) setState(() => _stats = stats);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: NestedScrollView(
        headerSliverBuilder: (ctx, inner) => [
          SliverAppBar(
            expandedHeight: 200,
            floating: false,
            pinned: true,
            backgroundColor: _primaryColor,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(widget.project.name,
                  style: const TextStyle(color: Colors.white)),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [_primaryColor, _primaryColor.withOpacity(0.7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: widget.project.logoPath != null
                      ? Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.file(
                              File(widget.project.logoPath!),
                              fit: BoxFit.cover,
                            ),
                          ),
                        )
                      : Icon(Icons.store, size: 80, color: Colors.white.withOpacity(0.6)),
                ),
              ),
            ),
          ),
        ],
        body: RefreshIndicator(
          onRefresh: _loadData,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Stats Cards
              if (_stats != null) ...[
                Row(
                  children: [
                    _StatCard(
                      label: 'إجمالي المبيعات',
                      value: '${(_stats!['total_sales'] as num).toStringAsFixed(0)} ﷼',
                      icon: Icons.trending_up,
                      color: AppTheme.successColor,
                    ),
                    const SizedBox(width: 12),
                    _StatCard(
                      label: 'عدد الفواتير',
                      value: '${_stats!['invoice_count']}',
                      icon: Icons.receipt_long,
                      color: AppTheme.accentColor,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],

              // Quick Actions
              const Text('إصدار مستند جديد',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Row(
                children: [
                  _ActionCard(
                    label: 'فاتورة بيع',
                    icon: Icons.receipt_long,
                    color: _primaryColor,
                    onTap: () => _openEditor(InvoiceType.sale),
                  ),
                  const SizedBox(width: 8),
                  _ActionCard(
                    label: 'سند قبض',
                    icon: Icons.arrow_downward,
                    color: AppTheme.successColor,
                    onTap: () => _openEditor(InvoiceType.receipt),
                  ),
                  const SizedBox(width: 8),
                  _ActionCard(
                    label: 'سند صرف',
                    icon: Icons.arrow_upward,
                    color: AppTheme.errorColor,
                    onTap: () => _openEditor(InvoiceType.payment),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // View invoices
              const Text('السجلات',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              _MenuTile(
                icon: Icons.receipt_long,
                label: 'فواتير البيع',
                color: _primaryColor,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => InvoicesListScreen(
                      project: widget.project,
                      type: InvoiceType.sale,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              _MenuTile(
                icon: Icons.move_to_inbox,
                label: 'سندات القبض',
                color: AppTheme.successColor,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => InvoicesListScreen(
                      project: widget.project,
                      type: InvoiceType.receipt,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              _MenuTile(
                icon: Icons.outbox,
                label: 'سندات الصرف',
                color: AppTheme.errorColor,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => InvoicesListScreen(
                      project: widget.project,
                      type: InvoiceType.payment,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openEditor(InvoiceType type) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => InvoiceEditorScreen(
          project: widget.project,
          type: type,
        ),
      ),
    );
    _loadData();
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value,
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold, color: color)),
                  Text(label,
                      style: const TextStyle(
                          fontSize: 11, color: AppTheme.textSecondary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(color: color.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4)),
            ],
          ),
          child: Column(
            children: [
              Icon(icon, color: Colors.white, size: 32),
              const SizedBox(height: 8),
              Text(label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _MenuTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        trailing: const Icon(Icons.arrow_back_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
