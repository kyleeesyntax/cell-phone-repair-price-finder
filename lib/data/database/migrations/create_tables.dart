import 'package:sqflite/sqflite.dart';

/// CreateTables handles the creation of all database tables
class CreateTables {
  /// Create all necessary tables for the application
  static Future<void> createAllTables(Database db) async {
    await _createBrandsTable(db);
    await _createModelsTable(db);
    await _createRepairTypesTable(db);
    await _createRepairPricesTable(db);
    await _createCustomersTable(db);
    await _createRepairHistoryTable(db);
    await _createInventoryTable(db);
    await _createFavoritesTable(db);
    await _createSettingsTable(db);
  }

  /// Create brands table
  static Future<void> _createBrandsTable(Database db) async {
    await db.execute('''
      CREATE TABLE brands (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        logo_url TEXT,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');
    
    // Create index for faster searches
    await db.execute('CREATE INDEX idx_brands_name ON brands(name)');
  }

  /// Create models table
  static Future<void> _createModelsTable(Database db) async {
    await db.execute('''
      CREATE TABLE models (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        brand_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        release_year INTEGER,
        specs TEXT,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        updated_at TEXT DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (brand_id) REFERENCES brands(id) ON DELETE CASCADE,
        UNIQUE(brand_id, name)
      )
    ''');
    
    // Create indexes for faster searches
    await db.execute('CREATE INDEX idx_models_brand_id ON models(brand_id)');
    await db.execute('CREATE INDEX idx_models_name ON models(name)');
    await db.execute('CREATE INDEX idx_models_release_year ON models(release_year)');
  }

  /// Create repair types table
  static Future<void> _createRepairTypesTable(Database db) async {
    await db.execute('''
      CREATE TABLE repair_types (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        description TEXT,
        category TEXT,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');
    
    // Create index for faster searches
    await db.execute('CREATE INDEX idx_repair_types_name ON repair_types(name)');
    await db.execute('CREATE INDEX idx_repair_types_category ON repair_types(category)');
  }

  /// Create repair prices table
  static Future<void> _createRepairPricesTable(Database db) async {
    await db.execute('''
      CREATE TABLE repair_prices (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        model_id INTEGER NOT NULL,
        repair_type_id INTEGER NOT NULL,
        labor_cost REAL NOT NULL,
        part_cost REAL NOT NULL,
        suggested_price REAL NOT NULL,
        warranty_days INTEGER DEFAULT 7,
        notes TEXT,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        updated_at TEXT DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (model_id) REFERENCES models(id) ON DELETE CASCADE,
        FOREIGN KEY (repair_type_id) REFERENCES repair_types(id) ON DELETE CASCADE,
        UNIQUE(model_id, repair_type_id)
      )
    ''');
    
    // Create indexes for faster searches
    await db.execute('CREATE INDEX idx_repair_prices_model_id ON repair_prices(model_id)');
    await db.execute('CREATE INDEX idx_repair_prices_repair_type_id ON repair_prices(repair_type_id)');
  }

  /// Create customers table
  static Future<void> _createCustomersTable(Database db) async {
    await db.execute('''
      CREATE TABLE customers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone_number TEXT NOT NULL UNIQUE,
        email TEXT,
        notes TEXT,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        updated_at TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');
    
    // Create indexes for faster searches
    await db.execute('CREATE INDEX idx_customers_phone_number ON customers(phone_number)');
    await db.execute('CREATE INDEX idx_customers_name ON customers(name)');
  }

  /// Create repair history table
  static Future<void> _createRepairHistoryTable(Database db) async {
    await db.execute('''
      CREATE TABLE repair_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customer_id INTEGER,
        model_id INTEGER NOT NULL,
        repair_type_id INTEGER NOT NULL,
        price REAL NOT NULL,
        warranty_days INTEGER DEFAULT 7,
        warranty_expiry TEXT,
        notes TEXT,
        status TEXT DEFAULT 'completed',
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        updated_at TEXT DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE SET NULL,
        FOREIGN KEY (model_id) REFERENCES models(id) ON DELETE CASCADE,
        FOREIGN KEY (repair_type_id) REFERENCES repair_types(id) ON DELETE CASCADE
      )
    ''');
    
    // Create indexes for faster searches
    await db.execute('CREATE INDEX idx_repair_history_customer_id ON repair_history(customer_id)');
    await db.execute('CREATE INDEX idx_repair_history_model_id ON repair_history(model_id)');
    await db.execute('CREATE INDEX idx_repair_history_created_at ON repair_history(created_at)');
  }

  /// Create inventory table
  static Future<void> _createInventoryTable(Database db) async {
    await db.execute('''
      CREATE TABLE inventory (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        quantity INTEGER NOT NULL DEFAULT 0,
        supplier TEXT,
        purchase_price REAL,
        selling_price REAL,
        low_stock_warning INTEGER DEFAULT 5,
        notes TEXT,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        updated_at TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');
    
    // Create index for faster searches
    await db.execute('CREATE INDEX idx_inventory_name ON inventory(name)');
  }

  /// Create favorites table
  static Future<void> _createFavoritesTable(Database db) async {
    await db.execute('''
      CREATE TABLE favorites (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        model_id INTEGER NOT NULL UNIQUE,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (model_id) REFERENCES models(id) ON DELETE CASCADE
      )
    ''');
    
    // Create index for faster searches
    await db.execute('CREATE INDEX idx_favorites_model_id ON favorites(model_id)');
  }

  /// Create settings table
  static Future<void> _createSettingsTable(Database db) async {
    await db.execute('''
      CREATE TABLE settings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        key TEXT NOT NULL UNIQUE,
        value TEXT,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        updated_at TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');
    
    // Create index for faster searches
    await db.execute('CREATE INDEX idx_settings_key ON settings(key)');
  }
}
