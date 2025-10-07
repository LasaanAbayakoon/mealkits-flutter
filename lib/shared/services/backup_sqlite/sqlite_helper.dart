import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/cart_sqlite.dart';
import '../models/meal_sqlite.dart';
import '../models/order_sqlite.dart';
import '../models/order_item_sqlite.dart';

class SQLiteHelper {
  static final SQLiteHelper _instance = SQLiteHelper._internal();
  static Database? _database;

  factory SQLiteHelper() => _instance;
  SQLiteHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'mealkits.db');
    
    return await openDatabase(
      path,
      version: 2, // Increment version to trigger database recreation
      onCreate: _createDatabase,
      onUpgrade: (db, oldVersion, newVersion) async {
        // Drop existing tables and recreate with new data
        await db.execute('DROP TABLE IF EXISTS order_items');
        await db.execute('DROP TABLE IF EXISTS cart');
        await db.execute('DROP TABLE IF EXISTS orders');
        await db.execute('DROP TABLE IF EXISTS meals');
        await _createDatabase(db, newVersion);
      },
    );
  }

  Future<void> _createDatabase(Database db, int version) async {
    // Create meals table
    await db.execute('''
      CREATE TABLE meals (
        meal_id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT NOT NULL,
        price REAL NOT NULL,
        quantity INTEGER NOT NULL,
        image_url TEXT NOT NULL
      )
    ''');

    // Create cart table
    await db.execute('''
      CREATE TABLE cart (
        cart_id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL,
        meal_id INTEGER NOT NULL,
        quantity INTEGER NOT NULL,
        FOREIGN KEY (meal_id) REFERENCES meals (meal_id)
      )
    ''');

    // Create orders table
    await db.execute('''
      CREATE TABLE orders (
        order_id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL,
        name TEXT NOT NULL,
        email TEXT NOT NULL,
        address TEXT NOT NULL
      )
    ''');

    // Create order_items table
    await db.execute('''
      CREATE TABLE order_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL,
        meal_id INTEGER NOT NULL,
        quantity INTEGER NOT NULL,
        price REAL NOT NULL,
        FOREIGN KEY (order_id) REFERENCES orders (order_id),
        FOREIGN KEY (meal_id) REFERENCES meals (meal_id)
      )
    ''');

    // Insert sample meals
    await _insertSampleMeals(db);
  }

  Future<void> _insertSampleMeals(Database db) async {
    final sampleMeals = [
      {
        'name': 'Rice and Curry',
        'description': 'Rice and curry is a staple dish in Sri Lanka',
        'price': 25.00,
        'quantity': 4,
        'image_url': 'images/rice and curry.jpg'
      },
      {
        'name': 'Italian Pasta',
        'description': 'A comforting blend of al dente pasta tossed in a rich tomato sauce',
        'price': 24.99,
        'quantity': 0,
        'image_url': 'images/italianpasta.jpg'
      },
      {
        'name': 'Beef & Broccoli Stir Fry',
        'description': 'Tender beef strips with crisp broccoli in a savory soy-based sauce',
        'price': 24.99,
        'quantity': 4,
        'image_url': 'images/garlicchiken.jpg'
      },
      {
        'name': 'Teriyaki Chicken Rice Bowl',
        'description': 'Grilled chicken glazed in teriyaki sauce over jasmine rice',
        'price': 24.99,
        'quantity': 0,
        'image_url': 'images/teriakichiken.jpg'
      },
      {
        'name': 'Creamy Mushroom Pasta',
        'description': 'Fresh pasta tossed in a rich mushroom cream sauce',
        'price': 24.99,
        'quantity': 0,
        'image_url': 'images/teriakichiken.jpg'
      },
      {
        'name': 'Garlic Herb Chicken & Potatoes',
        'description': 'Juicy chicken breast with roasted baby potatoes and herbs',
        'price': 24.99,
        'quantity': 5,
        'image_url': 'images/beeffthing.jpg'
      },
      {
        'name': 'Lemon Butter Salmon',
        'description': 'Oven-baked salmon with lemon butter sauce and steamed vegetables',
        'price': 24.99,
        'quantity': 5,
        'image_url': 'images/lemonbuttersalmon.jpg'
      },
      {
        'name': 'Classic Mac & Cheese',
        'description': 'Creamy cheddar macaroni with a crunchy herb topping',
        'price': 24.99,
        'quantity': 1,
        'image_url': 'images/macandcheese.jpg'
      },
      {
        'name': 'Mediterranean Chicken Couscous',
        'description': 'Herb-marinated chicken with couscous, olives, and vegetables',
        'price': 24.99,
        'quantity': 5,
        'image_url': 'images/meditarianchicken.jpg'
      },
      {
        'name': 'Spaghetti Bolognese',
        'description': 'Slow-cooked beef ragu over al dente spaghetti noodles',
        'price': 24.99,
        'quantity': 5,
        'image_url': 'images/spagete.jpg'
      },
      {
        'name': 'Hoppers',
        'description': 'A traditional Sri Lankan pancake-like dish made from fermented rice flour and coconut milk',
        'price': 123.00,
        'quantity': 14,
        'image_url': 'images/download.jpg'
      },
    ];

    for (final meal in sampleMeals) {
      await db.insert('meals', meal);
    }

    // Insert sample orders and order items
    await _insertSampleOrders(db);
  }

  Future<void> _insertSampleOrders(Database db) async {
    // Sample orders using Firebase user IDs
    final sampleOrders = [
      {
        'user_id': '1759817679950', // Regular user (test@gmail.com)
        'name': 'lasaan abayakoon',
        'email': 'test@gmail.com',
        'address': '123 Main Street, Colombo, Sri Lanka'
      },
      {
        'user_id': '1759817679950',
        'name': 'lasaan abayakoon', 
        'email': 'test@gmail.com',
        'address': '123 Main Street, Colombo, Sri Lanka'
      },
      {
        'user_id': 'admin_1759817679951', // Admin user
        'name': 'lasaan admin',
        'email': 'admin@gmail.com', 
        'address': '456 Admin Avenue, Kandy, Sri Lanka'
      },
    ];

    // Insert orders
    for (int i = 0; i < sampleOrders.length; i++) {
      final orderId = await db.insert('orders', sampleOrders[i]);
      
      // Insert order items for each order
      if (i == 0) {
        // First order: Rice and Curry
        await db.insert('order_items', {
          'order_id': orderId,
          'meal_id': 1,
          'quantity': 1,
          'price': 25.00,
        });
      } else if (i == 1) {
        // Second order: Multiple items
        await db.insert('order_items', {
          'order_id': orderId,
          'meal_id': 3, // Beef & Broccoli
          'quantity': 2,
          'price': 24.99,
        });
        await db.insert('order_items', {
          'order_id': orderId,
          'meal_id': 7, // Lemon Butter Salmon
          'quantity': 1,
          'price': 24.99,
        });
      } else if (i == 2) {
        // Third order: Admin order - Hoppers
        await db.insert('order_items', {
          'order_id': orderId,
          'meal_id': 11, // Hoppers
          'quantity': 2,
          'price': 123.00,
        });
      }
    }
  }

  // MEAL OPERATIONS
  Future<int> insertMeal(Meal meal) async {
    final db = await database;
    return await db.insert('meals', meal.toMap());
  }

  Future<List<Meal>> getAllMeals() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('meals');
    return List.generate(maps.length, (i) => Meal.fromMap(maps[i]));
  }

  Future<Meal?> getMealById(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'meals',
      where: 'meal_id = ?',
      whereArgs: [id],
    );
    return maps.isNotEmpty ? Meal.fromMap(maps.first) : null;
  }

  Future<int> updateMeal(Meal meal) async {
    final db = await database;
    return await db.update(
      'meals',
      meal.toMap(),
      where: 'meal_id = ?',
      whereArgs: [meal.mealId],
    );
  }

  Future<int> deleteMeal(int id) async {
    final db = await database;
    return await db.delete(
      'meals',
      where: 'meal_id = ?',
      whereArgs: [id],
    );
  }

  // CART OPERATIONS
  Future<int> addToCart(Cart cart) async {
    final db = await database;
    return await db.insert('cart', cart.toMap());
  }

  Future<List<Cart>> getCartItems(String userId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'cart',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    return List.generate(maps.length, (i) => Cart.fromMap(maps[i]));
  }

  Future<int> updateCartItem(Cart cart) async {
    final db = await database;
    return await db.update(
      'cart',
      cart.toMap(),
      where: 'cart_id = ?',
      whereArgs: [cart.cartId],
    );
  }

  Future<int> removeFromCart(int cartId) async {
    final db = await database;
    return await db.delete(
      'cart',
      where: 'cart_id = ?',
      whereArgs: [cartId],
    );
  }

  Future<int> clearCart(String userId) async {
    final db = await database;
    return await db.delete(
      'cart',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }

  // ORDER OPERATIONS
  Future<int> createOrder(Order order) async {
    final db = await database;
    return await db.insert('orders', order.toMap());
  }

  Future<List<Order>> getUserOrders(String userId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'orders',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    return List.generate(maps.length, (i) => Order.fromMap(maps[i]));
  }

  Future<Order?> getOrderById(int orderId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'orders',
      where: 'order_id = ?',
      whereArgs: [orderId],
    );
    return maps.isNotEmpty ? Order.fromMap(maps.first) : null;
  }

  // ORDER ITEM OPERATIONS
  Future<int> addOrderItem(OrderItem orderItem) async {
    final db = await database;
    return await db.insert('order_items', orderItem.toMap());
  }

  Future<List<OrderItem>> getOrderItems(int orderId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'order_items',
      where: 'order_id = ?',
      whereArgs: [orderId],
    );
    return List.generate(maps.length, (i) => OrderItem.fromMap(maps[i]));
  }

  // Get cart items with meal details (JOIN operation)
  Future<List<Map<String, dynamic>>> getCartWithMealDetails(String userId) async {
    final db = await database;
    return await db.rawQuery('''
      SELECT 
        c.cart_id,
        c.user_id,
        c.quantity as cart_quantity,
        m.meal_id,
        m.name,
        m.description,
        m.price,
        m.image_url,
        (c.quantity * m.price) as total_price
      FROM cart c
      JOIN meals m ON c.meal_id = m.meal_id
      WHERE c.user_id = ?
    ''', [userId]);
  }

  // Get order items with meal details (JOIN operation)
  Future<List<Map<String, dynamic>>> getOrderWithMealDetails(int orderId) async {
    final db = await database;
    return await db.rawQuery('''
      SELECT 
        oi.id,
        oi.order_id,
        oi.quantity,
        oi.price as order_price,
        m.meal_id,
        m.name,
        m.description,
        m.image_url,
        (oi.quantity * oi.price) as total_price
      FROM order_items oi
      JOIN meals m ON oi.meal_id = m.meal_id
      WHERE oi.order_id = ?
    ''', [orderId]);
  }

  // Close database
  Future<void> close() async {
    final db = await database;
    db.close();
  }
}