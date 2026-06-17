import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/project.dart';
import '../models/invoice.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._internal();
  static Database? _database;

  DatabaseService._internal();

  Future<void> initialize() async {
    _database = await _initDatabase();
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), 'fatorati.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE projects (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        activity TEXT NOT NULL,
        address TEXT NOT NULL,
        phone TEXT NOT NULL,
        logo_path TEXT,
        template_color TEXT DEFAULT 'blue',
        template_style TEXT DEFAULT 'classic',
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE invoices (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        project_id INTEGER NOT NULL,
        type INTEGER NOT NULL,
        number TEXT NOT NULL,
        date TEXT NOT NULL,
        client_name TEXT NOT NULL,
        is_cash INTEGER DEFAULT 1,
        total_amount REAL DEFAULT 0,
        notes TEXT,
        received_from TEXT,
        amount_in_words TEXT,
        payment_method TEXT,
        reference_number TEXT,
        purpose TEXT,
        FOREIGN KEY (project_id) REFERENCES projects (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE invoice_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        invoice_id INTEGER NOT NULL,
        description TEXT NOT NULL,
        quantity REAL NOT NULL,
        unit_price REAL NOT NULL,
        total REAL NOT NULL,
        FOREIGN KEY (invoice_id) REFERENCES invoices (id)
      )
    ''');
  }

  // ==================== Projects ====================
  Future<int> insertProject(Project project) async {
    final db = await database;
    return db.insert('projects', project.toMap());
  }

  Future<List<Project>> getProjects() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'projects',
      orderBy: 'created_at DESC',
    );
    return maps.map((m) => Project.fromMap(m)).toList();
  }

  Future<Project?> getProject(int id) async {
    final db = await database;
    final maps = await db.query('projects', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return Project.fromMap(maps.first);
  }

  Future<int> updateProject(Project project) async {
    final db = await database;
    return db.update('projects', project.toMap(),
        where: 'id = ?', whereArgs: [project.id]);
  }

  Future<int> deleteProject(int id) async {
    final db = await database;
    await db.delete('invoices', where: 'project_id = ?', whereArgs: [id]);
    return db.delete('projects', where: 'id = ?', whereArgs: [id]);
  }

  // ==================== Invoices ====================
  Future<int> insertInvoice(Invoice invoice) async {
    final db = await database;
    final id = await db.insert('invoices', invoice.toMap());
    for (final item in invoice.items) {
      await db.insert('invoice_items', item.copyWith(invoiceId: id).toMap());
    }
    return id;
  }

  Future<List<Invoice>> getInvoicesByProject(int projectId) async {
    final db = await database;
    final maps = await db.query('invoices',
        where: 'project_id = ?',
        whereArgs: [projectId],
        orderBy: 'date DESC');
    final invoices = <Invoice>[];
    for (final m in maps) {
      final items = await getInvoiceItems(m['id'] as int);
      invoices.add(Invoice.fromMap(m, items));
    }
    return invoices;
  }

  Future<List<InvoiceItem>> getInvoiceItems(int invoiceId) async {
    final db = await database;
    final maps = await db.query('invoice_items',
        where: 'invoice_id = ?', whereArgs: [invoiceId]);
    return maps.map((m) => InvoiceItem.fromMap(m)).toList();
  }

  Future<int> deleteInvoice(int id) async {
    final db = await database;
    await db.delete('invoice_items', where: 'invoice_id = ?', whereArgs: [id]);
    return db.delete('invoices', where: 'id = ?', whereArgs: [id]);
  }

  Future<String> getNextInvoiceNumber(int projectId, InvoiceType type) async {
    final db = await database;
    final result = await db.query('invoices',
        where: 'project_id = ? AND type = ?',
        whereArgs: [projectId, type.index],
        orderBy: 'id DESC',
        limit: 1);
    if (result.isEmpty) return '0001';
    final lastNum = int.tryParse(result.first['number'] as String) ?? 0;
    return (lastNum + 1).toString().padLeft(4, '0');
  }

  Future<Map<String, dynamic>> getProjectStats(int projectId) async {
    final db = await database;
    final totalSales = await db.rawQuery(
      'SELECT SUM(total_amount) as total FROM invoices WHERE project_id = ? AND type = 0',
      [projectId],
    );
    final totalReceipts = await db.rawQuery(
      'SELECT SUM(total_amount) as total FROM invoices WHERE project_id = ? AND type = 1',
      [projectId],
    );
    final count = await db.rawQuery(
      'SELECT COUNT(*) as count FROM invoices WHERE project_id = ?',
      [projectId],
    );
    return {
      'total_sales': totalSales.first['total'] ?? 0.0,
      'total_receipts': totalReceipts.first['total'] ?? 0.0,
      'invoice_count': count.first['count'] ?? 0,
    };
  }
}
