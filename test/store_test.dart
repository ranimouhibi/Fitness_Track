import 'package:fittrack/core/database/database_helper.dart';
import 'package:fittrack/features/store/data/store_models.dart';
import 'package:fittrack/features/store/data/store_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late StoreRepository storeRepository;

  setUpAll(() {
    // Initialize FFI for testing
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    // Initialize in-memory database for testing
    await DatabaseHelper.instance.initializeTest();
    storeRepository = StoreRepository();
  });

  tearDown(() async {
    await DatabaseHelper.instance.closeDatabase();
  });

  group('Store Repository Tests', () {
    test('Should fetch official products', () async {
      final products = await storeRepository.officialProducts();
      expect(products, isA<List<StoreProduct>>());
      // Should have some seeded products
      expect(products.isNotEmpty, true);
    });

    test('Should fetch community products', () async {
      final products = await storeRepository.communityProducts();
      expect(products, isA<List<StoreProduct>>());
    });

    test('Should filter products by category', () async {
      final trainingGearProducts = await storeRepository.officialProducts(
        category: 'training_gear',
      );
      
      for (final product in trainingGearProducts) {
        expect(product.category, equals('training_gear'));
      }
    });

    test('Should filter products by price range', () async {
      final products = await storeRepository.officialProducts(
        minPrice: 10.0,
        maxPrice: 100.0,
      );
      
      for (final product in products) {
        expect(product.priceTnd, greaterThanOrEqualTo(10.0));
        expect(product.priceTnd, lessThanOrEqualTo(100.0));
      }
    });

    test('Should search products by title', () async {
      final products = await storeRepository.officialProducts(
        search: 'whey',
      );
      
      expect(products.isNotEmpty, true);
      // Check if search term appears in title or description
      for (final product in products) {
        final matchesSearch = product.title.toLowerCase().contains('whey') ||
            product.description.toLowerCase().contains('whey');
        expect(matchesSearch, true);
      }
    });

    test('Should get product by ID', () async {
      // First get a product
      final products = await storeRepository.officialProducts(limit: 1);
      expect(products.isNotEmpty, true);
      
      final firstProduct = products.first;
      final fetchedProduct = await storeRepository.publicProductById(firstProduct.id);
      
      expect(fetchedProduct, isNotNull);
      expect(fetchedProduct!.id, equals(firstProduct.id));
      expect(fetchedProduct.title, equals(firstProduct.title));
    });

    test('Should get store statistics', () async {
      final stats = await storeRepository.getStats();
      
      expect(stats, isA<StoreStats>());
      expect(stats.totalOfficialProducts, greaterThanOrEqualTo(0));
      expect(stats.totalCommunityProducts, greaterThanOrEqualTo(0));
      expect(stats.totalOrders, greaterThanOrEqualTo(0));
      expect(stats.totalRevenue, greaterThanOrEqualTo(0.0));
    });

    test('Should validate product title length on creation', () async {
      // Create admin user first
      final db = await DatabaseHelper.instance.database;
      final adminId = await db.insert('users', {
        'role': 'admin',
        'first_name': 'Admin',
        'last_name': 'User',
        'email': 'admin@test.com',
        'password_hash': 'hash',
      });

      // Try to create product with short title (should fail)
      expect(
        () => storeRepository.saveOfficialProduct(
          adminId: adminId,
          title: 'AB', // Too short
          description: 'Test description',
          category: 'training_gear',
          priceTnd: 50.0,
          stock: 10,
          imagePaths: [],
        ),
        throwsA(isA<StoreException>()),
      );
    });

    test('Should validate product price range', () async {
      final db = await DatabaseHelper.instance.database;
      final adminId = await db.insert('users', {
        'role': 'admin',
        'first_name': 'Admin',
        'last_name': 'User',
        'email': 'admin2@test.com',
        'password_hash': 'hash',
      });

      // Try to create product with invalid price
      expect(
        () => storeRepository.saveOfficialProduct(
          adminId: adminId,
          title: 'Test Product',
          description: 'Test description',
          category: 'training_gear',
          priceTnd: -10.0, // Negative price
          stock: 10,
          imagePaths: [],
        ),
        throwsA(isA<StoreException>()),
      );
    });

    test('Should validate maximum image count', () async {
      final db = await DatabaseHelper.instance.database;
      final adminId = await db.insert('users', {
        'role': 'admin',
        'first_name': 'Admin',
        'last_name': 'User',
        'email': 'admin3@test.com',
        'password_hash': 'hash',
      });

      // Try to create product with too many images
      expect(
        () => storeRepository.saveOfficialProduct(
          adminId: adminId,
          title: 'Test Product',
          description: 'Test description',
          category: 'training_gear',
          priceTnd: 50.0,
          stock: 10,
          imagePaths: ['img1.jpg', 'img2.jpg', 'img3.jpg', 'img4.jpg'], // Too many
        ),
        throwsA(isA<StoreException>()),
      );
    });

    test('Should create and retrieve official product', () async {
      final db = await DatabaseHelper.instance.database;
      final adminId = await db.insert('users', {
        'role': 'admin',
        'first_name': 'Admin',
        'last_name': 'User',
        'email': 'admin4@test.com',
        'password_hash': 'hash',
      });

      await storeRepository.saveOfficialProduct(
        adminId: adminId,
        title: 'Test Dumbbell Set',
        description: 'High quality dumbbells',
        category: 'training_gear',
        priceTnd: 150.0,
        stock: 20,
        imagePaths: ['dumbbell1.jpg'],
      );

      final products = await storeRepository.officialProducts(search: 'Dumbbell');
      expect(products.isNotEmpty, true);
      
      final product = products.firstWhere((p) => p.title == 'Test Dumbbell Set');
      expect(product.priceTnd, equals(150.0));
      expect(product.stock, equals(20));
      expect(product.category, equals('training_gear'));
    });
  });

  group('Store Commands Tests', () {
    test('Should handle placing an order', () async {
      final db = await DatabaseHelper.instance.database;
      
      // Create user
      final userId = await db.insert('users', {
        'role': 'user',
        'first_name': 'Test',
        'last_name': 'User',
        'email': 'testuser@test.com',
        'password_hash': 'hash',
      });

      // Get available products
      final products = await storeRepository.officialProducts(limit: 2);
      expect(products.isNotEmpty, true);

      // Place order
      final orderId = await storeRepository.placeOrder(
        userId: userId,
        buyerName: 'Test User',
        phone: '12345678',
        deliveryAddress: '123 Test Street, Test City',
        quantities: {products.first.id: 2},
      );

      expect(orderId, greaterThan(0));

      // Verify order was created
      final order = await storeRepository.orderById(orderId);
      expect(order, isNotNull);
      expect(order!.buyerName, equals('Test User'));
      expect(order.items.length, equals(1));
      expect(order.items.first.quantity, equals(2));
    });

    test('Should update product stock after order', () async {
      final db = await DatabaseHelper.instance.database;
      
      final userId = await db.insert('users', {
        'role': 'user',
        'first_name': 'Test',
        'last_name': 'User',
        'email': 'testuser2@test.com',
        'password_hash': 'hash',
      });

      final products = await storeRepository.officialProducts(limit: 1);
      expect(products.isNotEmpty, true);
      final product = products.first;
      final initialStock = product.stock;

      // Place order for 1 item
      await storeRepository.placeOrder(
        userId: userId,
        buyerName: 'Test User',
        phone: '12345678',
        deliveryAddress: '123 Test Street',
        quantities: {product.id: 1},
      );

      // Check stock was reduced
      final updatedProduct = await storeRepository.publicProductById(product.id);
      expect(updatedProduct, isNotNull);
      expect(updatedProduct!.stock, equals(initialStock - 1));
    });

    test('Should prevent order with insufficient stock', () async {
      final db = await DatabaseHelper.instance.database;
      
      final userId = await db.insert('users', {
        'role': 'user',
        'first_name': 'Test',
        'last_name': 'User',
        'email': 'testuser3@test.com',
        'password_hash': 'hash',
      });

      final products = await storeRepository.officialProducts(limit: 1);
      expect(products.isNotEmpty, true);
      final product = products.first;

      // Try to order more than available stock
      expect(
        () => storeRepository.placeOrder(
          userId: userId,
          buyerName: 'Test User',
          phone: '12345678',
          deliveryAddress: '123 Test Street',
          quantities: {product.id: product.stock + 100},
        ),
        throwsA(isA<StoreException>()),
      );
    });

    test('Should validate order delivery details', () async {
      final db = await DatabaseHelper.instance.database;
      
      final userId = await db.insert('users', {
        'role': 'user',
        'first_name': 'Test',
        'last_name': 'User',
        'email': 'testuser4@test.com',
        'password_hash': 'hash',
      });

      final products = await storeRepository.officialProducts(limit: 1);
      expect(products.isNotEmpty, true);

      // Try with invalid phone
      expect(
        () => storeRepository.placeOrder(
          userId: userId,
          buyerName: 'Test User',
          phone: '123', // Too short
          deliveryAddress: '123 Test Street',
          quantities: {products.first.id: 1},
        ),
        throwsA(isA<StoreException>()),
      );

      // Try with invalid address
      expect(
        () => storeRepository.placeOrder(
          userId: userId,
          buyerName: 'Test User',
          phone: '12345678',
          deliveryAddress: 'Short', // Too short
          quantities: {products.first.id: 1},
        ),
        throwsA(isA<StoreException>()),
      );
    });
  });
}

class StoreException implements Exception {
  final String message;
  const StoreException(this.message);

  @override
  String toString() => message;
}
