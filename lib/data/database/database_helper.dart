import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:cell_phone_repair_price_finder/data/database/migrations/create_tables.dart';
import 'package:cell_phone_repair_price_finder/data/database/seeders/database_seeder.dart';

/// DatabaseHelper manages all SQLite operations for the app
/// This follows the singleton pattern to ensure single database instance
class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() {
    return _instance;
  }

  DatabaseHelper._internal();

  /// Get the database instance
  /// Initializes if not already done
  Future<Database> getDatabase() async {
    _database ??= await initializeDatabase();
    return _database!;
  }

  /// Initialize the database
  /// Creates tables and seeds data if needed
  Future<Database> initializeDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'cell_phone_repair.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await CreateTables.createAllTables(db);
        await DatabaseSeeder.seedInitialData(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        // Handle schema migrations here
      },
    );
  }

  /// Close the database
  Future<void> closeDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }

  // ============= BRAND OPERATIONS =============

  /// Get all brands
  Future<List<Map<String, dynamic>>> getAllBrands() async {
    final db = await getDatabase();
    return db.query('brands', orderBy: 'name ASC');
  }

  /// Get brand by ID
  Future<Map<String, dynamic>?> getBrandById(int id) async {
    final db = await getDatabase();
    final result = await db.query('brands', where: 'id = ?', whereArgs: [id]);
    return result.isNotEmpty ? result.first : null;
  }

  /// Insert brand
  Future<int> insertBrand(String name) async {
    final db = await getDatabase();
    return db.insert('brands', {'name': name});
  }

  /// Update brand
  Future<int> updateBrand(int id, String name) async {
    final db = await getDatabase();
    return db.update('brands', {'name': name}, where: 'id = ?', whereArgs: [id]);
  }

  /// Delete brand
  Future<int> deleteBrand(int id) async {
    final db = await getDatabase();
    return db.delete('brands', where: 'id = ?', whereArgs: [id]);
  }

  // ============= MODEL OPERATIONS =============

  /// Get all models
  Future<List<Map<String, dynamic>>> getAllModels() async {
    final db = await getDatabase();
    return db.rawQuery('''
      SELECT m.*, b.name as brand_name
      FROM models m
      LEFT JOIN brands b ON m.brand_id = b.id
      ORDER BY b.name, m.name ASC
    ''');
  }

  /// Get models by brand
  Future<List<Map<String, dynamic>>> getModelsByBrand(int brandId) async {
    final db = await getDatabase();
    return db.query(
      'models',
      where: 'brand_id = ?',
      whereArgs: [brandId],
      orderBy: 'name ASC',
    );
  }

  /// Search models by keyword
  Future<List<Map<String, dynamic>>> searchModels(String keyword) async {
    final db = await getDatabase();
    final searchTerm = '%$keyword%';
    return db.rawQuery('''
      SELECT m.*, b.name as brand_name
      FROM models m
      LEFT JOIN brands b ON m.brand_id = b.id
      WHERE m.name LIKE ? OR b.name LIKE ?
      ORDER BY b.name, m.name ASC
      LIMIT 100
    ''', [searchTerm, searchTerm]);
  }

  /// Insert model
  Future<int> insertModel(
    int brandId,
    String name,
    int releaseYear, {
    String? specs,
  }) async {
    final db = await getDatabase();
    return db.insert('models', {
      'brand_id': brandId,
      'name': name,
      'release_year': releaseYear,
      'specs': specs,
    });
  }

  /// Update model
  Future<int> updateModel(
    int id,
    int brandId,
    String name,
    int releaseYear, {
    String? specs,
  }) async {
    final db = await getDatabase();
    return db.update(
      'models',
      {
        'brand_id': brandId,
        'name': name,
        'release_year': releaseYear,
        'specs': specs,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Delete model
  Future<int> deleteModel(int id) async {
    final db = await getDatabase();
    return db.delete('models', where: 'id = ?', whereArgs: [id]);
  }

  // ============= REPAIR TYPE OPERATIONS =============

  /// Get all repair types
  Future<List<Map<String, dynamic>>> getAllRepairTypes() async {
    final db = await getDatabase();
    return db.query('repair_types', orderBy: 'name ASC');
  }

  /// Insert repair type
  Future<int> insertRepairType(String name, {String? description}) async {
    final db = await getDatabase();
    return db.insert('repair_types', {
      'name': name,
      'description': description,
    });
  }

  // ============= REPAIR PRICE OPERATIONS =============

  /// Get repair prices for a model
  Future<List<Map<String, dynamic>>> getRepairPricesForModel(int modelId) async {
    final db = await getDatabase();
    return db.rawQuery('''
      SELECT rp.*, rt.name as repair_type
      FROM repair_prices rp
      LEFT JOIN repair_types rt ON rp.repair_type_id = rt.id
      WHERE rp.model_id = ?
      ORDER BY rt.name ASC
    ''', [modelId]);
  }

  /// Insert repair price
  Future<int> insertRepairPrice({
    required int modelId,
    required int repairTypeId,
    required double laborCost,
    required double partCost,
    required double suggestedPrice,
    required int warrantyDays,
    String? notes,
  }) async {
    final db = await getDatabase();
    return db.insert('repair_prices', {
      'model_id': modelId,
      'repair_type_id': repairTypeId,
      'labor_cost': laborCost,
      'part_cost': partCost,
      'suggested_price': suggestedPrice,
      'warranty_days': warrantyDays,
      'notes': notes,
    });
  }

  /// Update repair price
  Future<int> updateRepairPrice(
    int id, {
    double? laborCost,
    double? partCost,
    double? suggestedPrice,
    int? warrantyDays,
    String? notes,
  }) async {
    final db = await getDatabase();
    final updates = <String, dynamic>{};
    if (laborCost != null) updates['labor_cost'] = laborCost;
    if (partCost != null) updates['part_cost'] = partCost;
    if (suggestedPrice != null) updates['suggested_price'] = suggestedPrice;
    if (warrantyDays != null) updates['warranty_days'] = warrantyDays;
    if (notes != null) updates['notes'] = notes;
    updates['updated_at'] = DateTime.now().toIso8601String();

    return db.update(
      'repair_prices',
      updates,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Delete repair price
  Future<int> deleteRepairPrice(int id) async {
    final db = await getDatabase();
    return db.delete('repair_prices', where: 'id = ?', whereArgs: [id]);
  }

  // ============= CUSTOMER OPERATIONS =============

  /// Get all customers
  Future<List<Map<String, dynamic>>> getAllCustomers() async {
    final db = await getDatabase();
    return db.query('customers', orderBy: 'created_at DESC');
  }

  /// Insert customer
  Future<int> insertCustomer(String name, String phoneNumber) async {
    final db = await getDatabase();
    return db.insert('customers', {
      'name': name,
      'phone_number': phoneNumber,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  // ============= REPAIR HISTORY OPERATIONS =============

  /// Get repair history
  Future<List<Map<String, dynamic>>> getRepairHistory() async {
    final db = await getDatabase();
    return db.rawQuery('''
      SELECT rh.*, c.name as customer_name, m.name as model_name, rt.name as repair_type
      FROM repair_history rh
      LEFT JOIN customers c ON rh.customer_id = c.id
      LEFT JOIN models m ON rh.model_id = m.id
      LEFT JOIN repair_types rt ON rh.repair_type_id = rt.id
      ORDER BY rh.created_at DESC
    ''');
  }

  /// Insert repair history
  Future<int> insertRepairHistory({
    int? customerId,
    required int modelId,
    required int repairTypeId,
    required double price,
    required int warrantyDays,
    String? notes,
  }) async {
    final db = await getDatabase();
    return db.insert('repair_history', {
      'customer_id': customerId,
      'model_id': modelId,
      'repair_type_id': repairTypeId,
      'price': price,
      'warranty_days': warrantyDays,
      'notes': notes,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  // ============= INVENTORY OPERATIONS =============

  /// Get all inventory items
  Future<List<Map<String, dynamic>>> getAllInventoryItems() async {
    final db = await getDatabase();
    return db.query('inventory', orderBy: 'name ASC');
  }

  /// Insert inventory item
  Future<int> insertInventoryItem({
    required String name,
    required int quantity,
    String? supplier,
    double? purchasePrice,
    double? sellingPrice,
    int? lowStockWarning,
  }) async {
    final db = await getDatabase();
    return db.insert('inventory', {
      'name': name,
      'quantity': quantity,
      'supplier': supplier,
      'purchase_price': purchasePrice,
      'selling_price': sellingPrice,
      'low_stock_warning': lowStockWarning ?? 5,
    });
  }

  /// Update inventory item quantity
  Future<int> updateInventoryQuantity(int id, int newQuantity) async {
    final db = await getDatabase();
    return db.update(
      'inventory',
      {'quantity': newQuantity},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ============= FAVORITES OPERATIONS =============

  /// Get favorite models
  Future<List<Map<String, dynamic>>> getFavoriteModels() async {
    final db = await getDatabase();
    return db.rawQuery('''
      SELECT m.*, b.name as brand_name
      FROM models m
      LEFT JOIN brands b ON m.brand_id = b.id
      LEFT JOIN favorites f ON m.id = f.model_id
      WHERE f.id IS NOT NULL
      ORDER BY b.name, m.name ASC
    ''');
  }

  /// Add favorite
  Future<int> addFavorite(int modelId) async {
    final db = await getDatabase();
    return db.insert('favorites', {
      'model_id': modelId,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  /// Remove favorite
  Future<int> removeFavorite(int modelId) async {
    final db = await getDatabase();
    return db.delete('favorites', where: 'model_id = ?', whereArgs: [modelId]);
  }

  /// Check if model is favorite
  Future<bool> isFavorite(int modelId) async {
    final db = await getDatabase();
    final result = await db.query(
      'favorites',
      where: 'model_id = ?',
      whereArgs: [modelId],
    );
    return result.isNotEmpty;
  }
}
